import 'package:drift/drift.dart';

import '../core/datas.dart';
import 'database.dart';
import 'resumo.dart';

/// Um item comprado com o gasto real que coube a ele: o gasto do pedido
/// (total − cashback) rateado pelo valor pago de cada item.
typedef ItemRateado = ({
  ItemCompra item,
  Produto produto,
  Categoria categoria,
  int custo,
});

/// Gasto real do mês com um produto (frete, descontos e cashback rateados).
typedef CompraProduto = ({
  String nome,
  String categoria,
  int cor,
  int quantidade,
  int centavos,
});

/// Lucro estimado de um mês. Só as vendas com todos os produtos escolhidos
/// da lista têm custo conhecido; as outras ficam de fora e são contadas.
class LucroMes {
  const LucroMes({
    required this.vendasComProdutos,
    required this.custo,
    required this.comissoes,
    required this.quantasSemProdutos,
  });

  /// Σ valor das vendas cujos produtos têm custo conhecido.
  final int vendasComProdutos;

  /// O que esses produtos custaram a ela (custo médio de compra).
  final int custo;

  /// Comissão Natura (CONSULTORIA) dos pedidos do mês.
  final int comissoes;

  /// Vendas do mês sem produtos escolhidos (fora da conta).
  final int quantasSemProdutos;

  int get lucro => vendasComProdutos - custo + comissoes;
}

/// Um mês no resumo do ano.
typedef MesDoAno = ({
  int mes,
  int gastei,
  int comissoes,
  int vendi,
  int recebiDeClientes,
});

/// Produto que, pelas contas, ainda está com ela.
typedef ItemEstoque = ({
  int produtoId,
  String nome,
  int comprou,
  int vendeu,
  int custoUnitario,
});

extension RelatoriosDb on AppDatabase {
  JoinedSelectStatement<HasResultSet, dynamic> _itensComPedido() =>
      select(itensCompra).join([
        innerJoin(
          pedidosCompra,
          pedidosCompra.id.equalsExp(itensCompra.pedidoId),
        ),
        innerJoin(produtos, produtos.id.equalsExp(itensCompra.produtoId)),
        innerJoin(categorias, categorias.id.equalsExp(produtos.categoriaId)),
      ]);

  static List<ItemRateado> _ratearPorPedido(
    List<TypedResult> linhas,
    AppDatabase db,
  ) {
    final porPedido = <int, List<TypedResult>>{};
    for (final l in linhas) {
      porPedido.putIfAbsent(l.readTable(db.pedidosCompra).id, () => []).add(l);
    }
    return [
      for (final itens in porPedido.values)
        ...() {
          final pedido = itens.first.readTable(db.pedidosCompra);
          final gasto = (pedido.total ?? 0) - (pedido.cashback ?? 0);
          final partes = ratear(gasto, [
            for (final l in itens)
              l.readTable(db.itensCompra).precoPor *
                  l.readTable(db.itensCompra).quantidade,
          ]);
          return [
            for (final (i, l) in itens.indexed)
              (
                item: l.readTable(db.itensCompra),
                produto: l.readTable(db.produtos),
                categoria: l.readTable(db.categorias),
                custo: partes[i],
              ),
          ];
        }(),
    ];
  }

  /// Itens dos pedidos do mês (cancelados não contam), com o gasto rateado.
  Stream<List<ItemRateado>> watchItensRateadosDoMes(int ano, int mes) {
    final p = periodoDoMes(ano, mes);
    final consulta = _itensComPedido()
      ..where(
        pedidosCompra.data.isBiggerOrEqualValue(p.inicio) &
            pedidosCompra.data.isSmallerThanValue(p.fim) &
            pedidosCompra.status.equalsValue(StatusCompra.cancelado).not(),
      );
    return consulta.watch().map((l) => _ratearPorPedido(l, this));
  }

  /// O que mais pesou nas compras do mês, por produto.
  Stream<List<CompraProduto>> watchComprasDoMes(int ano, int mes) =>
      watchItensRateadosDoMes(ano, mes).map((itens) {
        final porProduto = <int, CompraProduto>{};
        for (final i in itens) {
          final atual = porProduto[i.produto.id];
          porProduto[i.produto.id] = (
            nome: i.produto.nome,
            categoria: i.categoria.nome,
            cor: i.categoria.cor,
            quantidade: (atual?.quantidade ?? 0) + i.item.quantidade,
            centavos: (atual?.centavos ?? 0) + i.custo,
          );
        }
        return porProduto.values.toList()..sort(
          (a, b) => b.centavos != a.centavos
              ? b.centavos.compareTo(a.centavos)
              : a.nome.compareTo(b.nome),
        );
      });

  /// Custo médio de cada produto (gasto real rateado ÷ unidades), de todas as
  /// compras não canceladas.
  Future<Map<int, int>> custosMedios() async {
    final linhas =
        await (_itensComPedido()..where(
              pedidosCompra.status.equalsValue(StatusCompra.cancelado).not(),
            ))
            .get();
    final soma = <int, ({int custo, int qtd})>{};
    for (final i in _ratearPorPedido(linhas, this)) {
      final a = soma[i.produto.id];
      soma[i.produto.id] = (
        custo: (a?.custo ?? 0) + i.custo,
        qtd: (a?.qtd ?? 0) + i.item.quantidade,
      );
    }
    return {
      for (final MapEntry(:key, :value) in soma.entries)
        key: (value.custo / value.qtd).round(),
    };
  }

  Stream<LucroMes> watchLucroMes(int ano, int mes) {
    final p = periodoDoMes(ano, mes);
    return customSelect(
      '''
      SELECT v.id, v.total,
        (SELECT COUNT(*) FROM itens_venda i WHERE i.venda_id = v.id) AS itens,
        (SELECT COUNT(*) FROM itens_venda i
          WHERE i.venda_id = v.id AND i.produto_id IS NULL) AS soltos
      FROM vendas v WHERE v.data >= ?1 AND v.data < ?2
      ''',
      variables: [
        Variable.withDateTime(p.inicio),
        Variable.withDateTime(p.fim),
      ],
      readsFrom: {vendas, itensVenda, itensCompra, pedidosCompra},
    ).watch().asyncMap((linhas) async {
      final custos = await custosMedios();
      final comissoes = (await customSelect(
        '''SELECT COALESCE(SUM(consultoria), 0) AS c FROM pedidos_compra
           WHERE status <> 'cancelado' AND data >= ?1 AND data < ?2''',
        variables: [
          Variable.withDateTime(p.inicio),
          Variable.withDateTime(p.fim),
        ],
      ).getSingle()).read<int>('c');
      var receita = 0, custo = 0, semProdutos = 0;
      for (final v in linhas) {
        final id = v.read<int>('id');
        final itens = v.read<int>('itens');
        final soltos = v.read<int>('soltos');
        final daVenda = itens == 0 || soltos > 0
            ? null
            : await (select(
                itensVenda,
              )..where((t) => t.vendaId.equals(id))).get();
        if (daVenda == null ||
            daVenda.any((i) => !custos.containsKey(i.produtoId))) {
          semProdutos++;
          continue;
        }
        receita += v.read<int>('total');
        for (final i in daVenda) {
          custo += i.quantidade * custos[i.produtoId]!;
        }
      }
      return LucroMes(
        vendasComProdutos: receita,
        custo: custo,
        comissoes: comissoes,
        quantasSemProdutos: semProdutos,
      );
    });
  }

  /// Gastei, comissões, vendi e recebi de cada mês do ano (meses sem nada
  /// também aparecem, zerados).
  Stream<List<MesDoAno>> watchAno(int ano) {
    // data é guardada em segundos (UTC); − 3 h = horário de Brasília
    const mesBr =
        "CAST(strftime('%m', data - 10800, 'unixepoch') AS INTEGER) AS mes";
    const noAno = 'data >= ?1 AND data < ?2';
    return customSelect(
      '''
      SELECT 'g' AS tipo, $mesBr, SUM(COALESCE(total, 0) - COALESCE(cashback, 0)) AS v
        FROM pedidos_compra WHERE status <> 'cancelado' AND $noAno GROUP BY 2
      UNION ALL
      SELECT 'c', $mesBr, SUM(COALESCE(consultoria, 0))
        FROM pedidos_compra WHERE status <> 'cancelado' AND $noAno GROUP BY 2
      UNION ALL
      SELECT 'v', $mesBr, SUM(total) FROM vendas WHERE $noAno GROUP BY 2
      UNION ALL
      SELECT 'r', $mesBr, SUM(valor) FROM pagamentos WHERE $noAno GROUP BY 2
      ''',
      variables: [
        Variable.withDateTime(inicioDoMes(ano, 1)),
        Variable.withDateTime(inicioDoMes(ano + 1, 1)),
      ],
      readsFrom: {pedidosCompra, vendas, pagamentos},
    ).watch().map((linhas) {
      final valores = <(String, int), int>{
        for (final l in linhas)
          (l.read<String>('tipo'), l.read<int>('mes')): l.read<int>('v'),
      };
      return [
        for (var m = 1; m <= 12; m++)
          (
            mes: m,
            gastei: valores[('g', m)] ?? 0,
            comissoes: valores[('c', m)] ?? 0,
            vendi: valores[('v', m)] ?? 0,
            recebiDeClientes: valores[('r', m)] ?? 0,
          ),
      ];
    });
  }

  /// Produtos comprados (não amostras grátis) que ainda não foram vendidos,
  /// pelas vendas em que ela escolheu os produtos. Comprados por último primeiro.
  Stream<List<ItemEstoque>> watchEstoque() =>
      customSelect(
        '''
    SELECT p.id, p.nome,
      (SELECT COALESCE(SUM(i.quantidade), 0) FROM itens_compra i
         JOIN pedidos_compra pc ON pc.id = i.pedido_id
        WHERE i.produto_id = p.id AND pc.status <> 'cancelado') AS comprou,
      (SELECT COALESCE(SUM(iv.quantidade), 0) FROM itens_venda iv
        WHERE iv.produto_id = p.id) AS vendeu,
      (SELECT MAX(pc.data) FROM itens_compra i
         JOIN pedidos_compra pc ON pc.id = i.pedido_id
        WHERE i.produto_id = p.id) AS ultima
    FROM produtos p
    ORDER BY ultima DESC, p.nome COLLATE NOCASE
    ''',
        readsFrom: {produtos, itensCompra, pedidosCompra, itensVenda},
      ).watch().asyncMap((linhas) async {
        final custos = await custosMedios();
        return [
          for (final l in linhas)
            if (l.read<int>('comprou') > l.read<int>('vendeu') &&
                (custos[l.read<int>('id')] ?? 0) > 0)
              (
                produtoId: l.read<int>('id'),
                nome: l.read<String>('nome'),
                comprou: l.read<int>('comprou'),
                vendeu: l.read<int>('vendeu'),
                custoUnitario: custos[l.read<int>('id')]!,
              ),
        ];
      });
}
