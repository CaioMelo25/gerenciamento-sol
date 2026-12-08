import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/contas.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/ingestion/caixa_de_email.dart';
import 'package:gerenciamento_sol/ingestion/sincronizador.dart';

import '../data/banco_de_teste.dart';
import 'falsos.dart';

void main() {
  final emls = fixturesEml();
  const conta1 = 'conta1@example.com';
  const conta2 = 'conta2@example.com';

  late AppDatabase db;
  late ServidorFalso servidor;
  late CofreEmMemoria cofre;
  late Sincronizador sync;

  setUp(() {
    db = bancoDeTeste();
    servidor = ServidorFalso()
      ..senhas[conta1] = 'abcdefghijklmnop'
      ..senhas[conta2] = 'ponmlkjihgfedcba'
      // UIDs com buracos, como no Gmail (os outros e-mails da caixa não vêm na busca).
      ..emails[conta1] = {
        for (var i = 0; i < emls.length; i++) 100 + 3 * i: emls[i],
      };
    cofre = CofreEmMemoria();
    sync = Sincronizador(db: db, cofre: cofre, novaCaixa: servidor.novaCaixa);
  });
  tearDown(() => db.close());

  Future<ContaEmail> conta(String endereco) async =>
      (await db.contas()).singleWhere((c) => c.endereco == endereco);

  test(
    'cadastrar conta testa a senha e guarda no cofre (sem espaços)',
    () async {
      await sync.adicionarConta(' Conta1@Example.com ', 'abcd efgh ijkl mnop');
      expect(cofre.senhas, {conta1: 'abcdefghijklmnop'});
      expect((await db.contas()).single.endereco, conta1);
      expect(servidor.fechadas, servidor.abertas);
    },
  );

  test('senha errada: não cadastra nada', () async {
    await expectLater(
      sync.adicionarConta(conta1, 'errada'),
      throwsA(isA<FalhaDeLogin>()),
    );
    expect(await db.contas(), isEmpty);
    expect(cofre.senhas, isEmpty);
  });

  test(
    'primeira busca importa tudo; a segunda só pergunta pelo que é novo',
    () async {
      await sync.adicionarConta(conta1, 'abcdefghijklmnop');
      final r1 = await sync.buscarConta(await conta(conta1));
      expect((r1.ok, r1.novos, r1.repetidos), (true, emls.length, 0));
      final ultimoUid = 100 + 3 * (emls.length - 1);
      final c = await conta(conta1);
      expect((c.uidValidity, c.ultimoUid), (7, ultimoUid));
      expect(c.ultimaSync, isNotNull);

      final r2 = await sync.buscarConta(c);
      expect((r2.novos, r2.repetidos), (0, 0));
      expect(servidor.buscas, [null, ultimoUid]);
      expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
    },
  );

  test(
    'internet cai no meio: guarda o progresso e continua de onde parou',
    () async {
      await sync.adicionarConta(conta1, 'abcdefghijklmnop');
      servidor.cairAoBaixar = 100 + 3 * 5;
      final r1 = await sync.buscarConta(await conta(conta1));
      expect((r1.ok, r1.novos), (false, 5));
      final parcial = await conta(conta1);
      expect((parcial.ultimoUid, parcial.ultimaSync), (100 + 3 * 4, null));

      servidor.cairAoBaixar = null;
      final r2 = await sync.buscarConta(parcial);
      expect((r2.ok, r2.novos), (true, emls.length - 5));
      expect(servidor.fechadas, servidor.abertas);
    },
  );

  test('UIDVALIDITY mudou: relê tudo sem duplicar', () async {
    await sync.adicionarConta(conta1, 'abcdefghijklmnop');
    await sync.buscarConta(await conta(conta1));
    servidor.uidValidity = 8;
    final r = await sync.buscarConta(await conta(conta1));
    expect((r.novos, r.repetidos), (0, emls.length));
    expect(servidor.buscas.last, isNull);
    expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
  });

  test('o mesmo pedido em duas contas entra uma vez só', () async {
    servidor.emails[conta2] = {
      for (var i = 0; i < emls.length; i++) 5000 + i: emls[i],
    };
    await sync.adicionarConta(conta1, 'abcdefghijklmnop');
    await sync.adicionarConta(conta2, 'ponmlkjihgfedcba');
    final rs = await sync.buscarTodas();
    expect(
      [for (final r in rs) (r.novos, r.repetidos)],
      [(emls.length, 0), (0, emls.length)],
    );
    expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
  });

  test(
    'senha trocada no Google ou faltando no cofre: mensagem clara, sem travar',
    () async {
      await sync.adicionarConta(conta1, 'abcdefghijklmnop');
      servidor.senhas[conta1] = 'nova';
      final r = await sync.buscarConta(await conta(conta1));
      expect(r.falha, contains('senha de app'));

      cofre.senhas.clear();
      final r2 = await sync.buscarConta(await conta(conta1));
      expect(r2.falha, 'Falta a senha de app desta conta.');
    },
  );

  test(
    'precisa buscar: conta nova ou última busca há mais de 6 horas',
    () async {
      expect(await sync.precisaBuscar(), isFalse); // sem contas
      await sync.adicionarConta(conta1, 'abcdefghijklmnop');
      expect(await sync.precisaBuscar(), isTrue);
      await sync.buscarConta(await conta(conta1));
      expect(await sync.precisaBuscar(), isFalse);
      expect(
        await sync.precisaBuscar(
          agora: DateTime.now().add(const Duration(hours: 7)),
        ),
        isTrue,
      );
    },
  );

  test(
    'remover conta apaga a senha e os e-mails dela, mas mantém os pedidos',
    () async {
      await sync.adicionarConta(conta1, 'abcdefghijklmnop');
      await sync.buscarConta(await conta(conta1));
      await sync.removerConta(await conta(conta1));
      expect(cofre.senhas, isEmpty);
      expect(await db.select(db.emailsBrutos).get(), isEmpty);
      expect(await db.select(db.pedidosCompra).get(), hasLength(emls.length));
    },
  );
}
