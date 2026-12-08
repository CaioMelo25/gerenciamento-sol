import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

const _ignorados = {'style', 'script', 'title', 'head'};

/// Textos visíveis do HTML, na ordem do documento, com espaços normalizados.
///
/// Comentários (o e-mail esconde blocos inteiros dentro deles), estilos e scripts ficam de fora.
List<String> textosDoHtml(String html) {
  final documento = html_parser.parse(html);
  final textos = <String>[];
  void visitar(Node no) {
    if (no is Element && _ignorados.contains(no.localName)) return;
    if (no is Text) {
      final texto = no.data.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (texto.isNotEmpty) textos.add(texto);
      return;
    }
    for (final filho in no.nodes) {
      visitar(filho);
    }
  }

  visitar(documento);
  return textos;
}
