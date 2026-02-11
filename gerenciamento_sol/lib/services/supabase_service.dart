import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/opportunity_model.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<List<OpportunityModel>> fetchOpportunities() async {
    try {
      final response = await supabase
          .from('view_matriz_oportunidade')
          .select();

      final List data = response as List;
      return data.map((json) => OpportunityModel.fromJson(json)).toList();
    } catch (e) {
      print('Erro ao buscar oportunidades: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchCategoryMix(int year, int month) async {
    try {
      final monthStr = month.toString().padLeft(2, '0');
      final response = await supabase
          .from('view_tendencia_categorias')
          .select('categoria, qtd_comprada')
          .eq('mes', '$year-$monthStr');
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Erro no Mix de Categorias: $e');
      return [];
    }
  }

Future<Map<String, dynamic>> fetchDashboardData(int year, int month) async {
    try {
      final startOfMonth = DateTime(year, month, 1).toIso8601String();
      final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59).toIso8601String();

      final response = await supabase
          .from('pedidos')
          .select('valor_consultoria, valor_total')
          .gte('data_pedido', startOfMonth)
          .lte('data_pedido', endOfMonth);

      final List data = response as List;
      
      double totalEntradas = 0.0;
      double totalGastos = 0.0;

      for (var row in data) {
        totalEntradas += (row['valor_consultoria'] as num).toDouble();
        totalGastos += (row['valor_total'] as num).toDouble();
      }

      return {
        'totalVendas': totalEntradas,
        'totalCompras': totalGastos,
      };
    } catch (e) {
      print('Erro no Dashboard: $e');
      return {'totalVendas': 0.0, 'totalCompras': 0.0};
    }
  }

  Future<List<Map<String, dynamic>>> fetchCategoryTrends(int year, [int? month]) async {
    try {
      var query = supabase.from('view_tendencia_categorias').select();

      if (month != null) {
        final monthStr = month.toString().padLeft(2, '0');
        query = query.eq('mes', '$year-$monthStr');
      } else {
        query = query.like('mes', '$year-%');
      }

      final response = await query.order('mes', ascending: true);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Erro ao buscar tendências: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchExpenditureRanking({int? year, int? month}) async {
  try {
    if (year == null || month == null) {
      final response = await supabase
          .from('view_ranking_produtos')
          .select('nome_natura, categoria, total_unidades_compradas, custo_medio_unitario')
          .order('total_unidades_compradas', ascending: false);
      
      return List<Map<String, dynamic>>.from(response).map((item) => {
        'nome': item['nome_natura'] ?? 'Produto sem nome',
        'categoria': item['categoria'] ?? 'Outros',
        'quantidade': item['total_unidades_compradas'] ?? 0,
        'valor_total': ((item['total_unidades_compradas'] ?? 0) as num) * ((item['custo_medio_unitario'] ?? 0) as num),
      }).toList();
    } else {
        final firstDay = DateTime(year, month, 1).toIso8601String().split('T')[0];
        final lastDay = DateTime(year, month + 1, 0).toIso8601String().split('T')[0];

        final response = await supabase
            .from('itens_pedido')
            .select('''
              quantidade, 
              valor_unitario_pago, 
              produtos_catalogo (
                nome_natura, 
                categorias (nome) 
              ),
              pedidos!inner (data_pedido)
            ''')
            .gte('pedidos.data_pedido', firstDay)
            .lte('pedidos.data_pedido', lastDay);

        final List data = response as List;
        if (data.isEmpty) return [];

        Map<String, Map<String, dynamic>> grouped = {};
        
        for (var row in data) {
          final produto = row['produtos_catalogo'];
          if (produto == null) continue;

          String nome = produto['nome_natura'] ?? 'Desconhecido';
          
          String categoria = 'Outros';
          if (produto['categorias'] != null) {
            categoria = produto['categorias']['nome'] ?? 'Outros';
          }

          double totalItem = ((row['quantidade'] as num) * (row['valor_unitario_pago'] as num)).toDouble();
          
          if (grouped.containsKey(nome)) {
            grouped[nome]!['quantidade'] += row['quantidade'];
            grouped[nome]!['valor_total'] += totalItem;
          } else {
            grouped[nome] = {
              'nome': nome,
              'categoria': categoria,
              'quantidade': row['quantidade'],
              'valor_total': totalItem,
            };
          }
        }
      
      var result = grouped.values.toList();
      result.sort((a, b) => b['valor_total'].compareTo(a['valor_total']));
      return result;
    }
  } catch (e) {
    print('Erro detalhado no Ranking: $e');
    return [];
  }
}

}