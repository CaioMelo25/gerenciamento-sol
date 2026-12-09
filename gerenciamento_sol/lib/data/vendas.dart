import 'package:drift/drift.dart';

import 'database.dart';

/// Item de uma venda nova. O produto é opcional: ela pode só descrever.
typedef ItemVendaNovo = ({
  String descricao,
  int quantidade,
  int precoUnitario,
  int? produtoId,
});

/// Quanto cada cliente comprou, pagou e ainda deve (fiado).
class SaldoCliente {
  const SaldoCliente({
    required this.clienteId,
    required this.nome,
    required this.comprou,
    required this.pagou,
  });

  final int clienteId;
  final String nome;
  final int comprou;
  final int pagou;
  int get deve => comprou - pagou;
}

extension VendasDb on AppDatabase {
  Future<int> adicionarCliente(String nome, {String? telefone}) {
    final limpo = nome.trim();
    if (limpo.isEmpty) throw ArgumentError('Nome do cliente vazio');
    return into(
      clientes,
    ).insert(ClientesCompanion.insert(nome: limpo, telefone: Value(telefone)));
  }

  /// Registra a venda e, se houver, o que o cliente pagou na hora.
  /// `pagoAgora` < `total` = fiado: precisa de cliente para saber quem deve.
  Future<int> registrarVenda({
    int? clienteId,
    required DateTime data,
    required int total,
    int pagoAgora = 0,
    String? formaPagamento,
    String? observacao,
    List<ItemVendaNovo> itens = const [],
  }) {
    if (total <= 0) throw ArgumentError.value(total, 'total', 'deve ser > 0');
    if (pagoAgora < 0 || pagoAgora > total) {
      throw ArgumentError.value(pagoAgora, 'pagoAgora', 'entre 0 e o total');
    }
    if (pagoAgora < total && clienteId == null) {
      throw ArgumentError('Venda fiado precisa de cliente');
    }
    return transaction(() async {
      final vendaId = await into(vendas).insert(
        VendasCompanion.insert(
          clienteId: Value(clienteId),
          data: data,
          total: total,
          observacao: Value(observacao),
        ),
      );
      for (final item in itens) {
        await into(itensVenda).insert(
          ItensVendaCompanion.insert(
            vendaId: vendaId,
            produtoId: Value(item.produtoId),
            descricao: item.descricao,
            quantidade: item.quantidade,
            precoUnitario: item.precoUnitario,
          ),
        );
      }
      if (pagoAgora > 0) {
        await into(pagamentos).insert(
          PagamentosCompanion.insert(
            vendaId: vendaId,
            data: data,
            valor: pagoAgora,
            forma: Value(formaPagamento),
          ),
        );
      }
      return vendaId;
    });
  }

  /// Quanto ainda falta pagar de uma venda.
  Future<int> saldoDaVenda(int vendaId) async {
    final venda = await (select(
      vendas,
    )..where((t) => t.id.equals(vendaId))).getSingle();
    final pago = pagamentos.valor.sum();
    final linha =
        await (selectOnly(pagamentos)
              ..addColumns([pago])
              ..where(pagamentos.vendaId.equals(vendaId)))
            .getSingle();
    return venda.total - (linha.read(pago) ?? 0);
  }

  /// Pagamento (parcial ou total) de uma venda fiado. Não aceita pagar mais que o saldo.
  Future<int> registrarPagamento({
    required int vendaId,
    required int valor,
    required DateTime data,
    String? forma,
  }) => transaction(() async {
    final saldo = await saldoDaVenda(vendaId);
    if (valor <= 0 || valor > saldo) {
      throw ArgumentError.value(valor, 'valor', 'entre 1 centavo e $saldo');
    }
    return into(pagamentos).insert(
      PagamentosCompanion.insert(
        vendaId: vendaId,
        data: data,
        valor: valor,
        forma: Value(forma),
      ),
    );
  });

  /// Clientes com o que compraram, pagaram e devem; quem deve mais primeiro.
  Stream<List<SaldoCliente>> watchSaldosClientes() =>
      customSelect(
        '''
    SELECT c.id, c.nome,
      COALESCE((SELECT SUM(v.total) FROM vendas v WHERE v.cliente_id = c.id), 0) AS comprou,
      COALESCE((SELECT SUM(p.valor) FROM pagamentos p
                JOIN vendas v ON v.id = p.venda_id
                WHERE v.cliente_id = c.id), 0) AS pagou
    FROM clientes c
    ORDER BY comprou - pagou DESC, c.nome COLLATE NOCASE
    ''',
        readsFrom: {clientes, vendas, pagamentos},
      ).watch().map(
        (linhas) => [
          for (final l in linhas)
            SaldoCliente(
              clienteId: l.read<int>('id'),
              nome: l.read<String>('nome'),
              comprou: l.read<int>('comprou'),
              pagou: l.read<int>('pagou'),
            ),
        ],
      );
}

/// Uma venda com o nome do cliente, quanto já foi pago e um resumo dos itens.
class VendaResumo {
  const VendaResumo({
    required this.id,
    required this.data,
    required this.total,
    required this.pago,
    this.clienteId,
    this.cliente,
    this.observacao,
    this.itens,
  });

  final int id;
  final DateTime data;
  final int total;
  final int pago;
  final int? clienteId;
  final String? cliente;
  final String? observacao;

  /// "2× Kaiak, 1× Batom" (null = venda sem itens).
  final String? itens;

  int get falta => total - pago;
}

/// Produto já comprado, para escolher numa venda; com o último preço pago à Natura.
typedef ProdutoParaVenda = ({int id, String nome, int? ultimoPreco});

extension VendasConsultasDb on AppDatabase {
  Future<void> editarCliente(int id, {required String nome, String? telefone}) {
    final limpo = nome.trim();
    if (limpo.isEmpty) throw ArgumentError('Nome do cliente vazio');
    final tel = telefone?.trim();
    return (update(clientes)..where((t) => t.id.equals(id))).write(
      ClientesCompanion(
        nome: Value(limpo),
        telefone: Value(tel == null || tel.isEmpty ? null : tel),
      ),
    );
  }

  Stream<Cliente> watchCliente(int id) =>
      (select(clientes)..where((t) => t.id.equals(id))).watchSingle();

  /// Vendas da mais recente para a mais antiga; de um cliente, ou todas.
  Stream<List<VendaResumo>> watchVendas({int? clienteId}) => _vendas(
    '?1 IS NULL OR v.cliente_id = ?1',
    [Variable<int>(clienteId)],
  ).watch().map((linhas) => linhas.map(_lerVenda).toList());

  /// A venda, ou null depois de apagada.
  Stream<VendaResumo?> watchVenda(int id) => _vendas('v.id = ?1', [
    Variable<int>(id),
  ]).watch().map((l) => l.isEmpty ? null : _lerVenda(l.single));

  Selectable<QueryRow> _vendas(String onde, List<Variable> variaveis) =>
      customSelect(
        '''
    SELECT v.id, v.data, v.total, v.observacao, v.cliente_id, c.nome AS cliente,
      COALESCE((SELECT SUM(p.valor) FROM pagamentos p WHERE p.venda_id = v.id), 0) AS pago,
      (SELECT GROUP_CONCAT(i.quantidade || '× ' || i.descricao, ', ')
         FROM itens_venda i WHERE i.venda_id = v.id) AS itens
    FROM vendas v LEFT JOIN clientes c ON c.id = v.cliente_id
    WHERE $onde
    ORDER BY v.data DESC, v.id DESC
    ''',
        variables: variaveis,
        readsFrom: {vendas, clientes, pagamentos, itensVenda},
      );

  VendaResumo _lerVenda(QueryRow l) => VendaResumo(
    id: l.read<int>('id'),
    data: l.read<DateTime>('data'),
    total: l.read<int>('total'),
    pago: l.read<int>('pago'),
    clienteId: l.read<int?>('cliente_id'),
    cliente: l.read<String?>('cliente'),
    observacao: l.read<String?>('observacao'),
    itens: l.read<String?>('itens'),
  );

  Stream<List<ItemVenda>> watchItensDaVenda(int vendaId) =>
      (select(itensVenda)..where((t) => t.vendaId.equals(vendaId))).watch();

  Stream<List<Pagamento>> watchPagamentosDaVenda(int vendaId) =>
      (select(pagamentos)
            ..where((t) => t.vendaId.equals(vendaId))
            ..orderBy([(t) => OrderingTerm(expression: t.data)]))
          .watch();

  /// Apaga a venda com os itens e pagamentos dela (venda lançada por engano).
  Future<void> excluirVenda(int id) =>
      (delete(vendas)..where((t) => t.id.equals(id))).go();

  /// Pagamento de um cliente que deve em várias vendas: quita das mais antigas
  /// para as mais novas. Não aceita receber mais do que o cliente deve.
  Future<void> receberDoCliente({
    required int clienteId,
    required int valor,
    required DateTime data,
    String? forma,
  }) => transaction(() async {
    final doCliente = await _vendas('v.cliente_id = ?1', [
      Variable<int>(clienteId),
    ]).get();
    final abertas = [
      for (final l in doCliente.reversed) // mais antigas primeiro
        if (_lerVenda(l) case final v when v.falta > 0) v,
    ];
    final deve = abertas.fold<int>(0, (s, v) => s + v.falta);
    if (valor <= 0 || valor > deve) {
      throw ArgumentError.value(valor, 'valor', 'entre 1 centavo e $deve');
    }
    var resta = valor;
    for (final v in abertas) {
      if (resta == 0) break;
      final parte = resta < v.falta ? resta : v.falta;
      await into(pagamentos).insert(
        PagamentosCompanion.insert(
          vendaId: v.id,
          data: data,
          valor: parte,
          forma: Value(forma),
        ),
      );
      resta -= parte;
    }
  });

  /// Produtos já comprados, os comprados mais recentemente primeiro.
  Future<List<ProdutoParaVenda>> produtosParaVenda() async {
    final linhas = await customSelect(
      '''
      SELECT p.id, p.nome,
        (SELECT i.preco_por FROM itens_compra i
           JOIN pedidos_compra pc ON pc.id = i.pedido_id
          WHERE i.produto_id = p.id AND pc.status <> 'cancelado'
          ORDER BY pc.data DESC LIMIT 1) AS ultimo_preco,
        (SELECT MAX(pc.data) FROM itens_compra i
           JOIN pedidos_compra pc ON pc.id = i.pedido_id
          WHERE i.produto_id = p.id) AS ultima_compra
      FROM produtos p
      ORDER BY ultima_compra IS NULL, ultima_compra DESC, p.nome COLLATE NOCASE
      ''',
      readsFrom: {produtos, itensCompra, pedidosCompra},
    ).get();
    return [
      for (final l in linhas)
        (
          id: l.read<int>('id'),
          nome: l.read<String>('nome'),
          ultimoPreco: l.read<int?>('ultimo_preco'),
        ),
    ];
  }
}

extension TemVendasDb on AppDatabase {
  /// Já existe alguma venda? (para lembrar da cópia de segurança)
  Stream<bool> watchTemVendas() => customSelect(
    'SELECT EXISTS (SELECT 1 FROM vendas) AS tem',
    readsFrom: {vendas},
  ).watchSingle().map((l) => l.read<bool>('tem'));
}
