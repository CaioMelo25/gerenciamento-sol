import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../ingestion/pedido_extraido.dart';
import 'categorias_padrao.dart';
import 'tabelas.dart';

export 'tabelas.dart';

part 'database.g.dart';

/// Banco local (SQLite): a única fonte de verdade do app.
///
/// Consultas e gravações ficam em extensões, por assunto:
/// `compras.dart`, `vendas.dart`, `resumo.dart`.
@DriftDatabase(
  tables: [
    Categorias,
    Produtos,
    ContasEmail,
    PedidosCompra,
    ItensCompra,
    EmailsBrutos,
    Clientes,
    Vendas,
    ItensVenda,
    Pagamentos,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Sem argumento abre o arquivo do app; nos testes, passe `NativeDatabase.memory()`.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'gerenciamento_sol'));

  /// Subir a cada mudança de esquema (ver regras em tabelas.dart).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Versão 1 é a primeira: ainda não há passos de atualização.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await _garantirCategoriasPadrao();
    },
  );

  /// Cria as categorias que faltarem (nunca altera as existentes: cor e nome são dela).
  Future<void> _garantirCategoriasPadrao() => batch((b) {
    b.insertAll(categorias, [
      for (final c in categoriasPadrao)
        CategoriasCompanion.insert(
          nome: c.nome,
          cor: c.cor,
          ordem: Value(c.ordem),
        ),
    ], mode: InsertMode.insertOrIgnore);
  });
}
