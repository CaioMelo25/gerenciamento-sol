import 'package:material_ui/material_ui.dart';

/// Cor de cada categoria nos gráficos e listas.
/// Na Fase 2 a cor passa a ficar na tabela `categorias` do banco.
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
