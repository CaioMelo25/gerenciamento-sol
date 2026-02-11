import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';
import '../../core/constants.dart';

final Map<String, Color> coresCategorias = {
  'Perfumes': Colors.purple.shade400,
  'Hidratantes': Colors.blue.shade400,
  'Sabonetes': Colors.cyan.shade400,
  'Maquiagens': Colors.pink.shade300,
  'Infantil': Colors.orange.shade300,
  'Cabelos': Colors.teal.shade400,
  'Corpo': Colors.green.shade400,
  'Presentes': Colors.red.shade300,
  'Rosto': Colors.indigo.shade400,
};

Color obterCorCategoria(String? categoria) {
  return coresCategorias[categoria] ?? Colors.blueGrey.shade800;
}

class ExpenditureRankingScreen extends StatefulWidget {
  final int? year;
  final int? month;

  const ExpenditureRankingScreen({super.key, this.year, this.month});

  @override
  State<ExpenditureRankingScreen> createState() => _ExpenditureRankingScreenState();
}

class _ExpenditureRankingScreenState extends State<ExpenditureRankingScreen> {
  final SupabaseService _service = SupabaseService();
  late Future<List<Map<String, dynamic>>> _rankingFuture;

  @override
  void initState() {
    super.initState();
    _rankingFuture = _service.fetchExpenditureRanking(year: widget.year, month: widget.month);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.month != null 
          ? "Investimento em ${widget.month}/${widget.year}" 
          : "Ranking Geral de Compras"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _rankingFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Erro ao carregar ranking: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Nenhuma compra encontrada para este período."));
          }

          final items = snapshot.data!;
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
                color: corDestaque.withOpacity(0.05),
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
                          color: corDestaque.withOpacity(0.7), 
                          fontSize: 12,
                          letterSpacing: 1.1
                        )
                      ),
                      const SizedBox(height: 4),
                      Text(topProduct['categoria'].toUpperCase(),
                        style: TextStyle(fontWeight: FontWeight.bold, color: corDestaque, letterSpacing: 1.2)),
                      const SizedBox(height: 10),
                      Text(topProduct['nome'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text("R\$ ${topProduct['valor_total'].toStringAsFixed(2)}", 
                        style: TextStyle(fontSize: 26, color: corDestaque, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text("OUTROS PRODUTOS COMPRADOS", 
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Divider(),
              ...items.skip(1).map((item) {
                final corItem = obterCorCategoria(item['categoria']);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: corItem.withOpacity(0.2),
                    child: Text("${items.indexOf(item) + 1}", style: TextStyle(color: corItem, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(item['nome']),
                  trailing: Text("R\$ ${item['valor_total'].toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}