import 'package:material_ui/material_ui.dart';

import '../data/categorias_padrao.dart';

/// Cor de cada categoria nos gráficos e listas (mesma fonte que semeia o banco).
/// Quando as telas lerem do banco (Fase 5), a cor vem da tabela `categorias`.
final Map<String, Color> coresCategorias = {
  for (final MapEntry(:key, :value) in coresPadrao.entries) key: Color(value),
};

Color obterCorCategoria(String? categoria) {
  return coresCategorias[categoria] ?? Colors.blueGrey.shade800;
}
