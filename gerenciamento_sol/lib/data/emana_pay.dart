import 'package:drift/drift.dart';

import '../ingestion/relatorio_emana_pay.dart';
import 'database.dart';

/// O que a importação do relatório fez, para mostrar a ela.
typedef ResultadoEmanaPay = ({
  /// Pedidos (não cancelados) do relatório que já estavam no app pelos e-mails.
  int comEmail,

  /// Pedidos que só o relatório tem (sem os produtos).
  int semEmail,
  int cancelados,

  /// Σ "Lucro da Venda" dos pedidos não cancelados do relatório.
  int comissao,
  DateTime? desde,
  DateTime? ate,
});

/// Compras que valem nos números, uma linha por pedido: o que ela pagou e a
/// comissão. Pedido com relatório do Emana Pay usa os números dele (o que foi
/// cobrado e o que caiu na conta); só e-mail usa TOTAL − cashback e a CONSULTORIA;
/// só relatório entra sozinho. Cancelados não contam.
const comprasQueValem = '''
  SELECT p.data AS data,
         COALESCE(e.valor, COALESCE(p.total, 0) - COALESCE(p.cashback, 0)) AS gasto,
         COALESCE(e.lucro, p.consultoria, 0) AS comissao
    FROM pedidos_compra p
    LEFT JOIN pedidos_emana_pay e
      ON e.pedido_id = p.id AND e.status <> 'cancelado'
   WHERE p.status <> 'cancelado'
  UNION ALL
  SELECT data, valor, lucro FROM pedidos_emana_pay
   WHERE pedido_id IS NULL AND status <> 'cancelado'
''';

const _janela = Duration(days: 3);

extension EmanaPayDb on AppDatabase {
  /// Grava (ou atualiza, pelo número do pedido) as linhas do relatório e liga
  /// cada uma ao pedido do e-mail. Importar o mesmo relatório de novo não repete nada.
  Future<ResultadoEmanaPay> importarEmanaPay(List<LinhaEmanaPay> linhas) =>
      transaction(() async {
        for (final l in linhas) {
          final existente = await (select(
            pedidosEmanaPay,
          )..where((t) => t.numero.equals(l.numero))).getSingleOrNull();
          final dados = PedidosEmanaPayCompanion(
            numero: Value(l.numero),
            data: Value(l.data),
            valor: Value(l.valor),
            lucro: Value(l.lucro),
            status: Value(l.status),
            formaPagamento: Value(l.formaPagamento),
            parcelas: Value(l.parcelas),
          );
          if (existente == null) {
            await into(pedidosEmanaPay).insert(dados);
          } else {
            await (update(
              pedidosEmanaPay,
            )..where((t) => t.id.equals(existente.id))).write(
              l.status == StatusEmanaPay.cancelado
                  ? dados.copyWith(pedidoId: const Value(null))
                  : dados,
            );
          }
        }
        await ligarEmanaPay();

        final numeros = {for (final l in linhas) l.numero};
        final gravados = await (select(
          pedidosEmanaPay,
        )..where((t) => t.numero.isIn(numeros))).get();
        final validos = gravados.where(
          (e) => e.status != StatusEmanaPay.cancelado,
        );
        final datas = [for (final l in linhas) l.data]..sort();
        return (
          comEmail: validos.where((e) => e.pedidoId != null).length,
          semEmail: validos.where((e) => e.pedidoId == null).length,
          cancelados: gravados.length - validos.length,
          comissao: validos.fold(0, (s, e) => s + e.lucro),
          desde: datas.firstOrNull,
          ate: datas.lastOrNull,
        );
      });

  /// Liga as linhas soltas do relatório aos pedidos dos e-mails (datas até 3 dias
  /// de diferença): primeiro pelo valor pago; depois, para e-mail cujo cashback
  /// não foi lido, pela comissão (lucro entre 80% e 100% da CONSULTORIA), só
  /// quando não há dúvida (um candidato de cada lado).
  Future<void> ligarEmanaPay() async {
    final soltas =
        await (select(pedidosEmanaPay)
              ..where(
                (t) =>
                    t.pedidoId.isNull() &
                    t.status.equalsValue(StatusEmanaPay.cancelado).not(),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.data)]))
            .get();
    if (soltas.isEmpty) return;

    final ocupados = {
      for (final e in await (select(
        pedidosEmanaPay,
      )..where((t) => t.pedidoId.isNotNull())).get())
        e.pedidoId!,
    };
    final livres =
        (await (select(pedidosCompra)..where(
                  (t) =>
                      t.status.equalsValue(StatusCompra.cancelado).not() &
                      t.data.isBetweenValues(
                        soltas.first.data.subtract(_janela * 2),
                        soltas.last.data.add(_janela * 2),
                      ),
                ))
                .get())
            .where((p) => !ocupados.contains(p.id))
            .toList();

    bool perto(PedidoEmanaPay e, PedidoCompra p) =>
        e.data.difference(p.data).abs() <= _janela + const Duration(hours: 23);

    Future<void> ligar(PedidoEmanaPay e, PedidoCompra p) async {
      await (update(pedidosEmanaPay)..where((t) => t.id.equals(e.id))).write(
        PedidosEmanaPayCompanion(pedidoId: Value(p.id)),
      );
      livres.remove(p);
    }

    // 1) Pelo valor pago.
    final restantes = <PedidoEmanaPay>[];
    for (final e in soltas) {
      final candidatos =
          livres
              .where(
                (p) =>
                    perto(e, p) &&
                    ((p.total ?? 0) - (p.cashback ?? 0) - e.valor).abs() <= 1,
              )
              .toList()
            ..sort(
              (a, b) => a.data
                  .difference(e.data)
                  .abs()
                  .compareTo(b.data.difference(e.data).abs()),
            );
      if (candidatos.isEmpty) {
        restantes.add(e);
      } else {
        await ligar(e, candidatos.first);
      }
    }

    // 2) Pela comissão, só sem dúvida.
    bool combina(PedidoEmanaPay e, PedidoCompra p) =>
        perto(e, p) &&
        p.consultoria != null &&
        e.lucro > 0 &&
        e.lucro <= p.consultoria! + 1 &&
        e.lucro * 10 >= p.consultoria! * 8;
    final pares = [
      for (final e in restantes)
        for (final p in livres)
          if (combina(e, p)) (e, p),
    ];
    for (final (e, p) in pares) {
      final soUm =
          pares.where((x) => x.$1 == e).length == 1 &&
          pares.where((x) => x.$2 == p).length == 1;
      if (soUm) await ligar(e, p);
    }
  }
}
