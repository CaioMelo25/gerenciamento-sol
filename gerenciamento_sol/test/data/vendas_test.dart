import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/data/vendas.dart';

import 'banco_de_teste.dart';

void main() {
  late AppDatabase db;
  late int ana;
  late int bia;
  final nov = DateTime.utc(2026, 11, 20, 15);
  final dez = DateTime.utc(2026, 12, 5, 15);

  setUp(() async {
    db = bancoDeTeste();
    ana = await db.adicionarCliente('Ana');
    bia = await db.adicionarCliente('Bia', telefone: '61 90000-0000');
  });
  tearDown(() => db.close());

  test('venda à vista, fiado e parcial; fiado pago depois', () async {
    await db.registrarVenda(
      data: nov,
      total: 5000,
      pagoAgora: 5000,
    ); // sem cliente, à vista
    final fiado = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 8000,
    );
    await db.registrarVenda(
      clienteId: bia,
      data: dez,
      total: 12000,
      pagoAgora: 2000,
      formaPagamento: 'PIX',
      itens: [
        (
          descricao: 'Kaiak',
          quantidade: 1,
          precoUnitario: 12000,
          produtoId: null,
        ),
      ],
    );
    await db.registrarPagamento(vendaId: fiado, valor: 3000, data: dez);

    final nov26 = await db.watchResumoMes(2026, 11).first;
    expect((nov26.vendi, nov26.recebiDeClientes), (13000, 5000));

    final dez26 = await db.watchResumoMes(2026, 12).first;
    expect((dez26.vendi, dez26.recebiDeClientes), (12000, 5000));
    // a receber = 8000 − 3000 (Ana) + 12000 − 2000 (Bia)
    expect(dez26.aReceber, 15000);
    expect(dez26.caixa, 5000); // sem compras: só o que entrou

    final saldos = await db.watchSaldosClientes().first;
    expect(
      [for (final s in saldos) (s.nome, s.deve)],
      [('Bia', 10000), ('Ana', 5000)],
    );
    expect(await db.saldoDaVenda(fiado), 5000);
    expect(await db.select(db.itensVenda).get(), hasLength(1));
  });

  test('não aceita pagar mais do que falta', () async {
    final v = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 3000,
      pagoAgora: 1000,
    );
    expect(
      () => db.registrarPagamento(vendaId: v, valor: 2001, data: dez),
      throwsArgumentError,
    );
    await db.registrarPagamento(vendaId: v, valor: 2000, data: dez);
    expect(await db.saldoDaVenda(v), 0);
  });

  test('fiado sem cliente, valor zerado ou pago a mais são recusados', () {
    expect(
      () => db.registrarVenda(data: nov, total: 1000),
      throwsArgumentError,
    );
    expect(
      () => db.registrarVenda(clienteId: ana, data: nov, total: 0),
      throwsArgumentError,
    );
    expect(
      () => db.registrarVenda(
        clienteId: ana,
        data: nov,
        total: 1000,
        pagoAgora: 1001,
      ),
      throwsArgumentError,
    );
    expect(() => db.adicionarCliente('  '), throwsArgumentError);
  });

  test('apagar a venda apaga os pagamentos e itens dela', () async {
    final v = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 3000,
      pagoAgora: 1000,
      itens: [
        (
          descricao: 'Batom',
          quantidade: 2,
          precoUnitario: 1500,
          produtoId: null,
        ),
      ],
    );
    await (db.delete(db.vendas)..where((t) => t.id.equals(v))).go();
    expect(await db.select(db.pagamentos).get(), isEmpty);
    expect(await db.select(db.itensVenda).get(), isEmpty);
  });
}
