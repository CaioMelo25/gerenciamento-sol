import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/database.dart';
import '../../ingestion/sincronizador.dart';
import '../../providers.dart';
import 'adicionar_conta_screen.dart';

/// Contas de Gmail de onde vêm os pedidos, e o botão de buscar.
class ContasScreen extends ConsumerWidget {
  const ContasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contas = ref.watch(contasProvider);
    final busca = ref.watch(buscaPedidosProvider);
    final grande = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Contas de e-mail')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AdicionarContaScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar conta', style: TextStyle(fontSize: 18)),
      ),
      body: contas.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro ao ler as contas: $e')),
        data: (lista) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            if (lista.isNotEmpty)
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: const TextStyle(fontSize: 18),
                ),
                onPressed: busca.buscando
                    ? null
                    : () => ref.read(buscaPedidosProvider.notifier).buscar(),
                icon: busca.buscando
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync),
                label: Text(
                  busca.buscando
                      ? 'Buscando pedidos...'
                      : 'Buscar pedidos agora',
                ),
              ),
            if (busca.ultima != null) ...[
              const SizedBox(height: 12),
              _ResultadoDaBusca(busca.ultima!),
            ],
            const SizedBox(height: 16),
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhuma conta ainda.\n\nToque em "Adicionar conta" e use o '
                  'e-mail onde chegam os pedidos da Natura.',
                  style: grande,
                  textAlign: TextAlign.center,
                ),
              ),
            for (final conta in lista) _CartaoConta(conta),
          ],
        ),
      ),
    );
  }
}

class _CartaoConta extends ConsumerWidget {
  const _CartaoConta(this.conta);
  final ContaEmail conta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semSenha =
        ref
            .watch(contasSemSenhaProvider)
            .valueOrNull
            ?.contains(conta.endereco) ??
        false;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // tocar: digitar a senha de app de novo (faltando ou trocada no Google)
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AdicionarContaScreen(endereco: conta.endereco),
          ),
        ),
        leading: const Icon(Icons.mail_outline, size: 32),
        title: Text(
          emailQuebravel(conta.endereco),
          style: const TextStyle(fontSize: 18),
        ),
        subtitle: Text(
          semSenha
              ? 'Falta a senha de app: toque aqui para digitar'
              : conta.ultimaSync == null
              ? 'Ainda não buscou pedidos'
              : 'Última busca: ${dataEHora(conta.ultimaSync!)}',
          style: TextStyle(
            fontSize: 16,
            color: semSenha ? Theme.of(context).colorScheme.error : null,
          ),
        ),
        trailing: IconButton(
          tooltip: 'Remover conta',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _remover(context, ref),
        ),
      ),
    );
  }

  Future<void> _remover(BuildContext context, WidgetRef ref) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover conta?'),
        content: Text(
          'O app vai parar de buscar pedidos em ${conta.endereco}. '
          'As compras que já foram importadas continuam.',
          style: const TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmou == true) {
      await ref.read(sincronizadorProvider).removerConta(conta);
    }
  }
}

class _ResultadoDaBusca extends StatelessWidget {
  const _ResultadoDaBusca(this.resultados);
  final List<ResultadoConta> resultados;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      color: cores.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resultado da busca',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            // mesma ordem da lista de contas, logo abaixo
            for (final r in [
              ...resultados,
            ]..sort((a, b) => a.endereco.compareTo(b.endereco)))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${emailQuebravel(r.endereco)}: ${_texto(r)}',
                  style: TextStyle(
                    fontSize: 16,
                    color: r.ok ? null : cores.error,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _texto(ResultadoConta r) {
    if (!r.ok) return r.falha!;
    final partes = [
      switch (r.novos) {
        0 => 'nenhum pedido novo',
        1 => '1 pedido novo',
        final n => '$n pedidos novos',
      },
      if (r.erros > 0) '${r.erros} e-mail(s) que não consegui ler',
    ];
    return partes.join(', ');
  }
}
