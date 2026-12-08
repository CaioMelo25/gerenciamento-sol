import 'package:drift/drift.dart';

import '../core/datas.dart';
import 'database.dart';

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

  /// Σ (total − cashback) dos pedidos do mês (cancelados não contam).
  final int gastei;

  /// Σ CONSULTORIA dos pedidos do mês: comissão que ela recebe em dinheiro.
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
        (SELECT COALESCE(SUM(COALESCE(total, 0) - COALESCE(cashback, 0)), 0)
           FROM pedidos_compra WHERE status <> 'cancelado' AND $noMes) AS gastei,
        (SELECT COALESCE(SUM(consultoria), 0)
           FROM pedidos_compra WHERE status <> 'cancelado' AND $noMes) AS comissoes,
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
      readsFrom: {pedidosCompra, vendas, pagamentos},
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
  Stream<List<GastoCategoria>> watchGastosPorCategoria(int ano, int mes) {
    final p = periodoDoMes(ano, mes);
    final consulta =
        select(itensCompra).join([
          innerJoin(
            pedidosCompra,
            pedidosCompra.id.equalsExp(itensCompra.pedidoId),
          ),
          innerJoin(produtos, produtos.id.equalsExp(itensCompra.produtoId)),
          innerJoin(categorias, categorias.id.equalsExp(produtos.categoriaId)),
        ])..where(
          pedidosCompra.data.isBiggerOrEqualValue(p.inicio) &
              pedidosCompra.data.isSmallerThanValue(p.fim) &
              pedidosCompra.status.equalsValue(StatusCompra.cancelado).not(),
        );

    return consulta.watch().map((linhas) {
      final porPedido = <int, List<TypedResult>>{};
      for (final l in linhas) {
        porPedido.putIfAbsent(l.readTable(pedidosCompra).id, () => []).add(l);
      }
      final porCategoria = <int, ({String nome, int cor, int centavos})>{};
      for (final itens in porPedido.values) {
        final pedido = itens.first.readTable(pedidosCompra);
        final gasto = (pedido.total ?? 0) - (pedido.cashback ?? 0);
        final pesos = [
          for (final l in itens)
            l.readTable(itensCompra).precoPor *
                l.readTable(itensCompra).quantidade,
        ];
        final partes = ratear(gasto, pesos);
        for (var i = 0; i < itens.length; i++) {
          final cat = itens[i].readTable(categorias);
          final atual = porCategoria[cat.id];
          porCategoria[cat.id] = (
            nome: cat.nome,
            cor: cat.cor,
            centavos: (atual?.centavos ?? 0) + partes[i],
          );
        }
      }
      return porCategoria.values.toList()
        ..sort((a, b) => b.centavos.compareTo(a.centavos));
    });
  }
}
