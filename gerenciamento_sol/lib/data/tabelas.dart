// Nos CHECK do Drift a coluna se refere a si mesma (padrão da documentação).
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../ingestion/pedido_extraido.dart';
import '../ingestion/relatorio_emana_pay.dart' show StatusEmanaPay;

export '../ingestion/relatorio_emana_pay.dart' show StatusEmanaPay;

// Regras do esquema:
// - Dinheiro sempre em centavos (int).
// - Datas são instantes (UTC); "mês" é calculado no fuso de Brasília (lib/core/datas.dart).
// - Os valores dos enums ficam gravados como texto: NUNCA renomear um valor.
// - Toda mudança aqui: subir `schemaVersion`, rodar `dart run drift_dev make-migrations`,
//   escrever o passo em `onUpgrade` e o teste em test/drift/.

/// Situação de um pedido de compra.
/// `revisar`: as contas do e-mail não fecham ou falta dado.
/// `conferido`: ela olhou na tela de revisão e confirmou (ou corrigiu o cashback).
/// `cancelado` e `conferido` são escolhas dela: reprocessar os e-mails nunca desfaz.
enum StatusCompra { ok, revisar, cancelado, conferido }

/// O que aconteceu com um e-mail guardado.
/// `importado`: virou pedido (novo ou ligado a um que já existia, de outra conta).
/// `ignorado`: não é aprovação de pedido. `erro`: não deu para ler (ver coluna `erro`).
enum StatusEmail { importado, ignorado, erro }

@DataClassName('Categoria')
class Categorias extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text().unique()();

  /// Cor ARGB.
  IntColumn get cor => integer()();
  IntColumn get ordem => integer().withDefault(const Constant(0))();
}

@DataClassName('Produto')
class Produtos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();

  /// Minúsculas, sem acento e espaços simples: identifica o mesmo produto entre pedidos.
  TextColumn get nomeNormalizado => text().unique()();
  IntColumn get categoriaId => integer().references(Categorias, #id)();

  /// A mãe escolheu a categoria: a automática nunca sobrescreve.
  BoolColumn get categoriaManual =>
      boolean().withDefault(const Constant(false))();
}

@DataClassName('ContaEmail')
class ContasEmail extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// A senha de app fica no armazenamento seguro do Android, nunca no banco.
  TextColumn get endereco => text().unique()();
  IntColumn get uidValidity => integer().nullable()();
  IntColumn get ultimoUid => integer().nullable()();
  DateTimeColumn get ultimaSync => dateTime().nullable()();
}

@DataClassName('PedidoCompra')
class PedidosCompra extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Data do e-mail de aprovação.
  DateTimeColumn get data => dateTime()();
  TextColumn get modelo => textEnum<ModeloEmail>()();
  IntColumn get subtotal => integer().nullable()();

  /// CONSULTORIA: comissão que ela recebe em dinheiro.
  IntColumn get consultoria => integer().nullable()();
  IntColumn get desconto => integer().nullable()();

  /// CASHBACK UTILIZADO: abatido do que ela pagou (o TOTAL do e-mail não desconta).
  IntColumn get cashback => integer().nullable()();
  IntColumn get frete => integer().nullable()();

  /// TOTAL do e-mail. Gasto real = total − cashback.
  IntColumn get total => integer().nullable()();
  TextColumn get formaPagamento => text().nullable()();

  /// Mesmo pedido recebido em contas diferentes tem a mesma impressão digital.
  TextColumn get impressaoDigital => text().unique()();
  TextColumn get status => textEnum<StatusCompra>()();

  /// Avisos da conferência, um por linha.
  TextColumn get avisos => text().withDefault(const Constant(''))();
}

@DataClassName('ItemCompra')
class ItensCompra extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get pedidoId =>
      integer().references(PedidosCompra, #id, onDelete: KeyAction.cascade)();
  IntColumn get produtoId => integer().references(Produtos, #id)();

  /// "Natura" ou "Avon" (pedido misto do Minha Loja); null no modelo antigo.
  TextColumn get marca => text().nullable()();
  IntColumn get quantidade => integer()();

  /// Preço unitário "De" e "Por" (o que ela pagou, antes do rateio do pedido).
  IntColumn get precoDe => integer()();
  IntColumn get precoPor => integer()();

  /// Valor da linha no e-mail (deveria ser precoPor × quantidade).
  IntColumn get valor => integer()();
}

@DataClassName('EmailBruto')
class EmailsBrutos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get contaId =>
      integer().references(ContasEmail, #id, onDelete: KeyAction.cascade)();
  TextColumn get messageId => text()();
  IntColumn get uid => integer().nullable()();
  DateTimeColumn get data => dateTime()();
  TextColumn get assunto => text()();

  /// O .eml inteiro, compactado: permite reprocessar quando o parser melhorar.
  BlobColumn get conteudoGzip => blob()();
  IntColumn get versaoParser => integer()();
  TextColumn get status => textEnum<StatusEmail>()();
  TextColumn get erro => text().nullable()();
  IntColumn get pedidoId => integer().nullable().references(
    PedidosCompra,
    #id,
    onDelete: KeyAction.setNull,
  )();

  @override
  List<Set<Column>> get uniqueKeys => [
    {contaId, messageId},
  ];
}

@DataClassName('Cliente')
class Clientes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  TextColumn get telefone => text().nullable()();
  DateTimeColumn get criadoEm => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('Venda')
class Vendas extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get clienteId => integer().nullable().references(
    Clientes,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get data => dateTime()();

  /// Preço combinado com o cliente (livre).
  IntColumn get total => integer().check(total.isBiggerThanValue(0))();
  TextColumn get observacao => text().nullable()();
}

@DataClassName('ItemVenda')
class ItensVenda extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vendaId =>
      integer().references(Vendas, #id, onDelete: KeyAction.cascade)();

  /// Opcional: liga a venda a um produto comprado (para estoque e lucro por item).
  IntColumn get produtoId => integer().nullable().references(
    Produtos,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get descricao => text()();
  IntColumn get quantidade =>
      integer().check(quantidade.isBiggerThanValue(0))();
  IntColumn get precoUnitario =>
      integer().check(precoUnitario.isBiggerOrEqualValue(0))();
}

@DataClassName('Pagamento')
class Pagamentos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vendaId =>
      integer().references(Vendas, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get data => dateTime()();
  IntColumn get valor => integer().check(valor.isBiggerThanValue(0))();
  TextColumn get forma => text().nullable()();
}

/// Pedido do relatório "Exportar Vendas" do Emana Pay (importado por ela todo mês).
///
/// Traz o que ela pagou e a comissão que caiu de verdade, mas não os produtos.
/// Quando o mesmo pedido veio por e-mail, `pedidoId` liga os dois (refeito a cada
/// pedido gravado, porque reprocessar os e-mails recria os pedidos); sem e-mail
/// (ex.: feito na conta dela, que o app não lê), conta sozinho no Gastei e na comissão.
@DataClassName('PedidoEmanaPay')
class PedidosEmanaPay extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// "Id do Pedido" (o número do pedido na Natura).
  TextColumn get numero => text().unique()();
  DateTimeColumn get data => dateTime()();

  /// "Valor Total": o que ela pagou (TOTAL do e-mail − cashback).
  IntColumn get valor => integer()();

  /// "Lucro da Venda": comissão que cai na conta (0 se cancelado).
  IntColumn get lucro => integer()();
  TextColumn get status => textEnum<StatusEmanaPay>()();
  TextColumn get formaPagamento => text().nullable()();
  IntColumn get parcelas => integer().nullable()();
  IntColumn get pedidoId => integer().nullable().unique().references(
    PedidosCompra,
    #id,
    onDelete: KeyAction.setNull,
  )();
}
