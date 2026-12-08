import 'dart:typed_data';

import 'package:enough_mail/mime.dart';

import 'html_texto.dart';
import 'money.dart';
import 'pedido_extraido.dart';
import 'validacao.dart';

/// Versão do parser gravada com cada e-mail: quando subir, a tela de contas pode
/// oferecer "reprocessar" os e-mails guardados com versão menor.
const versaoParser = 1;

/// Lê o e-mail "Seu pedido foi aprovado!" da Natura (modelos cf e Minha Loja).
///
/// O texto visível da tabela vem em ordem limpa:
/// `Resumo do seu pedido [Natura|Avon]`, `Produto`, cabeçalhos até `Valor (R$)`, depois
/// por item: nome, preço De, preço Por (ou um só preço), quantidade, valor; depois o resumo
/// (rótulo e valor, às vezes no mesmo texto, às vezes vazio) e `Forma de pagamento:`.
/// Formatos e armadilhas: docs/EMAILS-NATURA.md.
class ParserNatura {
  const ParserNatura();

  static const _assuntoAprovado = 'pedido foi aprovado';

  /// Se o e-mail é uma aprovação de pedido da Natura/Minha Loja.
  bool ehAprovacao(MimeMessage email) {
    final assunto = (email.decodeSubject() ?? '').toLowerCase();
    final remetente = (email.from?.firstOrNull?.email ?? '').toLowerCase();
    final daNatura =
        remetente.contains('natura') || remetente.contains('minhaloja');
    return daNatura && assunto.contains(_assuntoAprovado);
  }

  PedidoExtraido lerBytes(Uint8List bytes) =>
      ler(MimeMessage.parseFromData(bytes));

  PedidoExtraido ler(MimeMessage email) {
    final html = email.decodeTextHtmlPart();
    if (html == null) {
      throw const FormatException('E-mail sem parte HTML');
    }
    final remetente = (email.from?.firstOrNull?.email ?? '').toLowerCase();
    final modelo = remetente.contains('minhaloja')
        ? ModeloEmail.minhaloja
        : ModeloEmail.cf;
    final data = (email.decodeDate() ?? DateTime.fromMillisecondsSinceEpoch(0))
        .toUtc();
    return lerHtml(html, modelo: modelo, data: data);
  }

  /// Parte central, separada para testes: recebe o HTML já decodificado.
  PedidoExtraido lerHtml(
    String html, {
    required ModeloEmail modelo,
    required DateTime data,
  }) {
    final tokens = textosDoHtml(html);
    final itens = <ItemExtraido>[];
    final avisosDeLeitura = <String>[];
    final resumo = <_Campo, int?>{for (final c in _Campo.values) c: null};
    FormatoTabela? formato;
    String? marca;
    String? formaPagamento;

    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      if (t.startsWith(_resumoDoPedido)) {
        final resto = t
            .substring(_resumoDoPedido.length)
            .replaceAll(RegExp(r'^[\s:]+|[\s:]+$'), '');
        marca = resto.isEmpty ? null : resto;
        i++;
        continue;
      }
      if (t == 'Produto' &&
          i + 1 < tokens.length &&
          tokens[i + 1].startsWith('Valor Unitário')) {
        // Cabeçalho da tabela até "Valor (R$)".
        final cabecalho = <String>[];
        i++;
        while (i < tokens.length && tokens[i] != 'Valor (R\$)') {
          cabecalho.add(tokens[i]);
          i++;
        }
        i++;
        formato = cabecalho.any((c) => c.contains('Por'))
            ? FormatoTabela.dePor
            : FormatoTabela.umPreco;
        final nPrecos = formato == FormatoTabela.dePor ? 2 : 1;

        // Linhas de item até o resumo ou a próxima tabela (pedido Natura + Avon).
        while (i < tokens.length &&
            _rotulo(tokens[i]) == null &&
            !tokens[i].startsWith(_resumoDoPedido)) {
          final nome = <String>[];
          while (i < tokens.length && !pareceDinheiro(tokens[i])) {
            nome.add(tokens[i]);
            i++;
          }
          if (i + nPrecos + 2 > tokens.length ||
              !RegExp(r'^\d+$').hasMatch(tokens[i + nPrecos])) {
            avisosDeLeitura.add('linha de item não reconhecida');
            break;
          }
          final precos = [
            for (var k = 0; k < nPrecos; k++) centavos(tokens[i + k]),
          ];
          itens.add(
            ItemExtraido(
              marca: marca,
              nome: nome.join(' '),
              precoDe: precos.first,
              precoPor: precos.last,
              quantidade: int.parse(tokens[i + nPrecos]),
              valor: centavos(tokens[i + nPrecos + 1]),
            ),
          );
          i += nPrecos + 2;
        }
        continue;
      }
      final rotulo = _rotulo(t);
      if (rotulo != null && formato != null) {
        final (campo, resto) = rotulo;
        if (resto.isNotEmpty && pareceDinheiro(resto)) {
          resumo[campo] = centavos(resto);
        } else if (i + 1 < tokens.length &&
            pareceDinheiro(tokens[i + 1]) &&
            _rotulo(tokens[i + 1]) == null) {
          resumo[campo] = centavos(tokens[i + 1]);
          i++;
        }
        // Senão, o rótulo veio sem valor (ex.: "DESCONTO (R$)" vazio): fica null.
        i++;
        continue;
      }
      if (t.startsWith('Forma de pagamento')) {
        if (i + 1 < tokens.length) formaPagamento = tokens[i + 1];
        break;
      }
      i++;
    }

    final avisos = [
      ...avisosDeLeitura,
      ...conferirPedido(
        itens: itens,
        subtotal: resumo[_Campo.subtotal],
        desconto: resumo[_Campo.desconto],
        frete: resumo[_Campo.frete],
        total: resumo[_Campo.total],
        cashback: resumo[_Campo.cashback],
        formaPagamento: formaPagamento,
      ),
    ];
    return PedidoExtraido(
      modelo: modelo,
      formato: formato,
      data: data,
      itens: itens,
      subtotal: resumo[_Campo.subtotal],
      consultoria: resumo[_Campo.consultoria],
      desconto: resumo[_Campo.desconto],
      cashback: resumo[_Campo.cashback],
      frete: resumo[_Campo.frete],
      total: resumo[_Campo.total],
      formaPagamento: formaPagamento,
      status: avisos.isEmpty ? StatusPedido.ok : StatusPedido.revisar,
      avisos: avisos,
    );
  }

  static const _resumoDoPedido = 'Resumo do seu pedido';

  /// Rótulos do resumo, na ordem de teste (os mais longos primeiro).
  static const _rotulos = [
    ('SUBTOTAL', _Campo.subtotal),
    ('CONSULTORIA', _Campo.consultoria),
    ('DESCONTO APLICADO', _Campo.desconto),
    ('DESCONTO', _Campo.desconto),
    ('CASHBACK UTILIZADO', _Campo.cashback),
    ('FRETE', _Campo.frete),
    ('TOTAL PAGO', _Campo.total),
    ('TOTAL', _Campo.total),
  ];

  /// "TOTAL PAGO: R$ R$ 179,94" → (total, "R$ R$ 179,94"); `null` se não for rótulo do resumo.
  static (_Campo, String)? _rotulo(String token) {
    final base = token.replaceAll('(R\$)', '').trim();
    for (final (nome, campo) in _rotulos) {
      if (base.toUpperCase().startsWith(nome)) {
        final resto = base
            .substring(nome.length)
            .trim()
            .replaceFirst(RegExp(r'^:\s*'), '')
            .trim();
        return (campo, resto);
      }
    }
    return null;
  }
}

enum _Campo { subtotal, consultoria, desconto, cashback, frete, total }
