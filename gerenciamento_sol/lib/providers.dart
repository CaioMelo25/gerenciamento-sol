import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gerenciamento_sol/services/supabase_service.dart';
import 'package:gerenciamento_sol/models/opportunity_model.dart';

final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

final selectedYearProvider = StateProvider<int>((ref) => DateTime.now().year);
final selectedMonthProvider = StateProvider<int>((ref) => DateTime.now().month);

final opportunityProvider = FutureProvider<List<OpportunityModel>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  return service.fetchOpportunities();
});

final categoryMixProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  final year = ref.watch(selectedYearProvider);
  final month = ref.watch(selectedMonthProvider);
  
  return service.fetchCategoryMix(year, month);
});

final dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final service = ref.watch(supabaseServiceProvider);
  final year = ref.watch(selectedYearProvider);
  final month = ref.watch(selectedMonthProvider);
  
  return service.fetchDashboardData(year, month);
});
