import 'package:drift/drift.dart';

import 'database.dart';

extension ContasDb on AppDatabase {
  Stream<List<ContaEmail>> watchContas() => (select(
    contasEmail,
  )..orderBy([(t) => OrderingTerm(expression: t.endereco)])).watch();

  Future<List<ContaEmail>> contas() => select(contasEmail).get();

  /// Tira a conta e os e-mails guardados dela. Os pedidos ficam (podem ter vindo
  /// também de outra conta, e são o histórico de compras dela).
  Future<void> removerConta(int contaId) =>
      (delete(contasEmail)..where((t) => t.id.equals(contaId))).go();

  /// Guarda até onde a conta já foi lida. Chamado a cada e-mail, para não perder
  /// o progresso se a internet cair no meio.
  Future<void> marcarProgresso(
    int contaId, {
    required int uidValidity,
    int? ultimoUid,
    DateTime? ultimaSync,
  }) => (update(contasEmail)..where((t) => t.id.equals(contaId))).write(
    ContasEmailCompanion(
      uidValidity: Value(uidValidity),
      ultimoUid: Value(ultimoUid),
      ultimaSync: ultimaSync == null ? const Value.absent() : Value(ultimaSync),
    ),
  );
}
