import 'package:drift/drift.dart';

import '../ingestion/categorizador.dart' show categorizar;
import '../ingestion/deduplicacao.dart';
import '../ingestion/pedido_extraido.dart';
import 'database.dart';

/// Resultado de gravar um pedido: `novo` = não existia (nem vindo de outra conta).
typedef PedidoGravado = ({int id, bool novo});

extension ComprasDb on AppDatabase {
  /// Grava o pedido, a não ser que ele já exista (mesma impressão digital): nesse caso
  /// devolve o existente. Produtos novos ganham a categoria automática.
  Future<PedidoGravado> gravarPedido(PedidoExtraido pedido) =>
      transaction(() async {
        final digital = impressaoDigital(pedido);
        final existente = await (select(
          pedidosCompra,
        )..where((t) => t.impressaoDigital.equals(digital))).getSingleOrNull();
        if (existente != null) return (id: existente.id, novo: false);

        final id = await into(pedidosCompra).insert(
          PedidosCompraCompanion.insert(
            data: pedido.data,
            modelo: pedido.modelo,
            subtotal: Value(pedido.subtotal),
            consultoria: Value(pedido.consultoria),
            desconto: Value(pedido.desconto),
            cashback: Value(pedido.cashback),
            frete: Value(pedido.frete),
            total: Value(pedido.total),
            formaPagamento: Value(pedido.formaPagamento),
            impressaoDigital: digital,
            status: pedido.status == StatusPedido.ok
                ? StatusCompra.ok
                : StatusCompra.revisar,
            avisos: Value(pedido.avisos.join('\n')),
          ),
        );
        for (final item in pedido.itens) {
          await into(itensCompra).insert(
            ItensCompraCompanion.insert(
              pedidoId: id,
              produtoId: await _produtoPara(item.nome),
              marca: Value(item.marca),
              quantidade: item.quantidade,
              precoDe: item.precoDe,
              precoPor: item.precoPor,
              valor: item.valor,
            ),
          );
        }
        return (id: id, novo: true);
      });

  Future<int> _produtoPara(String nome) async {
    final normalizado = nomeNormalizado(nome);
    final existente = await (select(
      produtos,
    )..where((t) => t.nomeNormalizado.equals(normalizado))).getSingleOrNull();
    if (existente != null) return existente.id;
    final categoria = await (select(
      categorias,
    )..where((t) => t.nome.equals(categorizar(nome)))).getSingle();
    return into(produtos).insert(
      ProdutosCompanion.insert(
        nome: nome,
        nomeNormalizado: normalizado,
        categoriaId: categoria.id,
      ),
    );
  }

  /// A mãe escolheu outra categoria: vale para sempre (a automática não volta).
  Future<void> mudarCategoriaProduto(int produtoId, int categoriaId) =>
      (update(produtos)..where((t) => t.id.equals(produtoId))).write(
        ProdutosCompanion(
          categoriaId: Value(categoriaId),
          categoriaManual: const Value(true),
        ),
      );

  /// Pedido aprovado e depois cancelado pela Natura (ou marcado por ela).
  Future<void> marcarPedidoCancelado(int pedidoId) =>
      (update(pedidosCompra)..where((t) => t.id.equals(pedidoId))).write(
        const PedidosCompraCompanion(status: Value(StatusCompra.cancelado)),
      );

  Future<int> adicionarContaEmail(String endereco) => into(contasEmail).insert(
    ContasEmailCompanion.insert(endereco: endereco.trim().toLowerCase()),
  );

  Future<bool> emailJaGuardado(int contaId, String messageId) async =>
      await (select(emailsBrutos)..where(
            (t) => t.contaId.equals(contaId) & t.messageId.equals(messageId),
          ))
          .getSingleOrNull() !=
      null;

  Future<int> guardarEmail({
    required int contaId,
    required String messageId,
    int? uid,
    required DateTime data,
    required String assunto,
    required Uint8List conteudoGzip,
    required int versaoParser,
    required StatusEmail status,
    String? erro,
    int? pedidoId,
  }) => into(emailsBrutos).insert(
    EmailsBrutosCompanion.insert(
      contaId: contaId,
      messageId: messageId,
      uid: Value(uid),
      data: data,
      assunto: assunto,
      conteudoGzip: conteudoGzip,
      versaoParser: versaoParser,
      status: status,
      erro: Value(erro),
      pedidoId: Value(pedidoId),
    ),
  );
}
