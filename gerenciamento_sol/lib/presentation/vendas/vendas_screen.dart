import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/vendas.dart';
import '../../providers.dart';
import '../comum/campos.dart';
import 'nova_venda_screen.dart';

/// Todas as vendas, da mais recente para a mais antiga, separadas por mês.
class VendasScreen extends ConsumerWidget {
  const VendasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendas = ref.watch(vendasProvider(null));
    return Scaffold(
      appBar: AppBar(title: const Text('Vendas')),
      floatingActionButton: const BotaoNovaVenda(),
      body: vendas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (lista) => lista.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhuma venda ainda.\n\nToque em "Nova venda" para anotar a primeira.',
                    style: TextStyle(fontSize: 20),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                children: [
                  for (final (i, v) in lista.indexed) ...[
                    if (i == 0 || !_mesmoMes(lista[i - 1].data, v.data))
                      _CabecalhoMes(v.data, lista),
                    TileVenda(v),
                  ],
                ],
              ),
      ),
    );
  }

  static bool _mesmoMes(DateTime a, DateTime b) {
    final (x, y) = (a.toLocal(), b.toLocal());
    return x.year == y.year && x.month == y.month;
  }
}

class _CabecalhoMes extends StatelessWidget {
  const _CabecalhoMes(this.data, this.todas);
  final DateTime data;
  final List<VendaResumo> todas;

  @override
  Widget build(BuildContext context) {
    final doMes = todas.where((v) => VendasScreen._mesmoMes(v.data, data));
    final soma = doMes.fold<int>(0, (s, v) => s + v.total);
    final mes = toBeginningOfSentenceCase(
      DateFormat("MMMM 'de' yyyy", 'pt_BR').format(data.toLocal()),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(mes, style: Theme.of(context).textTheme.titleMedium),
          ),
          Text('Vendeu ${reais(soma)}', style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

/// Uma venda numa lista: quem, quando, quanto e se falta receber.
class TileVenda extends StatelessWidget {
  const TileVenda(this.venda, {super.key, this.mostrarCliente = true});
  final VendaResumo venda;
  final bool mostrarCliente;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final v = venda;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        title: Text(
          mostrarCliente
              ? (v.cliente ?? 'Venda sem cliente')
              : dataCurta(v.data),
          style: textoGrande,
        ),
        subtitle: Text(
          [
            if (mostrarCliente) dataCurta(v.data),
            // Sem produtos (venda rápida ou da agenda): mostra a anotação.
            ?v.itens ?? v.observacao,
          ].join(' · '),
          style: const TextStyle(fontSize: 15),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(reais(v.total), style: textoGrande),
            if (v.falta > 0)
              Text(
                'falta ${reais(v.falta)}',
                style: TextStyle(fontSize: 15, color: cores.error),
              ),
          ],
        ),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => VendaScreen(vendaId: v.id))),
      ),
    );
  }
}

class BotaoNovaVenda extends StatelessWidget {
  const BotaoNovaVenda({super.key});

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: 'nova-venda',
    onPressed: () => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const NovaVendaScreen())),
    icon: const Icon(Icons.add_shopping_cart),
    label: const Text('Nova venda', style: TextStyle(fontSize: 18)),
  );
}

/// Uma venda: produtos, pagamentos, quanto falta; receber ou apagar.
class VendaScreen extends ConsumerWidget {
  const VendaScreen({super.key, required this.vendaId});
  final int vendaId;

  Future<void> _receber(
    BuildContext context,
    WidgetRef ref,
    VendaResumo v,
  ) async {
    final pg = await pedirPagamento(
      context,
      maximo: v.falta,
      titulo: 'Recebi um pagamento',
    );
    if (pg == null) return;
    await ref
        .read(bancoProvider)
        .registrarPagamento(
          vendaId: v.id,
          valor: pg.valor,
          data: DateTime.now(),
          forma: pg.forma,
        );
  }

  Future<void> _apagar(BuildContext context, WidgetRef ref) async {
    final sim = await confirmar(
      context,
      titulo: 'Apagar esta venda?',
      texto:
          'A venda e os pagamentos dela saem das contas. Use só se foi anotada por engano.',
      sim: 'Apagar',
    );
    if (!sim || !context.mounted) return;
    final db = ref.read(bancoProvider);
    Navigator.of(context).pop();
    await db.excluirVenda(vendaId);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venda = ref.watch(vendaProvider(vendaId));
    final itens = ref.watch(itensDaVendaProvider(vendaId)).valueOrNull ?? [];
    final pagamentos =
        ref.watch(pagamentosDaVendaProvider(vendaId)).valueOrNull ?? [];
    final cores = Theme.of(context).colorScheme;
    final titulo = Theme.of(context).textTheme.titleMedium;

    Widget linha(String rotulo, String valor, {Color? cor}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: textoGrande)),
          Text(
            valor,
            style: textoGrande.copyWith(
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Venda')),
      body: switch (venda) {
        AsyncError(:final error) => Center(child: Text('Erro: $error')),
        AsyncData(value: null) => const Center(
          child: Text('Esta venda foi apagada.', style: textoGrande),
        ),
        AsyncData(value: final v?) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              v.cliente ?? 'Venda sem cliente',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(dataCurta(v.data), style: textoGrande),
            const SizedBox(height: 16),
            linha('Valor da venda', reais(v.total)),
            linha('Já recebeu', reais(v.pago)),
            linha(
              'Falta receber',
              reais(v.falta),
              cor: v.falta > 0 ? cores.error : null,
            ),
            if (v.observacao != null) ...[
              const SizedBox(height: 12),
              Text('Anotação: ${v.observacao}', style: textoGrande),
            ],
            if (v.falta > 0) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                style: botaoGrande,
                onPressed: () => _receber(context, ref, v),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Recebi um pagamento'),
              ),
            ],
            if (itens.isNotEmpty) ...[
              const Divider(height: 32),
              Text('Produtos', style: titulo),
              for (final i in itens)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    i.descricao,
                    style: const TextStyle(fontSize: 17),
                  ),
                  subtitle: Text(
                    '${i.quantidade} × ${reais(i.precoUnitario)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: Text(
                    reais(i.quantidade * i.precoUnitario),
                    style: textoGrande,
                  ),
                ),
            ],
            const Divider(height: 32),
            Text('Pagamentos', style: titulo),
            if (pagamentos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Nenhum pagamento ainda.', style: textoGrande),
              ),
            for (final p in pagamentos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(dataCurta(p.data), style: textoGrande),
                subtitle: p.forma == null
                    ? null
                    : Text(p.forma!, style: const TextStyle(fontSize: 16)),
                trailing: Text(reais(p.valor), style: textoGrande),
              ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              style: botaoGrandeContorno.copyWith(
                foregroundColor: WidgetStatePropertyAll(cores.error),
              ),
              onPressed: () => _apagar(context, ref),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Apagar esta venda'),
            ),
          ],
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
