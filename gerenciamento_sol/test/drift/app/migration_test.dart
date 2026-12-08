import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';

import 'generated/schema.dart';

/// Os dados da mãe precisam sobreviver a cada atualização do app.
///
/// Ao mudar o esquema: subir `schemaVersion`, rodar
/// `dart run drift_dev make-migrations` (gera o esquema novo em drift_schemas/ e o
/// teste de cada passo vN → vN+1 nesta pasta) e preencher os dados de antes/depois.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verificador;

  setUpAll(() => verificador = SchemaVerifier(GeneratedHelper()));

  test(
    'o esquema do código é o mesmo salvo em drift_schemas/ para a versão atual',
    () async {
      // Falha se alguém mudou uma tabela sem subir a versão e gerar o esquema novo:
      // abre o banco salvo da versão atual e compara com o que o código criaria do zero.
      final versao = AppDatabase(NativeDatabase.memory()).schemaVersion;
      final esquema = await verificador.schemaAt(versao);
      final db = AppDatabase(esquema.newConnection());
      await db.validateDatabaseSchema();
      await db.close();
    },
  );

  test(
    'fechar e abrir de novo mantém os dados e não duplica categorias',
    () async {
      final pasta = await Directory.systemTemp.createTemp('banco_sol');
      final arquivo = File('${pasta.path}/teste.sqlite');
      try {
        var db = AppDatabase(NativeDatabase(arquivo));
        await db.adicionarContaEmail('conta@example.com');
        final nCategorias = (await db.select(db.categorias).get()).length;
        await db.close();

        db = AppDatabase(NativeDatabase(arquivo));
        expect(await db.select(db.contasEmail).get(), hasLength(1));
        expect(await db.select(db.categorias).get(), hasLength(nCategorias));
        await db.close();
      } finally {
        await pasta.delete(recursive: true);
      }
    },
  );
}
