import 'package:drift/drift.dart';

import '../core/datas.dart';
import 'database.dart';
import 'emana_pay.dart';
import 'relatorios.dart';

/// Os números da tela inicial para um mês (definições em docs/PLANO.md).
class ResumoMes {
  const ResumoMes({
    required this.gastei,
    required this.comissoes,
    required this.vendi,
    required this.recebiDeClientes,
    required this.aReceber,
    required this.pedidosParaRevisar,
  });

  /// Σ do que ela pagou nos pedidos do mês (cancelados não contam): o valor do
  /// relatório do Emana Pay quando há, senão total − cashback do e-mail.
  final int gastei;

  /// Comissão dos pedidos do mês, recebida em dinheiro: o "Lucro da Venda" do
  /// relatório do Emana Pay quando há (o que caiu de verdade), senão a CONSULTORIA.
  final int comissoes;

  /// Σ vendas do mês (pagas ou não).
  final int vendi;

  /// Σ pagamentos de clientes recebidos no mês (inclui fiado de meses anteriores).
  final int recebiDeClientes;

  /// Fiado em aberto hoje, de todas as vendas (não só do mês).
  final int aReceber;

  /// Pedidos com conta que não fecha, de todos os meses.
  final int pedidosParaRevisar;

  int get recebi => recebiDeClientes + comissoes;
  int get caixa => recebi - gastei;
}

/// Gasto do mês numa categoria, já com frete, descontos e cashback rateados.
typedef GastoCategoria = ({String nome, int cor, int centavos});

/// Divide `total` proporcionalmente aos `pesos`, em centavos inteiros, sem perder
/// nem sobrar centavo (maior resto). Pesos todos zero: divide por igual.
List<int> ratear(int total, List<int> pesos) {
  if (pesos.isEmpty) return const [];
  final soma = pesos.fold(0, (a, b) => a + b);
  final base = soma == 0 ? List.filled(pesos.length, 1) : pesos;
  final somaBase = soma == 0 ? pesos.length : soma;
  final partes = [for (final p in base) total * p ~/ somaBase];
  final restos = [
    for (var i = 0; i < base.length; i++) (i, total * base[i] % somaBase),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  var falta = total - partes.fold(0, (a, b) => a + b);
  for (final (i, _) in restos) {
    if (falta == 0) break;
    partes[i]++;
    falta--;
  }
  return partes;
}

extension ResumoDb on AppDatabase {
  Stream<ResumoMes> watchResumoMes(int ano, int mes) {
    final p = periodoDoMes(ano, mes);
    const noMes = 'data >= ?1 AND data < ?2';
    return customSelect(
      '''
      SELECT
        (SELECT COALESCE(SUM(gasto), 0)
           FROM ($comprasQueValem) WHERE $noMes) AS gastei,
        (SELECT COALESCE(SUM(comissao), 0)
           FROM ($comprasQueValem) WHERE $noMes) AS comissoes,
        (SELECT COALESCE(SUM(total), 0) FROM vendas WHERE $noMes) AS vendi,
        (SELECT COALESCE(SUM(valor), 0) FROM pagamentos WHERE $noMes) AS recebi,
        (SELECT COALESCE(SUM(total), 0) FROM vendas)
          - (SELECT COALESCE(SUM(valor), 0) FROM pagamentos) AS a_receber,
        (SELECT COUNT(*) FROM pedidos_compra WHERE status = 'revisar') AS revisar
      ''',
      variables: [
        Variable.withDateTime(p.inicio),
        Variable.withDateTime(p.fim),
      ],
      readsFrom: {pedidosCompra, pedidosEmanaPay, vendas, pagamentos},
    ).watchSingle().map(
      (l) => ResumoMes(
        gastei: l.read<int>('gastei'),
        comissoes: l.read<int>('comissoes'),
        vendi: l.read<int>('vendi'),
        recebiDeClientes: l.read<int>('recebi'),
        aReceber: l.read<int>('a_receber'),
        pedidosParaRevisar: l.read<int>('revisar'),
      ),
    );
  }

  /// Gasto real do mês por categoria: o gasto de cada pedido (total − cashback) é
  /// rateado entre os itens pelo valor pago (Por × qtd). Soma = `gastei` do resumo.
  Stream<List<GastoCategoria>> watchGastosPorCategoria(int ano, int mes) =>
      watchItensRateadosDoMes(ano, mes).map((itens) {
        final porCategoria = <int, GastoCategoria>{};
        for (final i in itens) {
          final atual = porCategoria[i.categoria.id];
          porCategoria[i.categoria.id] = (
            nome: i.categoria.nome,
            cor: i.categoria.cor,
            centavos: (atual?.centavos ?? 0) + i.custo,
          );
        }
        return porCategoria.values.toList()
          ..sort((a, b) => b.centavos.compareTo(a.centavos));
      });
}
