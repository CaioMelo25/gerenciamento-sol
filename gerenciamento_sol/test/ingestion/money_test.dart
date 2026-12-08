import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/ingestion/money.dart';

void main() {
  group('centavos', () {
    final casos = {
      'R\$ 55,93': 5593,
      '309.59': 30959,
      'R\$ 195.29': 19529,
      '- R\$ R\$ 62,18': 6218,
      'R\$ R\$ 179,94': 17994,
      'GRÁTIS': 0,
      'R\$ 0,00': 0,
      '0.00': 0,
      'R\$ 1.234,56': 123456,
      '1,234.56': 123456,
      '1234.56': 123456,
      'R\$ 12.345,00': 1234500,
      '42': 4200,
    };
    casos.forEach((texto, esperado) {
      test('"$texto" → $esperado', () => expect(centavos(texto), esperado));
    });

    test('rejeita texto que não é valor', () {
      expect(() => centavos('R\$ abc'), throwsFormatException);
    });
  });

  group('pareceDinheiro', () {
    test('reconhece os formatos dos e-mails', () {
      for (final t in [
        'R\$ 74,83',
        '195.29',
        '- R\$ R\$ 4,98',
        'GRÁTIS',
        'R\$ R\$ 163,84',
      ]) {
        expect(pareceDinheiro(t), isTrue, reason: t);
      }
    });
    test('não confunde nome de produto nem rótulo', () {
      for (final t in [
        'Batom Matte Faces 3,5g',
        'SUBTOTAL (R\$)',
        'Qtd.',
        'Desodorante 70 ml',
      ]) {
        expect(pareceDinheiro(t), isFalse, reason: t);
      }
    });
  });
}
