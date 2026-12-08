import 'dart:convert';
import 'dart:io';

import 'package:enough_mail/mime.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/ingestion/parser_natura.dart';
import 'package:gerenciamento_sol/ingestion/pedido_extraido.dart';

/// Teste "golden": cada fixture X.eml (e-mail real anonimizado) tem um X.esperado.json,
/// gerado por tools/gerar_esperado.py (implementação independente, em Python) e conferido
/// à mão. O parser em Dart precisa chegar exatamente no mesmo resultado.
void main() {
  const parser = ParserNatura();
  final fixtures =
      Directory('test/fixtures/emails')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.eml'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test(
    'há fixtures para testar',
    () => expect(fixtures.length, greaterThanOrEqualTo(20)),
  );

  for (final eml in fixtures) {
    final nome = eml.uri.pathSegments.last;
    test(nome, () {
      final email = MimeMessage.parseFromData(eml.readAsBytesSync());
      expect(parser.ehAprovacao(email), isTrue);

      final pedido = parser.ler(email);
      final esperado = jsonDecode(
        File(
          eml.path.replaceFirst(RegExp(r'\.eml$'), '.esperado.json'),
        ).readAsStringSync(),
      );
      expect(pedido.toJson(), esperado);
    });
  }

  test(
    'gasto real desconta o cashback (pedido conferido no app da Natura)',
    () {
      final eml = fixtures.firstWhere(
        (f) => f.path.contains('conferido-no-app'),
      );
      final pedido = parser.lerBytes(eml.readAsBytesSync());
      expect(pedido.status, StatusPedido.ok);
      expect(pedido.total, 16384);
      expect(pedido.cashback, 2167);
      expect(
        pedido.gastoReal,
        14217,
      ); // o app da Natura mostra R$ 142,17 pago em PIX
    },
  );
}
