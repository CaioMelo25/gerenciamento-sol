import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:enough_mail/mime.dart';

import '../data/compras.dart';
import '../data/database.dart';
import 'parser_natura.dart';

enum ResultadoEmail {
  /// Pedido novo gravado.
  pedidoNovo,

  /// Pedido que já existia (o mesmo e-mail em outra conta): só ligado a ele.
  pedidoRepetido,

  /// Não é aprovação de pedido; guardado sem pedido.
  ignorado,

  /// Não deu para ler; guardado com o erro, para reprocessar depois.
  erro,

  /// Este e-mail desta conta já estava guardado: nada feito.
  jaGuardado,
}

typedef _Lido = ({ResultadoEmail resultado, int? pedidoId, String? erro});

/// E-mail bruto (.eml) → banco: guarda o original, lê o pedido e evita repetidos,
/// tudo numa transação.
class Importador {
  Importador(
    this.db, {
    this.parser = const ParserNatura(),
    this.versao = versaoParser,
  });

  final AppDatabase db;
  final ParserNatura parser;

  /// Versão gravada em cada e-mail (só os testes usam outra).
  final int versao;

  Future<ResultadoEmail> importar({
    required int contaId,
    required Uint8List bruto,
    int? uid,
  }) async {
    final email = MimeMessage.parseFromData(bruto);
    final messageId =
        email.getHeaderValue('message-id')?.trim() ??
        'sem-id:${sha256.convert(bruto)}';

    return db.transaction(() async {
      if (await db.emailJaGuardado(contaId, messageId)) {
        return ResultadoEmail.jaGuardado;
      }
      final lido = await _lerEGravar(email);
      await db.guardarEmail(
        contaId: contaId,
        messageId: messageId,
        uid: uid,
        data: (email.decodeDate() ?? DateTime.now()).toUtc(),
        assunto: email.decodeSubject() ?? '',
        conteudoGzip: Uint8List.fromList(gzip.encode(bruto)),
        versaoParser: versao,
        status: _statusEmail(lido.resultado),
        erro: lido.erro,
        pedidoId: lido.pedidoId,
      );
      return lido.resultado;
    });
  }

  /// Relê os e-mails guardados com parser mais antigo que [versao] e refaz os pedidos
  /// deles. Pedidos que ela conferiu ou cancelou ficam como estão. Devolve quantos
  /// e-mails foram relidos.
  Future<int> reprocessarAntigos() => db.transaction(() async {
    final antigos = await (db.select(
      db.emailsBrutos,
    )..where((t) => t.versaoParser.isSmallerThanValue(versao))).get();
    if (antigos.isEmpty) return 0;

    final pedidosAntigos = {
      for (final e in antigos)
        if (e.pedidoId != null) e.pedidoId!,
    };
    final escolhasDela = {
      for (final p
          in await (db.select(db.pedidosCompra)..where(
                (t) =>
                    t.id.isIn(pedidosAntigos) &
                    t.status.isInValues([
                      StatusCompra.cancelado,
                      StatusCompra.conferido,
                    ]),
              ))
              .get())
        p.id,
    };
    final refazer = pedidosAntigos.difference(escolhasDela);
    // E-mails (de qualquer versão) ligados aos pedidos refeitos também são relidos,
    // para não ficarem sem pedido.
    final emails =
        await (db.select(db.emailsBrutos)
              ..where(
                (t) =>
                    t.versaoParser.isSmallerThanValue(versao) |
                    t.pedidoId.isIn(refazer),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    await (db.delete(db.pedidosCompra)..where((t) => t.id.isIn(refazer))).go();

    for (final e in emails) {
      if (e.pedidoId != null && escolhasDela.contains(e.pedidoId)) {
        await _atualizarEmail(e.id, versaoParser: Value(versao));
        continue;
      }
      final email = MimeMessage.parseFromData(descompactar(e.conteudoGzip));
      final lido = await _lerEGravar(email);
      await _atualizarEmail(
        e.id,
        versaoParser: Value(versao),
        status: Value(_statusEmail(lido.resultado)),
        erro: Value(lido.erro),
        pedidoId: Value(lido.pedidoId),
      );
    }
    return emails.length;
  });

  Future<_Lido> _lerEGravar(MimeMessage email) async {
    if (!parser.ehAprovacao(email)) {
      return (resultado: ResultadoEmail.ignorado, pedidoId: null, erro: null);
    }
    try {
      final gravado = await db.gravarPedido(parser.ler(email));
      return (
        resultado: gravado.novo
            ? ResultadoEmail.pedidoNovo
            : ResultadoEmail.pedidoRepetido,
        pedidoId: gravado.id,
        erro: null,
      );
    } on FormatException catch (e) {
      return (resultado: ResultadoEmail.erro, pedidoId: null, erro: e.message);
    }
  }

  Future<void> _atualizarEmail(
    int id, {
    Value<int> versaoParser = const Value.absent(),
    Value<StatusEmail> status = const Value.absent(),
    Value<String?> erro = const Value.absent(),
    Value<int?> pedidoId = const Value.absent(),
  }) => (db.update(db.emailsBrutos)..where((t) => t.id.equals(id))).write(
    EmailsBrutosCompanion(
      versaoParser: versaoParser,
      status: status,
      erro: erro,
      pedidoId: pedidoId,
    ),
  );

  static StatusEmail _statusEmail(ResultadoEmail r) => switch (r) {
    ResultadoEmail.ignorado => StatusEmail.ignorado,
    ResultadoEmail.erro => StatusEmail.erro,
    _ => StatusEmail.importado,
  };

  /// O .eml original de volta (para reprocessar ou mostrar na tela de revisão).
  static Uint8List descompactar(Uint8List conteudoGzip) =>
      Uint8List.fromList(gzip.decode(conteudoGzip));
}
