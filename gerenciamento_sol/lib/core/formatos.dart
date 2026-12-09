import 'package:intl/intl.dart';

final _reais = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

/// 14217 → "R$ 142,17".
String reais(int centavos) => _reais.format(centavos / 100);

/// 14217 → "142,17": para preencher um campo de valor.
String reaisSemSimbolo(int centavos) =>
    '${centavos ~/ 100},${(centavos % 100).toString().padLeft(2, '0')}';

/// "08/12/2026" no horário do celular (Brasília).
String dataCurta(DateTime instante) =>
    DateFormat('dd/MM/yyyy').format(instante.toLocal());

/// "08/12 às 14:30".
String dataEHora(DateTime instante) =>
    DateFormat("dd/MM 'às' HH:mm").format(instante.toLocal());

/// E-mail longo quebra antes do "@" (e não no meio de "gmail.com").
String emailQuebravel(String endereco) => endereco.replaceFirst('@', '​@');

/// Valor digitado por ela → centavos. Aceita "15", "15,5", "15,50", "1.234,56",
/// "R$ 15" e também "15.50" (teclado com ponto). Vazio ou inválido → null.
int? lerReais(String texto) {
  var s = texto.replaceAll(RegExp(r'R\$|\s'), '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    s = s.replaceAll('.', '').replaceFirst(',', '.');
  } else if (RegExp(r'^\d+\.\d{1,2}$').hasMatch(s)) {
    // um ponto seguido de 1 ou 2 dígitos: é o decimal
  } else {
    s = s.replaceAll('.', '');
  }
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(s);
  if (m == null) return null;
  final fracao = (m.group(2) ?? '').padRight(2, '0');
  return int.parse(m.group(1)!) * 100 + int.parse(fracao);
}
