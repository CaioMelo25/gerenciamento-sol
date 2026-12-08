import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:gerenciamento_sol/data/database.dart';

/// Banco em memória para testes (streams fecham na hora, sem timers pendentes).
AppDatabase bancoDeTeste() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}
