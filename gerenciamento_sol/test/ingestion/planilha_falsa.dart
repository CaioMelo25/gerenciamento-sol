import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:gerenciamento_sol/ingestion/relatorio_emana_pay.dart';

/// Cabeçalho do relatório "Exportar Vendas" do Emana Pay (como vem de verdade).
const cabecalhoEmanaPay = [
  'Data da Transação',
  'Id do Pedido',
  'Nome do Comprador',
  'E-mail do Comprador',
  'Descritivo',
  'Meio de Pagamento',
  'Status',
  'Valor Total',
  'Lucro da Venda',
  'Taxas e Pagamento',
  'Valor estornado',
  'Números de Parcelas',
  'Categoria',
  'Razão',
  'Observação',
];

/// Linha do relatório com as colunas que importam (o resto vazio).
List<String> linhaEmanaPay(
  String data,
  String numero,
  String status,
  String valor,
  String lucro, {
  String meio = 'Pix',
  String parcelas = '1',
}) => [
  data,
  numero,
  '',
  '',
  '',
  meio,
  status,
  valor,
  lucro,
  '',
  '',
  parcelas,
  '',
  '',
  '',
];

/// Monta um .xlsx mínimo, com textos compartilhados como o do Emana Pay.
Uint8List planilhaXlsx(List<List<String>> linhas) {
  final textos = <String>[];
  int indice(String t) {
    final i = textos.indexOf(t);
    if (i >= 0) return i;
    textos.add(t);
    return textos.length - 1;
  }

  String esc(String t) => const HtmlEscape(HtmlEscapeMode.element).convert(t);
  final rows = StringBuffer();
  for (final (r, linha) in linhas.indexed) {
    rows.write('<row r="${r + 1}">');
    for (final (c, valor) in linha.indexed) {
      if (valor.isEmpty) continue;
      final ref = '${String.fromCharCode(65 + c)}${r + 1}';
      rows.write('<c r="$ref" t="s"><v>${indice(valor)}</v></c>');
    }
    rows.write('</row>');
  }
  const ns = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
  final zip = Archive()
    ..add(
      ArchiveFile.string(
        'xl/worksheets/sheet1.xml',
        '<worksheet xmlns="$ns"><sheetData>$rows</sheetData></worksheet>',
      ),
    )
    ..add(
      ArchiveFile.string(
        'xl/sharedStrings.xml',
        '<sst xmlns="$ns">'
            '${textos.map((t) => '<si><t>${esc(t)}</t></si>').join()}</sst>',
      ),
    );
  return Uint8List.fromList(ZipEncoder().encode(zip));
}

/// Linha já lida, para testar o banco sem passar pela planilha.
LinhaEmanaPay linhaLida(
  DateTime data,
  String numero,
  int valor,
  int lucro, {
  StatusEmanaPay status = StatusEmanaPay.pago,
}) => (
  numero: numero,
  data: data,
  valor: valor,
  lucro: lucro,
  status: status,
  formaPagamento: 'Pix',
  parcelas: 1,
);
