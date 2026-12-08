import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/datas.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/ingestion/categorizador.dart';
import 'package:gerenciamento_sol/ingestion/importador.dart';

import 'banco_de_teste.dart';

/// Importa as fixtures (e-mails reais anonimizados) e confere o banco contra os
/// .esperado.json, que vêm da implementação independente em Python.
void main() {
  final emls =
      Directory('test/fixtures/emails')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.eml'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  final esperados = [
    for (final f in emls)
      jsonDecode(
            File(
              f.path.replaceFirst(RegExp(r'\.eml$'), '.esperado.json'),
            ).readAsStringSync(),
          )
          as Map<String, dynamic>,
  ];

  late AppDatabase db;
  late Importador importador;
  late int conta1;
  late int conta2;

  setUp(() async {
    db = bancoDeTeste();
    importador = Importador(db);
    conta1 = await db.adicionarContaEmail('conta1@example.com');
    conta2 = await db.adicionarContaEmail('conta2@example.com');
  });
  tearDown(() => db.close());

  Future<List<ResultadoEmail>> importarTodos(int conta) async => [
    for (final f in emls)
      await importador.importar(contaId: conta, bruto: f.readAsBytesSync()),
  ];

  test('categorias padrão criadas no primeiro uso, com cor', () async {
    final cats = await (db.select(
      db.categorias,
    )..orderBy([(t) => OrderingTerm(expression: t.ordem)])).get();
    expect(cats.map((c) => c.nome), categorias);
    expect(cats.every((c) => c.cor != 0), isTrue);
  });

  test(
    'cada e-mail vira um pedido, com itens e status iguais ao esperado',
    () async {
      expect(
        await importarTodos(conta1),
        everyElement(ResultadoEmail.pedidoNovo),
      );

      final pedidos = await db.select(db.pedidosCompra).get();
      expect(pedidos, hasLength(emls.length));
      final itens = await db.select(db.itensCompra).get();
      expect(
        itens,
        hasLength(
          esperados.fold<int>(0, (s, e) => s + (e['itens'] as List).length),
        ),
      );
      expect(
        pedidos.where((p) => p.status == StatusCompra.revisar).length,
        esperados.where((e) => e['status'] == 'revisar').length,
      );
      final emails = await db.select(db.emailsBrutos).get();
      expect(emails.every((e) => e.pedidoId != null), isTrue);
    },
  );

  test('mesmo e-mail de novo na mesma conta: nada muda', () async {
    await importarTodos(conta1);
    expect(
      await importarTodos(conta1),
      everyElement(ResultadoEmail.jaGuardado),
    );
    expect(await db.select(db.emailsBrutos).get(), hasLength(emls.length));
  });

  test(
    'mesmo pedido chegando em outra conta: liga ao pedido existente, sem duplicar',
    () async {
      await importarTodos(conta1);
      expect(
        await importarTodos(conta2),
        everyElement(ResultadoEmail.pedidoRepetido),
      );
      expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
      expect(
        await db.select(db.emailsBrutos).get(),
        hasLength(2 * emls.length),
      );
    },
  );

  test('o e-mail original fica guardado e volta igual', () async {
    await importador.importar(
      contaId: conta1,
      bruto: emls.first.readAsBytesSync(),
    );
    final guardado = await db.select(db.emailsBrutos).getSingle();
    expect(
      Importador.descompactar(guardado.conteudoGzip),
      emls.first.readAsBytesSync(),
    );
  });

  test(
    'e-mail que não é aprovação de pedido é guardado como ignorado',
    () async {
      final bruto = utf8.encode(
        'From: Natura <email@cf.natura.com>\r\n'
        'Subject: Seu pedido foi cancelado\r\n'
        'Message-ID: <cancelado@fixture.example.invalid>\r\n'
        'Date: Tue, 25 Nov 2026 10:00:00 -0300\r\n'
        'Content-Type: text/plain; charset=utf-8\r\n\r\nCancelado.\r\n',
      );
      expect(
        await importador.importar(contaId: conta1, bruto: bruto),
        ResultadoEmail.ignorado,
      );
      final e = await db.select(db.emailsBrutos).getSingle();
      expect((e.status, e.pedidoId), (StatusEmail.ignorado, null));
    },
  );

  test(
    'resumo de cada mês bate com os e-mails (gasto = total − cashback)',
    () async {
      await importarTodos(conta1);
      final meses = {
        for (final e in esperados)
          diaEmBrasilia(DateTime.parse(e['data'] as String)).substring(0, 7),
      };
      for (final m in meses) {
        final (ano, mes) = (
          int.parse(m.substring(0, 4)),
          int.parse(m.substring(5)),
        );
        final doMes = esperados.where(
          (e) =>
              diaEmBrasilia(DateTime.parse(e['data'] as String)).startsWith(m),
        );
        final resumo = await db.watchResumoMes(ano, mes).first;
        expect(
          resumo.gastei,
          doMes.fold(
            0,
            (s, e) =>
                s +
                ((e['total'] as int?) ?? 0) -
                ((e['cashback'] as int?) ?? 0),
          ),
          reason: m,
        );
        expect(
          resumo.comissoes,
          doMes.fold(0, (s, e) => s + ((e['consultoria'] as int?) ?? 0)),
          reason: m,
        );

        final porCategoria = await db.watchGastosPorCategoria(ano, mes).first;
        expect(
          porCategoria.fold(0, (s, c) => s + c.centavos),
          resumo.gastei,
          reason: 'rateio por categoria soma o gasto do mês ($m)',
        );
      }
    },
  );

  test(
    'pedido de 08/12/2026 conferido no app da Natura: gasto R\$ 142,17',
    () async {
      await importarTodos(conta1);
      final resumo = await db.watchResumoMes(2026, 12).first;
      // 04/12 também é de dezembro: confere só que o 08/12 entra com 142,17.
      final pedidos = await db.select(db.pedidosCompra).get();
      final p = pedidos.singleWhere(
        (p) => diaEmBrasilia(p.data) == '2026-12-08',
      );
      expect(p.total! - p.cashback!, 14217);
      expect(resumo.gastei, greaterThanOrEqualTo(14217));
    },
  );

  test('pedido cancelado sai do gasto e das comissões', () async {
    await importarTodos(conta1);
    final antes = await db.watchResumoMes(2026, 12).first;
    final p = (await db.select(db.pedidosCompra).get()).singleWhere(
      (p) => diaEmBrasilia(p.data) == '2026-12-08',
    );
    await db.marcarPedidoCancelado(p.id);
    final depois = await db.watchResumoMes(2026, 12).first;
    expect(antes.gastei - depois.gastei, 14217);
    expect(antes.comissoes - depois.comissoes, p.consultoria);
  });

  test(
    'categoria escolhida por ela vale, e o produto não se repete entre pedidos',
    () async {
      await importarTodos(conta1);
      final produtos = await db.select(db.produtos).get();
      final nomes = produtos.map((p) => p.nomeNormalizado).toSet();
      expect(nomes, hasLength(produtos.length));

      final outros = await (db.select(
        db.categorias,
      )..where((t) => t.nome.equals(categoriaOutros))).getSingle();
      await db.mudarCategoriaProduto(produtos.first.id, outros.id);
      final mudado = await (db.select(
        db.produtos,
      )..where((t) => t.id.equals(produtos.first.id))).getSingle();
      expect((mudado.categoriaId, mudado.categoriaManual), (outros.id, true));
    },
  );
}
