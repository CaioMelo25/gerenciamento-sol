import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../core/datas.dart';
import 'categorizador.dart';
import 'pedido_extraido.dart';

/// "Batom  Matte Fáces" → "batom matte faces": o mesmo produto em pedidos diferentes.
String nomeNormalizado(String nome) =>
    semAcento(nome.toLowerCase()).replaceAll(RegExp(r'\s+'), ' ').trim();

/// Identifica o pedido sem depender do e-mail: o e-mail de aprovação não traz o número
/// do pedido, e o mesmo pedido pode chegar em mais de uma conta (cada cópia com outro
/// Message-ID). Usa o dia em Brasília, os totais e os itens em ordem fixa.
String impressaoDigital(PedidoExtraido pedido) {
  final itens = [
    for (final i in pedido.itens)
      '${nomeNormalizado(i.nome)}|${i.quantidade}|${i.precoPor}',
  ]..sort();
  final texto = [
    diaEmBrasilia(pedido.data),
    pedido.subtotal,
    pedido.total,
    ...itens,
  ].join('\n');
  return sha256.convert(utf8.encode(texto)).toString();
}
