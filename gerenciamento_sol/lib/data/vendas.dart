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
