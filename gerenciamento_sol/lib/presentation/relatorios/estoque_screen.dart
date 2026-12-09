import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../providers.dart';

/// O que, pelas contas, ainda está com ela: comprado − vendido.
class EstoqueScreen extends ConsumerWidget {
  const EstoqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estoque = ref.watch(estoqueProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Estoque estimado')),
      body: estoque.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (itens) {
          final valor = itens.fold<int>(
            0,
            (s, e) => s + (e.comprou - e.vendeu) * e.custoUnitario,
          );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mercadoria com você (pelo que pagou)',
                        style: TextStyle(fontSize: 18),
                      ),
                      Text(
                        reais(valor),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'É uma estimativa: tudo o que você comprou menos o que vendeu. '
                  'Só descontam as vendas em que você escolheu os produtos; '
                  'presentes e uso próprio continuam contando.',
                  style: TextStyle(fontSize: 16),
                ),
              ),
              if (itens.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Nenhum produto sobrando.',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              for (final e in itens)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(e.nome, style: const TextStyle(fontSize: 17)),
                  subtitle: Text(
                    'Comprou ${e.comprou} · vendeu ${e.vendeu} · '
                    'sobram ${e.comprou - e.vendeu}',
                    style: const TextStyle(fontSize: 15),
                  ),
                  trailing: Text(
                    reais((e.comprou - e.vendeu) * e.custoUnitario),
                    style: const TextStyle(fontSize: 17),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
