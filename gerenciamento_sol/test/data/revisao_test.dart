import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/datas.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/data/revisao.dart';
import 'package:gerenciamento_sol/ingestion/importador.dart';

import '../ingestion/falsos.dart';
import 'banco_de_teste.dart';

void main() {
  final emls = fixturesEml();
  late AppDatabase db;
  late int conta;

  setUp(() async {
    db = bancoDeTeste();
    conta = await db.adicionarContaEmail('conta1@example.com');
  });
  tearDown(() => db.close());

  Future<void> importarTodos(Importador imp) async {
    for (final e in emls) {
      await imp.importar(contaId: conta, bruto: e);
    }
  }

  test(
    'lista os pedidos a revisar, mais recente primeiro, com itens e e-mail',
    () async {
      await importarTodos(Importador(db));
      final lista = await db.watchPedidosParaRevisar().first;
      expect(lista, hasLength(4));
      expect(lista.first.data.isAfter(lista.last.data), isTrue);

      final detalhe = await db.pedidoParaRevisar(lista.first.id);
      expect(detalhe.itens, isNotEmpty);
      expect(detalhe.nomesDosItens, hasLength(detalhe.itens.length));
      expect(await db.emailDoPedido(lista.first.id), isNotNull);
    },
  );

  test(
    'conferir com o cashback do app: sai da revisão e o gasto desconta',
    () async {
      await importarTodos(Importador(db));
      final p = (await db.watchPedidosParaRevisar().first).firstWhere(
        (p) => p.avisos.contains('cashback'),
      );
      final dia = diaEmBrasilia(p.data);
      final (ano, mes) = (
        int.parse(dia.substring(0, 4)),
        int.parse(dia.substring(5, 7)),
      );
      final antes = await db.watchResumoMes(ano, mes).first;

      await db.conferirPedido(p.id, cashback: 1500);

      final depois = await db.watchResumoMes(ano, mes).first;
      expect(antes.gastei - depois.gastei, 1500);
      expect(depois.pedidosParaRevisar, antes.pedidosParaRevisar - 1);
      expect(() => db.conferirPedido(p.id, cashback: -1), throwsArgumentError);
    },
  );

  group('reprocessar com parser novo', () {
    test('refaz os pedidos sem duplicar e sobe a versão dos e-mails', () async {
      await importarTodos(Importador(db, versao: 0));
      final antes = await db.select(db.pedidosCompra).get();

      final relidos = await Importador(db, versao: 1).reprocessarAntigos();

      expect(relidos, emls.length);
      final depois = await db.select(db.pedidosCompra).get();
      expect(
        depois.map((p) => p.impressaoDigital).toSet(),
        antes.map((p) => p.impressaoDigital).toSet(),
      );
      final emails = await db.select(db.emailsBrutos).get();
      expect(
        emails.every((e) => e.versaoParser == 1 && e.pedidoId != null),
        isTrue,
      );
      expect(await Importador(db, versao: 1).reprocessarAntigos(), 0);
    });

    test('o que ela conferiu ou cancelou não é desfeito', () async {
      await importarTodos(Importador(db, versao: 0));
      final revisar = await db.watchPedidosParaRevisar().first;
      await db.conferirPedido(revisar[0].id, cashback: 999);
      final ok = (await db.select(db.pedidosCompra).get()).firstWhere(
        (p) => p.status == StatusCompra.ok,
      );
      await db.marcarPedidoCancelado(ok.id);

      await Importador(db, versao: 1).reprocessarAntigos();

      final conferido = await (db.select(
        db.pedidosCompra,
      )..where((t) => t.id.equals(revisar[0].id))).getSingle();
      expect(
        (conferido.status, conferido.cashback),
        (StatusCompra.conferido, 999),
      );
      final cancelado = await (db.select(
        db.pedidosCompra,
      )..where((t) => t.id.equals(ok.id))).getSingle();
      expect(cancelado.status, StatusCompra.cancelado);
      expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
    });
  });
}
