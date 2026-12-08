import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';

/// Banco local, aberto uma vez e fechado junto com o app.
final bancoProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// Os providers abaixo ainda devolvem dados vazios: as telas passam a ler do banco
// (resumo.dart, vendas.dart) na Fase 5.

final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);
final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);

/// Linhas `{categoria, qtd_comprada}` do mês selecionado.
final categoryMixProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  ref.watch(selectedYearProvider);
  ref.watch(selectedMonthProvider);
  return const [];
});

/// Totais do mês selecionado: `totalVendas` e `totalCompras`.
final dashboardProvider = FutureProvider<Map<String, double>>((ref) async {
  ref.watch(selectedYearProvider);
  ref.watch(selectedMonthProvider);
  return const {'totalVendas': 0.0, 'totalCompras': 0.0};
});

/// Ranking de compras `{nome, categoria, quantidade, valor_total}`.
final expenditureRankingProvider =
    FutureProvider.family<
      List<Map<String, dynamic>>,
      ({int? year, int? month})
    >((ref, periodo) async {
      return const [];
    });
