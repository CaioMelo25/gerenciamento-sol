import 'package:drift/drift.dart';

import 'database.dart';

/// Pedido que precisa do olho dela, com os itens e o e-mail de onde veio.
typedef PedidoParaRevisar = ({
  PedidoCompra pedido,
  List<ItemCompra> itens,
  List<String> nomesDosItens,
});

extension RevisaoDb on AppDatabase {
  /// Pedidos com status `revisar`, do mais recente para o mais antigo.
  Stream<List<PedidoCompra>> watchPedidosParaRevisar() =>
      (select(pedidosCompra)
            ..where((t) => t.status.equalsValue(StatusCompra.revisar))
            ..orderBy([
              (t) => OrderingTerm(expression: t.data, mode: OrderingMode.desc),
            ]))
          .watch();

  Future<PedidoParaRevisar> pedidoParaRevisar(int pedidoId) async {
    final pedido = await (select(
      pedidosCompra,
    )..where((t) => t.id.equals(pedidoId))).getSingle();
    final linhas =
        await (select(itensCompra).join([
                innerJoin(
                  produtos,
                  produtos.id.equalsExp(itensCompra.produtoId),
                ),
              ])
              ..where(itensCompra.pedidoId.equals(pedidoId))
              ..orderBy([OrderingTerm(expression: itensCompra.id)]))
            .get();
    return (
      pedido: pedido,
      itens: [for (final l in linhas) l.readTable(itensCompra)],
      nomesDosItens: [for (final l in linhas) l.readTable(produtos).nome],
    );
  }

  /// O primeiro e-mail guardado deste pedido (compactado), se houver.
  Future<EmailBruto?> emailDoPedido(int pedidoId) =>
      (select(emailsBrutos)
            ..where((t) => t.pedidoId.equals(pedidoId))
            ..orderBy([(t) => OrderingTerm(expression: t.id)])
            ..limit(1))
          .getSingleOrNull();

  /// Ela conferiu: o pedido entra nas contas como está (ou com o cashback que ela
  /// viu no app da Natura, quando o e-mail não informa).
  Future<void> conferirPedido(int pedidoId, {int? cashback}) {
    if (cashback != null && cashback < 0) {
      throw ArgumentError.value(cashback, 'cashback', 'não pode ser negativo');
    }
    return (update(pedidosCompra)..where((t) => t.id.equals(pedidoId))).write(
      PedidosCompraCompanion(
        status: const Value(StatusCompra.conferido),
        cashback: cashback == null ? const Value.absent() : Value(cashback),
      ),
    );
  }
}
