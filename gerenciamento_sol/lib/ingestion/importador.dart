import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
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

/// E-mail bruto (.eml) → banco: guarda o original, lê o pedido e evita repetidos,
/// tudo numa transação.
class Importador {
  Importador(this.db, {this.parser = const ParserNatura()});

  final AppDatabase db;
  final ParserNatura parser;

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
      var resultado = ResultadoEmail.ignorado;
      int? pedidoId;
      String? erro;
      if (parser.ehAprovacao(email)) {
        try {
          final gravado = await db.gravarPedido(parser.ler(email));
          pedidoId = gravado.id;
          resultado = gravado.novo
              ? ResultadoEmail.pedidoNovo
              : ResultadoEmail.pedidoRepetido;
        } on FormatException catch (e) {
          erro = e.message;
          resultado = ResultadoEmail.erro;
        }
      }
      await db.guardarEmail(
        contaId: contaId,
        messageId: messageId,
        uid: uid,
        data: (email.decodeDate() ?? DateTime.now()).toUtc(),
        assunto: email.decodeSubject() ?? '',
        conteudoGzip: Uint8List.fromList(gzip.encode(bruto)),
        versaoParser: versaoParser,
        status: switch (resultado) {
          ResultadoEmail.ignorado => StatusEmail.ignorado,
          ResultadoEmail.erro => StatusEmail.erro,
          _ => StatusEmail.importado,
        },
        erro: erro,
        pedidoId: pedidoId,
      );
      return resultado;
    });
  }

  /// O .eml original de volta (para reprocessar ou mostrar na tela de revisão).
  static Uint8List descompactar(Uint8List conteudoGzip) =>
      Uint8List.fromList(gzip.decode(conteudoGzip));
}
