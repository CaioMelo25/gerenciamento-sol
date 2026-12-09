import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/datas.dart';
import '../../providers.dart';

/// "Dezembro de 2026".
String nomeDoMes(int ano, int mes) => toBeginningOfSentenceCase(
  DateFormat("MMMM 'de' yyyy", 'pt_BR').format(DateTime(ano, mes)),
);

/// "Dezembro".
String soMes(int mes) => toBeginningOfSentenceCase(
  DateFormat('MMMM', 'pt_BR').format(DateTime(2000, mes)),
);

/// "Jan".
String mesCurto(int mes) => toBeginningOfSentenceCase(
  DateFormat('MMM', 'pt_BR').format(DateTime(2000, mes)).replaceAll('.', ''),
);

/// ‹ Dezembro de 2026 › — muda o mês do Início e das compras do mês.
/// Não passa do mês atual.
class SeletorDeMes extends ConsumerWidget {
  const SeletorDeMes({super.key, this.claro = false});

  /// Letras e setas brancas, para usar sobre o cabeçalho verde.
  final bool claro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(mesSelecionadoProvider);
    final atual = mesEmBrasilia();
    final ehAtual = m.ano == atual.ano && m.mes == atual.mes;
    void ir(int delta) {
      final d = DateTime(m.ano, m.mes + delta);
      ref.read(mesSelecionadoProvider.notifier).state = (
        ano: d.year,
        mes: d.month,
      );
    }

    final cor = claro ? Colors.white : null;
    final estiloSeta = IconButton.styleFrom(
      foregroundColor: cor,
      disabledForegroundColor: claro ? Colors.white30 : null,
      side: BorderSide(
        color: claro ? Colors.white54 : Theme.of(context).colorScheme.outline,
      ),
    );
    return Row(
      children: [
        IconButton.outlined(
          tooltip: 'Mês anterior',
          iconSize: 28,
          style: estiloSeta,
          onPressed: () => ir(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            nomeDoMes(m.ano, m.mes),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: cor),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Próximo mês',
          iconSize: 28,
          style: estiloSeta,
          onPressed: ehAtual ? null : () => ir(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
