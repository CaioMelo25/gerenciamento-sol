/// Datas no fuso de Brasília (UTC−3, sem horário de verão desde 2019).
///
/// O banco guarda instantes (UTC). "Mês" e "dia" sempre no horário dela.
library;

const _fuso = Duration(hours: 3);

/// Primeiro instante do mês em Brasília, como UTC (00:00 BRT = 03:00 UTC).
DateTime inicioDoMes(int ano, int mes) => DateTime.utc(ano, mes, 1).add(_fuso);

/// Intervalo [início, fim) do mês em Brasília.
({DateTime inicio, DateTime fim}) periodoDoMes(int ano, int mes) =>
    (inicio: inicioDoMes(ano, mes), fim: inicioDoMes(ano, mes + 1));

/// "2026-12-08": o dia em Brasília daquele instante.
String diaEmBrasilia(DateTime instante) =>
    instante.toUtc().subtract(_fuso).toIso8601String().substring(0, 10);

/// Ano e mês em Brasília daquele instante (padrão: agora).
({int ano, int mes}) mesEmBrasilia([DateTime? instante]) {
  final b = (instante ?? DateTime.now()).toUtc().subtract(_fuso);
  return (ano: b.year, mes: b.month);
}
