import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/contas.dart';
import 'data/database.dart';
import 'data/revisao.dart';
import 'data/vendas.dart';
import 'ingestion/caixa_de_email.dart';
import 'ingestion/cofre_senhas.dart';
import 'ingestion/importador.dart';
import 'ingestion/sincronizador.dart';

/// Banco local, aberto uma vez e fechado junto com o app.
final bancoProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Senhas de app (armazenamento seguro do Android). Nos testes: cofre em memória.
final cofreProvider = Provider<CofreSenhas>((ref) => const CofreSeguro());

/// Como abrir uma caixa de e-mail. Nos testes: servidor falso.
final novaCaixaProvider = Provider<CaixaDeEmail Function()>(
  (ref) => CaixaImapGmail.new,
);

final sincronizadorProvider = Provider<Sincronizador>(
  (ref) => Sincronizador(
    db: ref.watch(bancoProvider),
    cofre: ref.watch(cofreProvider),
    novaCaixa: ref.watch(novaCaixaProvider),
  ),
);

final contasProvider = StreamProvider<List<ContaEmail>>(
  (ref) => ref.watch(bancoProvider).watchContas(),
);

final pedidosParaRevisarProvider = StreamProvider<List<PedidoCompra>>(
  (ref) => ref.watch(bancoProvider).watchPedidosParaRevisar(),
);

class EstadoBusca {
  const EstadoBusca({this.buscando = false, this.ultima});
  final bool buscando;

  /// Resultado da última busca feita com o app aberto (null = nenhuma ainda).
  final List<ResultadoConta>? ultima;
}

/// Busca de pedidos nos e-mails: pelo botão ou sozinha ao abrir o app.
class BuscaPedidos extends Notifier<EstadoBusca> {
  @override
  EstadoBusca build() => const EstadoBusca();

  Future<void> buscar() async {
    if (state.buscando) return;
    state = EstadoBusca(buscando: true, ultima: state.ultima);
    try {
      final resultado = await ref.read(sincronizadorProvider).buscarTodas();
      state = EstadoBusca(ultima: resultado);
    } catch (_) {
      state = EstadoBusca(ultima: state.ultima);
      rethrow;
    }
  }

  /// Ao abrir (ou voltar para) o app: relê e-mails se o parser mudou e busca se
  /// a última busca tem mais de 6 horas. Falhas aparecem na tela de contas.
  Future<void> aoAbrir() async {
    if (state.buscando) return;
    await Importador(ref.read(bancoProvider)).reprocessarAntigos();
    if (await ref.read(sincronizadorProvider).precisaBuscar()) await buscar();
  }
}

final buscaPedidosProvider = NotifierProvider<BuscaPedidos, EstadoBusca>(
  BuscaPedidos.new,
);

// Os providers abaixo ainda devolvem dados vazios: as telas passam a ler do banco
// (resumo.dart, vendas.dart) na Fase 5.

final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);
final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);

/// Linhas `{categoria, qtd_comprada}` do mês selecionado.
final categoryMixProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  ref.watch(selectedYearProvider);
  ref.watch(selectedMonthProvider);
  return const [];
});

/// Totais do mês selecionado: `totalVendas` e `totalCompras`.
final dashboardProvider = FutureProvider<Map<String, double>>((ref) async {
  ref.watch(selectedYearProvider);
  ref.watch(selectedMonthProvider);
  return const {'totalVendas': 0.0, 'totalCompras': 0.0};
});

/// Ranking de compras `{nome, categoria, quantidade, valor_total}`.
final expenditureRankingProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({int? year, int? month})
    >((ref, periodo) async {
      return const [];
    });

// Vendas, clientes e fiado.

final saldosClientesProvider = StreamProvider<List<SaldoCliente>>(
  (ref) => ref.watch(bancoProvider).watchSaldosClientes(),
);

final clienteProvider = StreamProvider.autoDispose.family<Cliente, int>(
  (ref, id) => ref.watch(bancoProvider).watchCliente(id),
);

/// Vendas de um cliente, ou todas (null).
final vendasProvider = StreamProvider.autoDispose
    .family<List<VendaResumo>, int?>(
      (ref, clienteId) =>
          ref.watch(bancoProvider).watchVendas(clienteId: clienteId),
    );

final vendaProvider = StreamProvider.autoDispose.family<VendaResumo?, int>(
  (ref, id) => ref.watch(bancoProvider).watchVenda(id),
);

final itensDaVendaProvider = StreamProvider.autoDispose
    .family<List<ItemVenda>, int>(
      (ref, id) => ref.watch(bancoProvider).watchItensDaVenda(id),
    );

final pagamentosDaVendaProvider = StreamProvider.autoDispose
    .family<List<Pagamento>, int>(
      (ref, id) => ref.watch(bancoProvider).watchPagamentosDaVenda(id),
    );
