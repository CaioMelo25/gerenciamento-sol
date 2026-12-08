/// Categoria automática de um produto pelo nome (a mãe pode corrigir no app; a escolha dela vence).
///
/// As regras são testadas EM ORDEM e casam só palavras inteiras, sem acento e sem diferenciar
/// maiúsculas ("una" não casa com "fortuna"; "base" não casa com "à base de" porque nem é regra).
/// Ajustadas com os 265 produtos dos pedidos reais (2024–2026).
library;

const categoriaOutros = 'Outros';

/// Categorias na ordem em que aparecem no app.
const categorias = [
  'Perfumes',
  'Corpo',
  'Sabonetes',
  'Cabelos',
  'Maquiagens',
  'Rosto',
  'Infantil',
  'Presentes',
  'Amostras',
  'Embalagens',
  categoriaOutros,
];

/// (categoria, palavras-chave). A primeira regra que casar decide.
const _regras = <(String, List<String>)>[
  // Amostras primeiro: "Amostra Kaiak" é amostra, não perfume. AMO/AMS = abreviações do sistema.
  ('Amostras', ['amostra', 'amo', 'ams']),
  ('Embalagens', ['sacola', 'caixa de presente', 'saboneteira vazia']),
  (
    'Infantil',
    [
      'mamae e bebe',
      'mamae bebe',
      'papai e bebe',
      'bebe',
      'nature',
      'natures',
      'infantil',
      'crianca',
    ],
  ),
  ('Presentes', ['presente', 'kit', 'conjunto', 'necessaire', 'dia das maes']),
  (
    'Rosto',
    [
      'chronos',
      'antissinais',
      'facial',
      'rosto',
      'clareador',
      'serum',
      'protetor solar',
      'multiprotetor',
    ],
  ),
  (
    'Cabelos',
    [
      'lumina',
      'shampoo',
      'condicionador',
      'pentear',
      'capilar',
      'cronocapilar',
      'cabelos',
      'protetor termico',
    ],
  ),
  (
    'Maquiagens',
    [
      'batom',
      'gloss',
      'labial',
      'labios',
      'po compacto',
      'lapis',
      'palette',
      'pincel',
      'kajal',
      'brow',
      'faces',
      'color trend',
      'ultramatte',
      'corretivo',
      'maquiagem',
      'mascara para cilios',
      'blush',
      'delineador',
    ],
  ),
  ('Sabonetes', ['sabonete', 'sabonetes']),
  (
    'Corpo',
    [
      'hidratante',
      'creme',
      'polpa',
      'nectar',
      'oleo',
      'antitranspirante',
      'corporal',
      'corpo',
      'maos',
      'pes',
      'mousse',
      'alcool gel',
      'lencos',
    ],
  ),
  (
    'Perfumes',
    [
      'perfume',
      'parfum',
      'colonia',
      'body splash',
      'essencial',
      'kaiak',
      'ilia',
      'luna',
      'humor',
      'biografia',
      'kriska',
      'natura homem',
      'aguas',
      'una',
      'miniatura',
    ],
  ),
];

final _padroes = [
  for (final (categoria, palavras) in _regras)
    (
      categoria,
      RegExp(
        '(?<![a-z0-9])(?:${palavras.map(RegExp.escape).join('|')})(?![a-z0-9])',
      ),
    ),
];

String categorizar(String nomeProduto) {
  final nome = semAcento(nomeProduto.toLowerCase());
  for (final (categoria, padrao) in _padroes) {
    if (padrao.hasMatch(nome)) return categoria;
  }
  return categoriaOutros;
}

const _acentos = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ñ': 'n',
};

/// Remove acentos de texto já em minúsculas.
String semAcento(String texto) =>
    texto.split('').map((c) => _acentos[c] ?? c).join();
