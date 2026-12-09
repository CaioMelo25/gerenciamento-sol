import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/datas.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/relatorios.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/data/vendas.dart';

import 'banco_de_teste.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = bancoDeTeste());
  tearDown(() => db.close());

  final nov = DateTime.utc(2026, 11, 10, 15);
  final dez = DateTime.utc(2026, 12, 5, 15);

  Future<int> produto(String nome) async => (await (db.select(
    db.produtos,
  )..where((t) => t.nome.equals(nome))).getSingle()).id;

  ItemVendaNovo item(int? produtoId, int qtd, int preco) => (
    descricao: 'x',
    quantidade: qtd,
    precoUnitario: preco,
    produtoId: produtoId,
  );

  test(
    'compras do mês por produto: frete e cashback rateados, soma = gastei',
    () async {
      // 6000 + 4000 + frete 1000 − cashback 2000 = 9000 de gasto real
      await db.gravarPedido(
        pedidoDeTeste(
          dez,
          [('Kaiak Masculino', 6000), ('Batom Faces', 4000)],
          frete: 1000,
          cashback: 2000,
        ),
      );
      await db.gravarPedido(pedidoDeTeste(nov, [('Kaiak Masculino', 9999)]));

      final compras = await db.watchComprasDoMes(2026, 12).first;
      expect(
        [for (final c in compras) (c.nome, c.quantidade, c.centavos)],
        [('Kaiak Masculino', 1, 5400), ('Batom Faces', 1, 3600)],
      );
      expect(compras.first.categoria, 'Perfumes');
      final gastei = (await db.watchResumoMes(2026, 12).first).gastei;
      expect(compras.fold<int>(0, (s, c) => s + c.centavos), gastei);
    },
  );

  test(
    'custo médio: média do gasto real por unidade entre os pedidos',
    () async {
      await db.gravarPedido(pedidoDeTeste(nov, [('Kaiak Masculino', 8000)]));
      await db.gravarPedido(
        pedidoDeTeste(dez, [
          ('Kaiak Masculino', 9000),
          ('Kaiak Masculino', 9000),
        ]),
      );
      final kaiak = await produto('Kaiak Masculino');
      expect((await db.custosMedios())[kaiak], 8667); // 26000 / 3
    },
  );

  test('lucro: só vendas com produtos da lista; comissão soma', () async {
    await db.gravarPedido(
      pedidoDeTeste(dez, [
        ('Kaiak Masculino', 6000),
        ('Amostra Kaiak', 0),
      ], consultoria: 1800),
    );
    final kaiak = await produto('Kaiak Masculino');
    final amostra = await produto('Amostra Kaiak');

    // com produtos: 2 Kaiak a 9000 + amostra dada junto → custo 12000
    await db.registrarVenda(
      data: dez,
      total: 18000,
      pagoAgora: 18000,
      itens: [item(kaiak, 2, 9000), item(amostra, 1, 0)],
    );
    // sem produtos, e com produto digitado à mão: ficam fora
    await db.registrarVenda(data: dez, total: 5000, pagoAgora: 5000);
    await db.registrarVenda(
      data: dez,
      total: 3000,
      pagoAgora: 3000,
      itens: [item(null, 1, 3000)],
    );
    // venda de novembro não entra em dezembro
    await db.registrarVenda(
      data: nov,
      total: 9000,
      pagoAgora: 9000,
      itens: [item(kaiak, 1, 9000)],
    );

    final lucro = await db.watchLucroMes(2026, 12).first;
    expect(
      (
        lucro.vendasComProdutos,
        lucro.custo,
        lucro.comissoes,
        lucro.quantasSemProdutos,
      ),
      (18000, 12000, 1800, 2),
    );
    expect(lucro.lucro, 7800);
  });

  test('ano: mês a mês no horário de Brasília, meses vazios zerados', () async {
    // 23h de 31/12/2025 em Brasília: é dezembro de 2025, fora de 2026
    await db.gravarPedido(
      pedidoDeTeste(DateTime.utc(2026, 1, 1, 2), [('Batom Faces', 1111)]),
    );
    await db.gravarPedido(
      pedidoDeTeste(
        DateTime.utc(2026, 1, 1, 4),
        [('Kaiak Masculino', 5000)],
        consultoria: 1300,
        cashback: 1000,
      ),
    );
    final ana = await db.adicionarCliente('Ana');
    final v = await db.registrarVenda(clienteId: ana, data: nov, total: 7000);
    await db.registrarPagamento(vendaId: v, valor: 2000, data: dez);

    final ano = await db.watchAno(2026).first;
    expect(ano, hasLength(12));
    expect(ano[0], (
      mes: 1,
      gastei: 4000,
      comissoes: 1300,
      vendi: 0,
      recebiDeClientes: 0,
    ));
    expect((ano[10].vendi, ano[10].recebiDeClientes), (7000, 0));
    expect((ano[11].vendi, ano[11].recebiDeClientes), (0, 2000));
    expect(
      ano.where((m) => m.mes > 1 && m.mes < 11).every((m) => m.gastei == 0),
      isTrue,
    );

    // confere com o resumo do mês, que usa outra consulta
    for (final m in ano) {
      final r = await db.watchResumoMes(2026, m.mes).first;
      expect(
        (m.gastei, m.comissoes, m.vendi, m.recebiDeClientes),
        (r.gastei, r.comissoes, r.vendi, r.recebiDeClientes),
        reason: 'mês ${m.mes}',
      );
    }
    expect((await db.watchAno(2025).first)[11].gastei, 1111);
    expect(mesEmBrasilia(DateTime.utc(2026, 1, 1, 2)), (ano: 2025, mes: 12));
  });

  test(
    'estoque: comprado − vendido, sem amostras e sem o que acabou',
    () async {
      await db.gravarPedido(
        pedidoDeTeste(nov, [
          ('Kaiak Masculino', 9000),
          ('Kaiak Masculino', 9000),
          ('Kaiak Masculino', 9000),
          ('Batom Faces', 2000),
          ('Amostra Kaiak', 0),
        ]),
      );
      final kaiak = await produto('Kaiak Masculino');
      final batom = await produto('Batom Faces');
      await db.registrarVenda(
        data: dez,
        total: 14000,
        pagoAgora: 14000,
        itens: [item(kaiak, 1, 12000), item(batom, 1, 2000)],
      );

      final estoque = await db.watchEstoque().first;
      expect(
        [
          for (final e in estoque)
            (e.nome, e.comprou, e.vendeu, e.custoUnitario),
        ],
        [('Kaiak Masculino', 3, 1, 9000)],
      );
    },
  );
}
