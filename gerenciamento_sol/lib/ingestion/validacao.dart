import 'pedido_extraido.dart';

/// Conferências de um pedido lido do e-mail. Lista vazia = tudo fecha.
///
/// Regras (ver docs/EMAILS-NATURA.md), com tolerância de 1 centavo por item:
/// - Σ(Por × qtd) = SUBTOTAL
/// - Σ(De × qtd) − DESCONTO + FRETE = TOTAL
/// - cada linha: Por × qtd = valor
/// - pagamento "CASHBACK" sem o valor usado → não dá para saber o gasto real
List<String> conferirPedido({
  required List<ItemExtraido> itens,
  required int? subtotal,
  required int? desconto,
  required int? frete,
  required int? total,
  required int? cashback,
  required String? formaPagamento,
}) {
  final avisos = <String>[];
  if (itens.isEmpty) avisos.add('nenhum item encontrado');
  if (itens.any((i) => i.precoPor * i.quantidade != i.valor)) {
    avisos.add('valor de uma linha difere de preço × quantidade');
  }
  final tolerancia = itens.isEmpty ? 1 : itens.length;
  final somaPor = itens.fold(0, (s, i) => s + i.precoPor * i.quantidade);
  final somaDe = itens.fold(0, (s, i) => s + i.precoDe * i.quantidade);
  if (subtotal == null || (somaPor - subtotal).abs() > tolerancia) {
    avisos.add('soma dos itens difere do subtotal');
  }
  if (total == null ||
      (somaDe - (desconto ?? 0) + (frete ?? 0) - total).abs() > tolerancia) {
    avisos.add('total não fecha com itens − desconto + frete');
  }
  if (formaPagamento != null &&
      formaPagamento.toUpperCase().contains('CASHBACK') &&
      cashback == null) {
    avisos.add('pago com cashback, mas o e-mail não informa o valor usado');
  }
  return avisos;
}
