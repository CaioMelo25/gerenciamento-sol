import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';

import 'banco_de_teste.dart';

void main() {
  late AppDatabase db;
  late int ana;
  final out = DateTime.utc(2026, 10, 10, 15);
  final nov = DateTime.utc(2026, 11, 10, 15);
  final dez = DateTime.utc(2026, 12, 5, 15);

  setUp(() async {
    db = bancoDeTeste();
    ana = await db.adicionarCliente('Ana');
  });
  tearDown(() => db.close());

  test('lista as vendas com cliente, quanto foi pago e os itens', () async {
    await db.registrarVenda(data: out, total: 5000, pagoAgora: 5000);
    final fiado = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 8000,
      pagoAgora: 1000,
      itens: [
        (
          descricao: 'Kaiak',
          quantidade: 2,
          precoUnitario: 3000,
          produtoId: null,
        ),
        (
          descricao: 'Batom',
          quantidade: 1,
          precoUnitario: 2000,
          produtoId: null,
        ),
      ],
    );

    final todas = await db.watchVendas().first;
    expect([for (final v in todas) v.id], [fiado, isNot(fiado)]);
    final v = todas.first;
    expect((v.cliente, v.total, v.pago, v.falta), ('Ana', 8000, 1000, 7000));
    expect(v.itens, '2× Kaiak, 1× Batom');
    expect(todas.last.cliente, isNull);
    expect(todas.last.itens, isNull);

    expect(await db.watchVendas(clienteId: ana).first, hasLength(1));
    expect((await db.watchVenda(fiado).first)!.falta, 7000);
  });

  test('pagamento do cliente quita as vendas mais antigas primeiro', () async {
    final antiga = await db.registrarVenda(
      clienteId: ana,
      data: out,
      total: 3000,
      pagoAgora: 1000,
    );
    final nova = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 5000,
    );
    final quitada = await db.registrarVenda(
      clienteId: ana,
      data: out,
      total: 1000,
      pagoAgora: 1000,
    );

    await db.receberDoCliente(
      clienteId: ana,
      valor: 3500,
      data: dez,
      forma: 'PIX',
    );
    expect(await db.saldoDaVenda(antiga), 0);
    expect(await db.saldoDaVenda(nova), 3500);
    expect(await db.saldoDaVenda(quitada), 0);
    final pagamentos = await db.select(db.pagamentos).get();
    expect(
      pagamentos.where((p) => p.data.isAtSameMomentAs(dez)).map((p) => p.valor),
      [2000, 1500],
    );
    expect(
      pagamentos.every(
        (p) => !p.data.isAtSameMomentAs(dez) || p.forma == 'PIX',
      ),
      isTrue,
    );

    final saldo = (await db.watchSaldosClientes().first).single;
    expect(saldo.deve, 3500);
    expect(
      () => db.receberDoCliente(clienteId: ana, valor: 3501, data: dez),
      throwsArgumentError,
    );
    expect(
      () => db.receberDoCliente(clienteId: ana, valor: 0, data: dez),
      throwsArgumentError,
    );
  });

  test('excluir venda some com ela das contas do cliente', () async {
    final v = await db.registrarVenda(
      clienteId: ana,
      data: nov,
      total: 4000,
      pagoAgora: 500,
    );
    await db.excluirVenda(v);
    expect(await db.watchVendas().first, isEmpty);
    expect((await db.watchSaldosClientes().first).single.deve, 0);
  });

  test('editar cliente: nome sem espaços e telefone vazio vira nulo', () async {
    await db.editarCliente(ana, nome: '  Ana Paula ', telefone: ' ');
    final c = await db.watchCliente(ana).first;
    expect((c.nome, c.telefone), ('Ana Paula', null));
    expect(() => db.editarCliente(ana, nome: ' '), throwsArgumentError);
  });

  test(
    'produtos para venda: comprados por último primeiro, com o último preço',
    () async {
      await db.gravarPedido(
        pedidoDeTeste(out, [('Kaiak Masculino', 9000), ('Batom', 2000)]),
      );
      await db.gravarPedido(pedidoDeTeste(nov, [('Kaiak Masculino', 8500)]));
      await db.gravarPedido(pedidoDeTeste(dez, [('Sabonete Ekos', 1500)]));

      final produtos = await db.produtosParaVenda();
      expect(
        [for (final p in produtos) (p.nome, p.ultimoPreco)],
        [('Sabonete Ekos', 1500), ('Kaiak Masculino', 8500), ('Batom', 2000)],
      );
    },
  );

  group('lerReais', () {
    test('formatos que ela pode digitar', () {
      expect(lerReais('15'), 1500);
      expect(lerReais('15,5'), 1550);
      expect(lerReais('15,50'), 1550);
      expect(lerReais('R\$ 1.234,56'), 123456);
      expect(lerReais('15.50'), 1550);
      expect(lerReais('1.234'), 123400);
      expect(lerReais(' 0,99 '), 99);
    });

    test('vazio ou inválido é nulo', () {
      for (final s in ['', '  ', 'abc', '1,2,3', '15,555', '-5']) {
        expect(lerReais(s), isNull, reason: s);
      }
    });

    test('ida e volta com reaisSemSimbolo', () {
      for (final c in [0, 5, 99, 100, 123456]) {
        expect(lerReais(reaisSemSimbolo(c)), c);
      }
    });
  });
}
