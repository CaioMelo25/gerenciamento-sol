import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../providers.dart';
import '../comum/mes.dart';
import 'grafico_categorias.dart';

/// O que ela comprou da Natura no mês: por categoria e por produto, com o
/// gasto real (frete, descontos e cashback já repartidos entre os produtos).
class ComprasDoMesScreen extends ConsumerWidget {
  const ComprasDoMesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(resumoMesProvider).valueOrNull;
    final gastos = ref.watch(gastosPorCategoriaProvider).valueOrNull;
    final compras = ref.watch(comprasDoMesProvider).valueOrNull;
    final titulo = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Compras do mês')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SeletorDeMes(),
          const SizedBox(height: 16),
          if (resumo != null)
            Text(
              'Gastei ${reais(resumo.gastei)}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          const Text(
            'Já com frete, descontos e cashback repartidos entre os produtos.',
            style: TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 16),
          if (gastos != null) GraficoCategorias(gastos),
          if (compras != null && compras.isNotEmpty) ...[
            const Divider(height: 40),
            Text('Produtos', style: titulo),
            for (final c in compras)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 10,
                  backgroundColor: Color(c.cor),
                ),
                minLeadingWidth: 20,
                title: Text(c.nome, style: const TextStyle(fontSize: 17)),
                subtitle: Text(
                  '${c.quantidade} un · ${c.categoria}',
                  style: const TextStyle(fontSize: 15),
                ),
                trailing: Text(
                  reais(c.centavos),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
