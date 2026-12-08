/// Conversão de valores em reais dos e-mails da Natura para centavos.
///
/// Os e-mails misturam formatos no mesmo pedido: `R$ 55,93` nos itens, `309.59` no resumo do
/// modelo antigo, `- R$ R$ 62,18` e `GRÁTIS` no modelo Minha Loja.
library;

final _soDinheiro = RegExp(
  r'^-?\s*(?:R\$\s*)*-?\s*[\d.,]+$|^GR[ÁA]TIS$',
  caseSensitive: false,
);

/// Se o texto inteiro é um valor em dinheiro (ou "GRÁTIS").
bool pareceDinheiro(String texto) => _soDinheiro.hasMatch(texto.trim());

/// Converte para centavos. O sinal é ignorado: "- R$ 4,98" vira 498.
///
/// O último separador (vírgula ou ponto) seguido de exatamente 2 dígitos é o decimal;
/// os demais são separadores de milhar: "1.234,56", "1,234.56" e "1234.56" viram 123456.
int centavos(String texto) {
  final s = texto.replaceAll(RegExp(r'R\$|\s|-'), '');
  if (s.toUpperCase() == 'GRÁTIS' || s.toUpperCase() == 'GRATIS') return 0;
  final ultimo = s.lastIndexOf(RegExp(r'[.,]'));
  final String inteiro;
  final String fracao;
  if (ultimo >= 0 && s.length - ultimo - 1 == 2) {
    inteiro = s.substring(0, ultimo).replaceAll(RegExp(r'[.,]'), '');
    fracao = s.substring(ultimo + 1);
  } else {
    inteiro = s.replaceAll(RegExp(r'[.,]'), '');
    fracao = '00';
  }
  if (!RegExp(r'^\d*$').hasMatch(inteiro) ||
      !RegExp(r'^\d\d$').hasMatch(fracao)) {
    throw FormatException('Valor em reais inválido', texto);
  }
  return int.parse(inteiro.isEmpty ? '0' : inteiro) * 100 + int.parse(fracao);
}
