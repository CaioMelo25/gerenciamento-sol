/// O que foi lido de um e-mail "Seu pedido foi aprovado!". Valores em centavos.
library;

enum ModeloEmail { cf, minhaloja }

enum FormatoTabela {
  /// Colunas "Valor Unitário De" e "Por" (a partir de 2024).
  dePor,

  /// Uma coluna só de preço e desconto em branco (início de 2024).
  umPreco,
}

enum StatusPedido { ok, revisar }

class ItemExtraido {
  /// "Natura" ou "Avon" quando o e-mail separa as tabelas por marca; senão `null`.
  final String? marca;
  final String nome;

  /// Preço unitário "De" (já com a promoção do dia; não é o preço de catálogo).
  final int precoDe;

  /// Preço unitário pago ("Por"). Amostra grátis = 0.
  final int precoPor;
  final int quantidade;

  /// Valor da linha como veio no e-mail (deveria ser precoPor × quantidade).
  final int valor;

  const ItemExtraido({
    required this.marca,
    required this.nome,
    required this.precoDe,
    required this.precoPor,
    required this.quantidade,
    required this.valor,
  });

  Map<String, Object?> toJson() => {
    'marca': marca,
    'nome': nome,
    'precoDe': precoDe,
    'precoPor': precoPor,
    'quantidade': quantidade,
    'valor': valor,
  };
}

class PedidoExtraido {
  final ModeloEmail modelo;
  final FormatoTabela? formato;

  /// Data do e-mail de aprovação, em UTC.
  final DateTime data;
  final List<ItemExtraido> itens;
  final int? subtotal;

  /// Comissão da consultora, recebida em dinheiro ("CONSULTORIA").
  final int? consultoria;
  final int? desconto;

  /// Cashback usado como pagamento. O `total` do e-mail NÃO o desconta.
  final int? cashback;
  final int? frete;
  final int? total;

  /// Como veio no e-mail. Com cashback, diz "CASHBACK" mesmo se o resto foi PIX.
  final String? formaPagamento;
  final StatusPedido status;
  final List<String> avisos;

  const PedidoExtraido({
    required this.modelo,
    required this.formato,
    required this.data,
    required this.itens,
    required this.subtotal,
    required this.consultoria,
    required this.desconto,
    required this.cashback,
    required this.frete,
    required this.total,
    required this.formaPagamento,
    required this.status,
    required this.avisos,
  });

  /// O que saiu do bolso: total do e-mail − cashback usado.
  int? get gastoReal => total == null ? null : total! - (cashback ?? 0);

  Map<String, Object?> toJson() => {
    'modelo': modelo.name,
    'formato': switch (formato) {
      FormatoTabela.dePor => 'de_por',
      FormatoTabela.umPreco => 'um_preco',
      null => null,
    },
    'data': '${data.toUtc().toIso8601String().split('.').first}Z',
    'itens': [for (final item in itens) item.toJson()],
    'subtotal': subtotal,
    'consultoria': consultoria,
    'desconto': desconto,
    'cashback': cashback,
    'frete': frete,
    'total': total,
    'formaPagamento': formaPagamento,
    'status': status.name,
    'avisos': avisos,
  };
}
