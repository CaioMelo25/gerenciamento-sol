import '../ingestion/categorizador.dart';

/// Cor (ARGB) de cada categoria criada no primeiro uso. Única fonte das cores:
/// o banco é semeado daqui; as telas leem a cor da tabela `categorias`.
const coresPadrao = <String, int>{
  'Perfumes': 0xFFAB47BC,
  'Corpo': 0xFF66BB6A,
  'Sabonetes': 0xFF26C6DA,
  'Cabelos': 0xFF26A69A,
  'Maquiagens': 0xFFF06292,
  'Rosto': 0xFF5C6BC0,
  'Infantil': 0xFFFFB74D,
  'Presentes': 0xFFE57373,
  'Amostras': 0xFFFFCA28,
  'Embalagens': 0xFFA1887F,
  categoriaOutros: 0xFF78909C,
};

/// Categorias na ordem do app, com cor.
final categoriasPadrao = [
  for (final (i, nome) in categorias.indexed)
    (nome: nome, cor: coresPadrao[nome]!, ordem: i),
];
