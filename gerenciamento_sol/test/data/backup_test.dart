import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/backup.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';
import 'package:sqlite3/sqlite3.dart';

import 'banco_de_teste.dart';

void main() {
  late Directory pasta;
  late Directory temporaria;
  late CopiaDeSeguranca copias;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    pasta = await Directory.systemTemp.createTemp('app');
    temporaria = await Directory.systemTemp.createTemp('tmp');
    copias = CopiaDeSeguranca(
      pastaDoApp: () async => pasta,
      pastaTemporaria: () async => temporaria,
    );
  });
  tearDown(() async {
    await pasta.delete(recursive: true);
    await temporaria.delete(recursive: true);
  });

  Future<AppDatabase> abrir() async =>
      AppDatabase(NativeDatabase(File(await copias.caminhoDoBanco())));

  final dez = DateTime.utc(2026, 12, 5, 15);

  test('gera a cópia, confere o que tem e restaura por cima', () async {
    var db = await abrir();
    final ana = await db.adicionarCliente('Ana');
    await db.registrarVenda(clienteId: ana, data: dez, total: 5000);
    await db.gravarPedido(pedidoDeTeste(dez, [('Kaiak Masculino', 9000)]));

    final copia = await copias.gerar(db, agora: dez);
    expect(p(copia), 'gerenciamento-sol-copia-2026-12-05.sqlite');
    final resumo = CopiaDeSeguranca.conferir(
      copia,
      versaoDoApp: db.schemaVersion,
    );
    expect(
      (resumo.versao, resumo.pedidos, resumo.vendas, resumo.clientes),
      (db.schemaVersion, 1, 1, 1),
    );
    expect(resumo.ultimaVenda, dez);

    // depois da cópia ela lança outra venda… e depois restaura a cópia
    await db.registrarVenda(data: dez, total: 1000, pagoAgora: 1000);
    await db.close();
    await copias.restaurar(copia);

    db = await abrir();
    expect(await db.select(db.vendas).get(), hasLength(1));
    expect((await db.watchSaldosClientes().first).single.deve, 5000);
    expect(await db.select(db.categorias).get(), hasLength(11));
    await db.close();
  });

  test('arquivo que não é cópia do app é recusado com motivo', () async {
    final texto = File('${temporaria.path}/foto.jpg')
      ..writeAsStringSync('isso não é um banco');
    expect(
      () => CopiaDeSeguranca.conferir(texto, versaoDoApp: 1),
      throwsA(
        isA<CopiaInvalida>().having(
          (e) => e.motivo,
          'motivo',
          contains('não é uma cópia'),
        ),
      ),
    );

    final outroBanco = '${temporaria.path}/outro.sqlite';
    sqlite3.open(outroBanco)
      ..execute('CREATE TABLE notas (texto TEXT)')
      ..close();
    expect(
      () => CopiaDeSeguranca.conferir(File(outroBanco), versaoDoApp: 1),
      throwsA(isA<CopiaInvalida>()),
    );
  });

  test('cópia de uma versão mais nova do app pede para atualizar', () async {
    final db = await abrir();
    final copia = await copias.gerar(db);
    await db.close();
    sqlite3.open(copia.path)
      ..execute('PRAGMA user_version = 99')
      ..close();
    expect(
      () => CopiaDeSeguranca.conferir(copia, versaoDoApp: 1),
      throwsA(
        isA<CopiaInvalida>().having(
          (e) => e.motivo,
          'motivo',
          contains('Atualize'),
        ),
      ),
    );
  });

  test('lembra a data da última cópia', () async {
    expect(await copias.ultima(), isNull);
    await copias.marcarFeita(dez);
    expect(await copias.ultima(), dez);
  });

  test('lembrete: só com vendas e cópia com mais de 30 dias', () {
    final agora = DateTime.utc(2026, 12, 31);
    bool lembrar(DateTime? ultima, {bool temVendas = true}) =>
        precisaLembrarCopia(ultima: ultima, temVendas: temVendas, agora: agora);
    expect(lembrar(null), isTrue);
    expect(lembrar(null, temVendas: false), isFalse);
    expect(lembrar(DateTime.utc(2026, 12, 20)), isFalse);
    expect(lembrar(DateTime.utc(2026, 11, 20)), isTrue);
  });

  test(
    'fechar o banco duas vezes não dá erro (restaurar fecha antes)',
    () async {
      final db = bancoDeTeste();
      await db.close();
      await db.close();
    },
  );
}

String p(File f) => f.uri.pathSegments.last;
