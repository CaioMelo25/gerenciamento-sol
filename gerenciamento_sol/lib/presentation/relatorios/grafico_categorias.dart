import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/resumo.dart';

/// Pizza do gasto do mês por categoria, com a legenda em reais e porcentagem.
class GraficoCategorias extends StatelessWidget {
  const GraficoCategorias(this.gastos, {super.key});
  final List<GastoCategoria> gastos;

  @override
  Widget build(BuildContext context) {
    final total = gastos.fold<int>(0, (s, g) => s + g.centavos);
    if (total <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Nenhuma compra neste mês.',
          style: TextStyle(fontSize: 18),
        ),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 44,
              sections: [
                for (final g in gastos)
                  if (g.centavos > 0)
                    PieChartSectionData(
                      value: g.centavos.toDouble(),
                      color: Color(g.cor),
                      radius: 46,
                      showTitle: false,
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final g in gastos)
          if (g.centavos > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Color(g.cor),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(g.nome, style: const TextStyle(fontSize: 17)),
                  ),
                  Text(
                    '${(g.centavos * 100 / total).round()}%',
                    style: const TextStyle(fontSize: 15),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 110,
                    child: Text(
                      reais(g.centavos),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
