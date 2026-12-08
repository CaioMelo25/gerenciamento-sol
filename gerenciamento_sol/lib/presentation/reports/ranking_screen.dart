import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gerenciamento_sol/providers.dart';
import '../../core/constants.dart';

class ExpenditureRankingScreen extends ConsumerWidget {
  final int? year;
  final int? month;

  const ExpenditureRankingScreen({super.key, this.year, this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rankingAsync = ref.watch(
      expenditureRankingProvider((year: year, month: month)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          month != null
              ? "Investimento em $month/$year"
              : "Ranking Geral de Compras",
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: rankingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text("Erro ao carregar ranking: $error")),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text("Nenhuma compra encontrada para este período."),
            );
          }

          final topProduct = items.first;
          final corDestaque = obterCorCategoria(topProduct['categoria']);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: corDestaque, width: 2),
                ),
                color: corDestaque.withValues(alpha: 0.05),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.stars_rounded, color: corDestaque, size: 28),
                      const SizedBox(height: 8),
                      Text(
                        "MAIOR INVESTIMENTO NO MÊS",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: corDestaque.withValues(alpha: 0.7),
                          fontSize: 12,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        topProduct['categoria'].toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: corDestaque,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        topProduct['nome'],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "R\$ ${topProduct['valor_total'].toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 26,
                          color: corDestaque,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "OUTROS PRODUTOS COMPRADOS",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Divider(),
              ...items.skip(1).map((item) {
                final corItem = obterCorCategoria(item['categoria']);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: corItem.withValues(alpha: 0.2),
                    child: Text(
                      "${items.indexOf(item) + 1}",
                      style: TextStyle(
                        color: corItem,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(item['nome']),
                  trailing: Text(
                    "R\$ ${item['valor_total'].toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
