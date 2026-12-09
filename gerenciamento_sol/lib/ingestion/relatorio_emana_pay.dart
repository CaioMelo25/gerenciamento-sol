import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../core/formatos.dart' show lerReais;
import 'categorizador.dart' show semAcento;

/// Situação do pedido no relatório do Emana Pay. Gravado no banco: NUNCA renomear.
enum StatusEmanaPay { pago, aReceber, cancelado }

/// Uma linha do relatório "Exportar Vendas" do app Emana Pay (.xlsx, até 90 dias).
///
/// Apesar do nome, são os **pedidos dela** na Natura/Avon, não as vendas a
/// clientes: `valor` é o que ela pagou (= TOTAL − cashback do e-mail) e `lucro`
/// é a comissão que cai de verdade na conta (menor que a CONSULTORIA do e-mail).
typedef LinhaEmanaPay = ({
  String numero,
  DateTime data,
  int valor,
  int lucro,
  StatusEmanaPay status,
  String? formaPagamento,
  int? parcelas,
});

class RelatorioInvalido implements Exception {
  const RelatorioInvalido(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

const _naoE = RelatorioInvalido(
  'Esse arquivo não é o relatório de vendas do Emana Pay. '
  'No Emana Pay, use "Exportar Vendas" e escolha aqui o arquivo que chegou '
  'no e-mail.',
);

/// Colunas pelo título (a ordem pode mudar de uma versão do relatório para outra).
const _colunas = {
  'data': 'data da transacao',
  'numero': 'id do pedido',
  'forma': 'meio de pagamento',
  'status': 'status',
  'valor': 'valor total',
  'lucro': 'lucro da venda',
  'parcelas': 'numeros de parcelas',
};
const _obrigatorias = ['data', 'numero', 'status', 'valor', 'lucro'];

List<LinhaEmanaPay> lerRelatorioEmanaPay(Uint8List bytes) {
  final List<List<String>> planilha;
  try {
    planilha = _lerPlanilha(bytes);
  } on RelatorioInvalido {
    rethrow;
  } catch (_) {
    // zip quebrado, XML inválido, célula que aponta para texto que não existe…
    throw _naoE;
  }

  final inicio = planilha.indexWhere(
    (l) => l.any((c) => _normal(c) == _colunas['numero']),
  );
  if (inicio < 0) throw _naoE;
  final cabecalho = planilha[inicio].map(_normal).toList();
  final pos = {
    for (final MapEntry(:key, :value) in _colunas.entries)
      key: cabecalho.indexOf(value),
  };
  if (_obrigatorias.any((c) => pos[c]! < 0)) throw _naoE;

  final linhas = <LinhaEmanaPay>[];
  for (var i = inicio + 1; i < planilha.length; i++) {
    final l = planilha[i];
    String col(String nome) {
      final p = pos[nome]!;
      return p >= 0 && p < l.length ? l[p].trim() : '';
    }

    final numero = col('numero');
    if (numero.isEmpty) continue;
    Never erro(String motivo) =>
        throw RelatorioInvalido('Linha ${i + 1} do relatório: $motivo');

    final data =
        _lerData(col('data')) ?? erro('data "${col('data')}" inválida.');
    final valor =
        lerReais(col('valor')) ?? erro('valor "${col('valor')}" inválido.');
    final lucro =
        lerReais(col('lucro')) ?? erro('lucro "${col('lucro')}" inválido.');
    final status = switch (_normal(col('status'))) {
      'pago' => StatusEmanaPay.pago,
      'a receber' => StatusEmanaPay.aReceber,
      'cancelado' => StatusEmanaPay.cancelado,
      _ => erro('situação "${col('status')}" desconhecida.'),
    };
    linhas.add((
      numero: numero,
      data: data,
      valor: valor,
      lucro: lucro,
      status: status,
      formaPagamento: col('forma').isEmpty ? null : col('forma'),
      parcelas: int.tryParse(col('parcelas')),
    ));
  }
  return linhas;
}

String _normal(String s) =>
    semAcento(s.toLowerCase()).replaceAll(RegExp(r'\s+'), ' ').trim();

/// "08/12/2026" (ou o número de dias do Excel), às 12:00 em Brasília.
DateTime? _lerData(String texto) {
  final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(texto);
  if (m != null) {
    final (d, mes, a) = (
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
    final data = DateTime.utc(a, mes, d, 15);
    return data.day == d && data.month == mes ? data : null;
  }
  final serial = double.tryParse(texto);
  if (serial == null || serial < 1) return null;
  final dia = DateTime.utc(1899, 12, 30).add(Duration(days: serial.floor()));
  return DateTime.utc(dia.year, dia.month, dia.day, 15);
}

/// Primeira aba do .xlsx como linhas de texto (células vazias = '').
List<List<String>> _lerPlanilha(Uint8List bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);
  String? arquivo(String nome) {
    final f = zip.findFile(nome);
    return f == null ? null : utf8.decode(f.content);
  }

  final abas =
      zip.files
          .map((f) => f.name)
          .where((n) => RegExp(r'^xl/worksheets/sheet\d+\.xml$').hasMatch(n))
          .toList()
        ..sort();
  if (abas.isEmpty) throw _naoE;

  final compartilhados = <String>[
    if (arquivo('xl/sharedStrings.xml') case final xml?)
      for (final si in XmlDocument.parse(xml).findAllElements('si'))
        si.findAllElements('t').map((t) => t.innerText).join(),
  ];

  final linhas = <List<String>>[];
  for (final row in XmlDocument.parse(
    arquivo(abas.first)!,
  ).findAllElements('row')) {
    final linha = <String>[];
    for (final c in row.findElements('c')) {
      final coluna = _indiceDaColuna(c.getAttribute('r'));
      final texto = switch (c.getAttribute('t')) {
        's' => compartilhados[int.parse(c.getElement('v')!.innerText)],
        'inlineStr' => c.findAllElements('t').map((t) => t.innerText).join(),
        _ => c.getElement('v')?.innerText ?? '',
      };
      final i = coluna ?? linha.length;
      while (linha.length <= i) {
        linha.add('');
      }
      linha[i] = texto;
    }
    linhas.add(linha);
  }
  return linhas;
}

/// "C12" → 2.
int? _indiceDaColuna(String? referencia) {
  final letras = RegExp(r'^[A-Z]+').firstMatch(referencia ?? '')?.group(0);
  if (letras == null) return null;
  var n = 0;
  for (final c in letras.codeUnits) {
    n = n * 26 + (c - 64);
  }
  return n - 1;
}
