import 'package:material_ui/material_ui.dart';

/// Cor de cada categoria nos gráficos e listas.
/// Na Fase 2 a cor passa a ficar na tabela `categorias` do banco.
/// As categorias vêm de `lib/ingestion/categorizador.dart`.
final Map<String, Color> coresCategorias = {
  'Perfumes': Colors.purple.shade400,
  'Corpo': Colors.green.shade400,
  'Sabonetes': Colors.cyan.shade400,
  'Cabelos': Colors.teal.shade400,
  'Maquiagens': Colors.pink.shade300,
  'Rosto': Colors.indigo.shade400,
  'Infantil': Colors.orange.shade300,
  'Presentes': Colors.red.shade300,
  'Amostras': Colors.amber.shade400,
  'Embalagens': Colors.brown.shade300,
  'Outros': Colors.blueGrey.shade400,
};

Color obterCorCategoria(String? categoria) {
  return coresCategorias[categoria] ?? Colors.blueGrey.shade800;
}
