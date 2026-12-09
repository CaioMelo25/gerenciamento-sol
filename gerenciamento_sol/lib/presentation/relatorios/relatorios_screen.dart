import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datas.dart';
import '../../core/formatos.dart';
import '../../core/tema.dart';
import '../../data/relatorios.dart';
import '../../providers.dart';
import '../comum/mes.dart';
import 'estoque_screen.dart';

const _entrou = CoresSol.entrou;
const _saiu = CoresSol.saiu;

int _recebi(MesDoAno m) => m.recebiDeClientes + m.comissoes;

/// O ano mês a mês: quanto entrou, quanto saiu e quanto sobrou.
class RelatoriosScreen extends ConsumerStatefulWidget {
  const RelatoriosScreen({super.key});

  @override
  ConsumerState<RelatoriosScreen> createState() => _RelatoriosScreenState();
}

class _RelatoriosScreenState extends ConsumerState<RelatoriosScreen> {
  late int _ano = ref.read(mesSelecionadoProvider).ano;

  @override
  Widget build(BuildContext context) {
    final meses = ref.watch(anoProvider(_ano)).valueOrNull;
    final anoAtual = mesEmBrasilia().ano;
    final atual = mesEmBrasilia();
    // meses que já começaram (no ano atual, os futuros ficam de fora)
    final passados = meses
        ?.where((m) => _ano < atual.ano || m.mes <= atual.mes)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Relatórios')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              IconButton.outlined(
                tooltip: 'Ano anterior',
                iconSize: 28,
                onPressed: () => setState(() => _ano--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '$_ano',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton.outlined(
                tooltip: 'Próximo ano',
                iconSize: 28,
                onPressed: _ano >= anoAtual
                    ? null
                    : () => setState(() => _ano++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (passados == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _TotaisDoAno(passados),
            const SizedBox(height: 16),
            _GraficoDoAno(passados),
            const SizedBox(height: 8),
            for (final m in passados.reversed)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  title: Text(
                    soMes(m.mes),
                    style: const TextStyle(fontSize: 18),
                  ),
                  subtitle: Text(
                    'Entrou ${reais(_recebi(m))}\n'
                    'Saiu ${reais(m.gastei)}\n'
                    'Vendeu ${reais(m.vendi)}',
                    style: const TextStyle(fontSize: 15),
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    reais(_recebi(m) - m.gastei),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: _recebi(m) >= m.gastei ? _entrou : _saiu,
                    ),
                  ),
                  // abre o Início naquele mês
                  onTap: () {
                    ref.read(mesSelecionadoProvider.notifier).state = (
                      ano: _ano,
                      mes: m.mes,
                    );
                    Navigator.of(context).pop();
                  },
                ),
              ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: const TextStyle(fontSize: 18),
            ),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const EstoqueScreen())),
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Estoque estimado'),
          ),
        ],
      ),
    );
  }
}

class _TotaisDoAno extends StatelessWidget {
  const _TotaisDoAno(this.meses);
  final List<MesDoAno> meses;

  @override
  Widget build(BuildContext context) {
    int soma(int Function(MesDoAno) f) => meses.fold(0, (s, m) => s + f(m));
    final entrou = soma(_recebi);
    final saiu = soma((m) => m.gastei);
    const texto = TextStyle(fontSize: 17);
    Widget linha(String rotulo, int valor, {Color? cor, bool forte = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Expanded(child: Text(rotulo, style: texto)),
              Text(
                reais(valor),
                style: texto.copyWith(
                  color: cor,
                  fontWeight: forte ? FontWeight.bold : null,
                ),
              ),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            linha('Entrou (clientes + comissão)', entrou, cor: _entrou),
            linha('Saiu (compras na Natura)', saiu, cor: _saiu),
            const Divider(),
            linha(
              entrou >= saiu ? 'Sobrou no ano' : 'Faltou no ano',
              (entrou - saiu).abs(),
              forte: true,
            ),
            linha('Vendeu no ano', soma((m) => m.vendi)),
            linha('Comissão Natura no ano', soma((m) => m.comissoes)),
          ],
        ),
      ),
    );
  }
}

/// Barras por mês: verde = entrou, vermelho = saiu.
class _GraficoDoAno extends StatelessWidget {
  const _GraficoDoAno(this.meses);
  final List<MesDoAno> meses;

  @override
  Widget build(BuildContext context) {
    final maior = meses.fold<int>(
      0,
      (s, m) => [s, _recebi(m), m.gastei].reduce((a, b) => a > b ? a : b),
    );
    if (maior == 0) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  maxY: maior / 100 * 1.1,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: const AxisTitles(),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (x, _) => Text(
                          mesCurto(x.toInt()),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  barGroups: [
                    for (final m in meses)
                      BarChartGroupData(
                        x: m.mes,
                        barsSpace: 2,
                        barRods: [
                          BarChartRodData(
                            toY: _recebi(m) / 100,
                            color: _entrou,
                            width: 7,
                          ),
                          BarChartRodData(
                            toY: m.gastei / 100,
                            color: _saiu,
                            width: 7,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.square, color: _entrou, size: 16),
                Text(' Entrou   ', style: TextStyle(fontSize: 15)),
                Icon(Icons.square, color: _saiu, size: 16),
                Text(' Saiu', style: TextStyle(fontSize: 15)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
