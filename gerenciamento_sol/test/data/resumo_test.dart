import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/datas.dart';
import 'package:gerenciamento_sol/data/resumo.dart';

void main() {
  group('ratear', () {
    test('divide proporcionalmente sem perder centavo', () {
      expect(ratear(1000, [1, 1, 1]), [334, 333, 333]);
      expect(ratear(14217, [5593, 2984, 7807]).fold(0, (a, b) => a + b), 14217);
      expect(ratear(100, [0, 0]), [50, 50]);
      expect(ratear(0, [10, 20]), [0, 0]);
      expect(ratear(500, []), isEmpty);
    });
  });

  group('datas em Brasília', () {
    test('mês começa às 03:00 UTC', () {
      final p = periodoDoMes(2026, 12);
      expect(p.inicio, DateTime.utc(2026, 12, 1, 3));
      expect(p.fim, DateTime.utc(2027, 1, 1, 3));
    });
    test('compra às 23h de 30/11 em Brasília é de novembro', () {
      final instante = DateTime.utc(
        2026,
        12,
        1,
        2,
      ); // 23:00 de 30/11 em Brasília
      expect(diaEmBrasilia(instante), '2026-11-30');
      expect(instante.isBefore(periodoDoMes(2026, 12).inicio), isTrue);
    });
  });
}
