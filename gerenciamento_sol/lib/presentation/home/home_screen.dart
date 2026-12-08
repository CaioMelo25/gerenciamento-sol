import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gerenciamento_sol/presentation/history/history_screen.dart';
import 'package:gerenciamento_sol/presentation/reports/reports_screen.dart';
import 'package:gerenciamento_sol/presentation/transactions/add_transaction_screen.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../contas/contas_screen.dart';
import '../reports/ranking_screen.dart';
import 'faixa_de_avisos.dart';
import '../../core/constants.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedYear = ref.watch(selectedYearProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final dashboardAsync = ref.watch(dashboardProvider);

    final formatadorMoeda = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Controle Financeiro',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ContasScreen())),
            tooltip: 'Contas de e-mail',
          ),
          IconButton(
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ReportsScreen())),
            tooltip: 'Relatórios',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
            tooltip: 'Histórico',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const FaixaDeAvisos(),
          Expanded(
            child: dashboardAsync.when(
              data: (data) => ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  Text(
                    'Acompanhando as vendas de $selectedMonth/$selectedYear',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _FilterCard(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _DashboardCard(
                          title: 'Entradas',
                          value: formatadorMoeda.format(
                            data['totalVendas'] ?? 0,
                          ),
                          icon: Icons.trending_up,
                          iconColor: const Color(0xFF16A34A),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ExpenditureRankingScreen(
                                  year: selectedYear,
                                  month: selectedMonth,
                                ),
                              ),
                            );
                          },
                          child: _DashboardCard(
                            title: 'Gastos',
                            value: formatadorMoeda.format(
                              data['totalCompras'] ?? 0,
                            ),
                            icon: Icons.trending_down,
                            iconColor: const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _DashboardCard(
                    title: 'Saldo do Mês',
                    value: formatadorMoeda.format(
                      (data['totalVendas'] ?? 0) - (data['totalCompras'] ?? 0),
                    ),
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: Theme.of(context).colorScheme.secondary,
                    isTotal: true,
                  ),
                  const SizedBox(height: 24),
                  const _GastosPieChartCard(),
                  const SizedBox(height: 16),
                  const _VendasPieChartCard(),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Erro ao carregar dashboard: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterCard extends ConsumerWidget {
  const _FilterCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedYear = ref.watch(selectedYearProvider);
    final selectedMonth = ref.watch(selectedMonthProvider);
    final meses = {
      1: 'Janeiro',
      2: 'Fevereiro',
      3: 'Março',
      4: 'Abril',
      5: 'Maio',
      6: 'Junho',
      7: 'Julho',
      8: 'Agosto',
      9: 'Setembro',
      10: 'Outubro',
      11: 'Novembro',
      12: 'Dezembro',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            DropdownButton<int>(
              value: selectedYear,
              underline: const SizedBox(),
              items: [2024, 2025, 2026]
                  .map(
                    (ano) => DropdownMenuItem(
                      value: ano,
                      child: Text(ano.toString()),
                    ),
                  )
                  .toList(),
              onChanged: (val) =>
                  ref.read(selectedYearProvider.notifier).state = val!,
            ),
            DropdownButton<int>(
              value: selectedMonth,
              underline: const SizedBox(),
              items: meses.entries
                  .map(
                    (mes) => DropdownMenuItem(
                      value: mes.key,
                      child: Text(mes.value),
                    ),
                  )
                  .toList(),
              onChanged: (val) =>
                  ref.read(selectedMonthProvider.notifier).state = val!,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final bool isTotal;

  const _DashboardCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Icon(icon, color: iconColor, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: isTotal ? 24 : 18,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GastosPieChartCard extends ConsumerWidget {
  const _GastosPieChartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gastosAsync = ref.watch(categoryMixProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Gastos por Categoria",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            gastosAsync.when(
              data: (data) => Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: data
                            .map(
                              (e) => PieChartSectionData(
                                value: (e['qtd_comprada'] as num).toDouble(),
                                title: '',
                                color: obterCorCategoria(e['categoria']),
                                radius: 50,
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: data
                        .map(
                          (e) => _ItemLegenda(
                            label: e['categoria'],
                            cor: obterCorCategoria(e['categoria']),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => const Text("Erro ao carregar gráfico"),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemLegenda extends StatelessWidget {
  final String label;
  final Color cor;
  const _ItemLegenda({required this.label, required this.cor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _VendasPieChartCard extends ConsumerWidget {
  const _VendasPieChartCard();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const SizedBox.shrink();
  }
}
