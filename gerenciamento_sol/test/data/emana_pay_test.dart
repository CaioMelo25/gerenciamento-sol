import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/emana_pay.dart';
import 'package:gerenciamento_sol/data/relatorios.dart';
import 'package:gerenciamento_sol/data/resumo.dart';

import '../ingestion/planilha_falsa.dart';
import 'banco_de_teste.dart';

DateTime dia(int mes, int d, [int hora = 15]) =>
    DateTime.utc(2026, mes, d, hora);

void main() {
  late AppDatabase db;
  setUp(() => db = bancoDeTeste());
  tearDown(() => db.close());

  Future<int?> ligadoA(String numero) async => (await (db.select(
    db.pedidosEmanaPay,
  )..where((t) => t.numero.equals(numero))).getSingle()).pedidoId;

  // E-mail: 262,78 − cashback 17,64 = 245,14 pagos; CONSULTORIA 73,54.
  final novembro = pedidoDeTeste(
    dia(11, 20, 10),
    [('Kaiak', 26278)],
    consultoria: 7354,
    cashback: 1764,
  );
  // E-mail sem o cashback lido: diz 193,51, mas o Emana Pay cobrou 173,50.
  final outubro = pedidoDeTeste(dia(10, 10, 12), [
    ('Ekos', 19351),
  ], consultoria: 2603);
  final relatorio = [
    linhaLida(dia(11, 20), '1', 24514, 6250),
    linhaLida(dia(10, 10), '2', 17350, 2552),
    linhaLida(dia(11, 16), '3', 10656, 2771, status: StatusEmanaPay.aReceber),
    linhaLida(dia(11, 20), '4', 24678, 0, status: StatusEmanaPay.cancelado),
  ];

  test('liga pelo valor pago e, sem dúvida, pela comissão', () async {
    final nov = await db.gravarPedido(novembro);
    final out = await db.gravarPedido(outubro);

    final r = await db.importarEmanaPay(relatorio);
    expect((r.comEmail, r.semEmail, r.cancelados), (2, 1, 1));
    expect(r.comissao, 6250 + 2552 + 2771);
    expect((r.desde, r.ate), (dia(10, 10), dia(11, 20)));
    expect(await ligadoA('1'), nov.id);
    expect(await ligadoA('2'), out.id);
    expect(await ligadoA('3'), isNull);
    expect(await ligadoA('4'), isNull);
  });

  test('números do mês: o que foi cobrado e a comissão que caiu', () async {
    await db.gravarPedido(novembro);
    await db.gravarPedido(outubro);
    var nov = await db.watchResumoMes(2026, 11).first;
    expect((nov.gastei, nov.comissoes), (24514, 7354)); // só o e-mail

    await db.importarEmanaPay(relatorio);
    nov = await db.watchResumoMes(2026, 11).first;
    // 245,14 (com e-mail) + 106,56 (só no relatório); cancelado não conta.
    expect((nov.gastei, nov.comissoes), (24514 + 10656, 6250 + 2771));
    final out = await db.watchResumoMes(2026, 10).first;
    expect((out.gastei, out.comissoes), (17350, 2552));

    final ano = {for (final m in await db.watchAno(2026).first) m.mes: m};
    expect((ano[11]!.gastei, ano[11]!.comissoes), (24514 + 10656, 6250 + 2771));
    expect((await db.watchLucroMes(2026, 11).first).comissoes, 6250 + 2771);
  });

  test('importar de novo não repete; muda a situação quando muda', () async {
    await db.gravarPedido(novembro);
    await db.importarEmanaPay(relatorio);
    final pago = [
      for (final l in relatorio)
        l.numero == '3' ? linhaLida(l.data, '3', l.valor, l.lucro) : l,
    ];
    final r = await db.importarEmanaPay(pago);
    expect((r.comEmail, r.semEmail), (1, 2));
    expect(await db.select(db.pedidosEmanaPay).get(), hasLength(4));
    final tres = await (db.select(
      db.pedidosEmanaPay,
    )..where((t) => t.numero.equals('3'))).getSingle();
    expect(tres.status, StatusEmanaPay.pago);
  });

  test(
    'e-mail que chega depois do relatório liga e não conta duas vezes',
    () async {
      await db.importarEmanaPay([linhaLida(dia(12, 1), '5', 14217, 3697)]);
      expect((await db.watchResumoMes(2026, 12).first).gastei, 14217);

      final p = await db.gravarPedido(
        pedidoDeTeste(
          dia(12, 2, 9),
          [('Tododia', 16384)],
          consultoria: 4265,
          cashback: 2167,
        ),
      );
      expect(await ligadoA('5'), p.id);
      final dez = await db.watchResumoMes(2026, 12).first;
      expect((dez.gastei, dez.comissoes), (14217, 3697));
    },
  );

  test('pedido refeito (reprocessar e-mails) volta a ser ligado', () async {
    final p = await db.gravarPedido(novembro);
    await db.importarEmanaPay(relatorio);
    await (db.delete(db.pedidosCompra)..where((t) => t.id.equals(p.id))).go();
    expect(await ligadoA('1'), isNull);

    final refeito = await db.gravarPedido(novembro);
    expect(await ligadoA('1'), refeito.id);
  });

  test('na dúvida (dois e-mails parecidos) não liga', () async {
    await db.gravarPedido(
      pedidoDeTeste(dia(11, 5), [('A', 10000)], consultoria: 3000),
    );
    await db.gravarPedido(
      pedidoDeTeste(dia(11, 5), [('B', 12000)], consultoria: 3100),
    );
    await db.importarEmanaPay([linhaLida(dia(11, 5), '6', 9000, 2900)]);
    expect(await ligadoA('6'), isNull);
  });

  test('data longe demais não liga, mesmo com o mesmo valor', () async {
    await db.gravarPedido(
      pedidoDeTeste(dia(11, 1), [('A', 10000)], consultoria: 3000),
    );
    await db.importarEmanaPay([linhaLida(dia(11, 9), '7', 10000, 2600)]);
    expect(await ligadoA('7'), isNull);
  });
}
