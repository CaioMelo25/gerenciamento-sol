import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryMixAsync = ref.watch(categoryMixProvider);
    final selectedYear = ref.watch(selectedYearProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final dateToFormat = DateTime(selectedYear, selectedMonth);
    final formatadorDeMes = DateFormat('MMMM de yyyy', 'pt_BR');
    final mesFormatado = formatadorDeMes.format(dateToFormat);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights de Investimento'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildDateNavigator(
            context,
            ref,
            selectedYear,
            selectedMonth,
            mesFormatado,
          ),

          const Divider(),

          categoryMixAsync.when(
            data: (data) => data.isEmpty
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: SizedBox(
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                          sections: data.map((item) {
                            return PieChartSectionData(
                              color: obterCorCategoria(item['categoria']),
                              value: (item['qtd_comprada'] as num).toDouble(),
                              title: '${item['qtd_comprada']}',
                              radius: 50,
                              titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
            loading: () => const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (err, _) => const SizedBox(
              height: 200,
              child: Center(child: Text('Erro no gráfico')),
            ),
          ),

          if (categoryMixAsync.valueOrNull?.isEmpty ?? false)
            const Expanded(
              child: Center(
                child: Text('Nenhuma compra registrada neste mês.'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDateNavigator(
    BuildContext context,
    WidgetRef ref,
    int year,
    int month,
    String mesStr,
  ) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              var newDate = DateTime(year, month - 1);
              ref.read(selectedYearProvider.notifier).state = newDate.year;
              ref.read(selectedMonthProvider.notifier).state = newDate.month;
            },
          ),
          Text(
            '${mesStr[0].toUpperCase()}${mesStr.substring(1)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              var newDate = DateTime(year, month + 1);
              ref.read(selectedYearProvider.notifier).state = newDate.year;
              ref.read(selectedMonthProvider.notifier).state = newDate.month;
            },
          ),
        ],
      ),
    );
  }
}
