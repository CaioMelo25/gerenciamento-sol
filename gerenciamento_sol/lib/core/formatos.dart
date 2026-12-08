import 'package:intl/intl.dart';

final _reais = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

/// 14217 → "R$ 142,17".
String reais(int centavos) => _reais.format(centavos / 100);

/// "08/12/2026" no horário do celular (Brasília).
String dataCurta(DateTime instante) =>
    DateFormat('dd/MM/yyyy').format(instante.toLocal());

/// "08/12 às 14:30".
String dataEHora(DateTime instante) =>
    DateFormat("dd/MM 'às' HH:mm").format(instante.toLocal());
