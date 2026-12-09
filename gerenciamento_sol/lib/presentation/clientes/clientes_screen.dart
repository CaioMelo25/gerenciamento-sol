import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/database.dart';
import '../../data/vendas.dart';
import '../../providers.dart';
import '../comum/campos.dart';
import '../vendas/nova_venda_screen.dart';
import '../vendas/vendas_screen.dart';

/// Clientes, quem deve mais primeiro, e o total a receber.
class ClientesScreen extends ConsumerWidget {
  const ClientesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saldos = ref.watch(saldosClientesProvider);
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Clientes e fiado')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'novo-cliente',
        onPressed: () => editarCliente(context, ref),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Cadastrar cliente', style: TextStyle(fontSize: 18)),
      ),
      body: saldos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (lista) {
          final aReceber = lista.fold<int>(
            0,
            (s, c) => s + (c.deve > 0 ? c.deve : 0),
          );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                color: aReceber > 0
                    ? cores.errorContainer
                    : cores.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Falta receber de todos', style: textoGrande),
                      Text(
                        reais(aReceber),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              if (lista.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum cliente ainda. Eles aparecem aqui quando você '
                    'cadastra um ou escolhe um numa venda.',
                    style: textoGrande,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final c in lista) _TileCliente(c),
            ],
          );
        },
      ),
    );
  }
}

class _TileCliente extends StatelessWidget {
  const _TileCliente(this.saldo);
  final SaldoCliente saldo;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const Icon(Icons.person_outline, size: 32),
        title: Text(saldo.nome, style: textoGrande),
        subtitle: Text(
          saldo.deve > 0 ? 'Deve ${reais(saldo.deve)}' : 'Não deve nada',
          style: TextStyle(
            fontSize: 16,
            color: saldo.deve > 0 ? cores.error : null,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ClienteScreen(clienteId: saldo.clienteId),
          ),
        ),
      ),
    );
  }
}

/// Cadastra (sem `cliente`) ou corrige nome e telefone de um cliente.
Future<void> editarCliente(
  BuildContext context,
  WidgetRef ref, {
  Cliente? cliente,
}) async {
  final nome = TextEditingController(text: cliente?.nome);
  final telefone = TextEditingController(text: cliente?.telefone);
  final salvar = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(cliente == null ? 'Cadastrar cliente' : 'Corrigir cliente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nome,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: textoGrande,
            decoration: const InputDecoration(labelText: 'Nome'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: telefone,
            keyboardType: TextInputType.phone,
            style: textoGrande,
            decoration: const InputDecoration(labelText: 'Telefone (opcional)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar', style: textoGrande),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Salvar', style: textoGrande),
        ),
      ],
    ),
  );
  // Sem dispose: o diálogo ainda usa os campos durante a animação de fechar.
  final (n, t) = (nome.text.trim(), telefone.text.trim());
  if (salvar != true || n.isEmpty) return;
  final db = ref.read(bancoProvider);
  if (cliente == null) {
    await db.adicionarCliente(n, telefone: t.isEmpty ? null : t);
  } else {
    await db.editarCliente(cliente.id, nome: n, telefone: t);
  }
}

/// Um cliente: quanto deve, receber com um toque, vender, e as vendas dele.
class ClienteScreen extends ConsumerWidget {
  const ClienteScreen({super.key, required this.clienteId});
  final int clienteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cliente = ref.watch(clienteProvider(clienteId)).valueOrNull;
    final vendas = ref.watch(vendasProvider(clienteId)).valueOrNull;
    if (cliente == null || vendas == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final deve = vendas.fold<int>(0, (s, v) => s + v.falta);
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(cliente.nome),
        actions: [
          IconButton(
            tooltip: 'Corrigir nome ou telefone',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => editarCliente(context, ref, cliente: cliente),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (cliente.telefone != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.phone_outlined),
                  const SizedBox(width: 8),
                  SelectableText(cliente.telefone!, style: textoGrande),
                ],
              ),
            ),
          Card(
            color: deve > 0
                ? cores.errorContainer
                : cores.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deve > 0 ? 'Está devendo' : 'Não deve nada',
                    style: textoGrande,
                  ),
                  if (deve > 0)
                    Text(
                      reais(deve),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (deve > 0) ...[
            FilledButton.icon(
              style: botaoGrande,
              onPressed: () => _receber(context, ref, deve),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Recebi um pagamento'),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            style: botaoGrandeContorno,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => NovaVendaScreen(
                  cliente: (id: cliente.id, nome: cliente.nome),
                ),
              ),
            ),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text('Nova venda para ${cliente.nome}'),
          ),
          const SizedBox(height: 24),
          Text('Compras', style: Theme.of(context).textTheme.titleMedium),
          if (vendas.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Nenhuma compra ainda.', style: textoGrande),
            ),
          for (final v in vendas) TileVenda(v, mostrarCliente: false),
        ],
      ),
    );
  }

  Future<void> _receber(BuildContext context, WidgetRef ref, int deve) async {
    final pg = await pedirPagamento(
      context,
      maximo: deve,
      titulo: 'Recebi um pagamento',
    );
    if (pg == null) return;
    await ref
        .read(bancoProvider)
        .receberDoCliente(
          clienteId: clienteId,
          valor: pg.valor,
          data: DateTime.now(),
          forma: pg.forma,
        );
    if (!context.mounted) return;
    final resta = deve - pg.valor;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resta == 0
              ? 'Recebido ${reais(pg.valor)}. Não deve mais nada.'
              : 'Recebido ${reais(pg.valor)}. Ainda deve ${reais(resta)}.',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
