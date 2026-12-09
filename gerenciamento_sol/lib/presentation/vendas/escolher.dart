import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/vendas.dart';
import '../../ingestion/deduplicacao.dart';
import '../../providers.dart';
import '../comum/campos.dart';

typedef ClienteEscolhido = ({int id, String nome});

bool _contem(String nome, String busca) =>
    nomeNormalizado(nome).contains(nomeNormalizado(busca));

/// Procura um cliente pelo nome, ou cadastra um novo com o nome digitado.
class EscolherClienteScreen extends ConsumerStatefulWidget {
  const EscolherClienteScreen({super.key});

  @override
  ConsumerState<EscolherClienteScreen> createState() =>
      _EscolherClienteScreenState();
}

class _EscolherClienteScreenState extends ConsumerState<EscolherClienteScreen> {
  final _busca = TextEditingController();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _cadastrar(String nome) async {
    final id = await ref.read(bancoProvider).adicionarCliente(nome);
    if (mounted) Navigator.pop(context, (id: id, nome: nome.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final clientes = ref.watch(saldosClientesProvider).valueOrNull ?? const [];
    final busca = _busca.text.trim();
    final achados =
        [
          for (final c in clientes)
            if (busca.isEmpty || _contem(c.nome, busca)) c,
        ]..sort(
          (a, b) => nomeNormalizado(a.nome).compareTo(nomeNormalizado(b.nome)),
        );
    final mesmoNome = clientes.any(
      (c) => nomeNormalizado(c.nome) == nomeNormalizado(busca),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Escolher cliente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _busca,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            style: textoGrande,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nome do cliente',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (busca.isNotEmpty && !mesmoNome)
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: const Icon(Icons.person_add_alt_1, size: 32),
                title: Text('Cadastrar "$busca"', style: textoGrande),
                onTap: () => _cadastrar(busca),
              ),
            ),
          if (clientes.isEmpty && busca.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Nenhum cliente cadastrado ainda. Digite o nome para cadastrar.',
                style: textoGrande,
              ),
            ),
          for (final c in achados)
            ListTile(
              leading: const Icon(Icons.person_outline, size: 32),
              title: Text(c.nome, style: textoGrande),
              subtitle: c.deve > 0
                  ? Text(
                      'Deve ${reais(c.deve)}',
                      style: TextStyle(
                        fontSize: 16,
                        color: Theme.of(context).colorScheme.error,
                      ),
                    )
                  : null,
              onTap: () =>
                  Navigator.pop(context, (id: c.clienteId, nome: c.nome)),
            ),
        ],
      ),
    );
  }
}

/// Procura um produto já comprado da Natura (ou descreve um à mão) e pergunta
/// quantidade e preço. Devolve o item pronto para a venda.
class EscolherProdutoScreen extends ConsumerStatefulWidget {
  const EscolherProdutoScreen({super.key});

  @override
  ConsumerState<EscolherProdutoScreen> createState() =>
      _EscolherProdutoScreenState();
}

class _EscolherProdutoScreenState extends ConsumerState<EscolherProdutoScreen> {
  final _busca = TextEditingController();
  late final Future<List<ProdutoParaVenda>> _produtos = ref
      .read(bancoProvider)
      .produtosParaVenda();

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _escolher({
    required String nome,
    int? produtoId,
    int? ultimoPreco,
  }) async {
    final item = await showDialog<ItemVendaNovo>(
      context: context,
      builder: (_) => _DialogoItem(
        nome: nome,
        produtoId: produtoId,
        ultimoPreco: ultimoPreco,
      ),
    );
    if (item != null && mounted) Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    final busca = _busca.text.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Escolher produto')),
      body: FutureBuilder(
        future: _produtos,
        builder: (context, snap) {
          final produtos = [
            for (final p in snap.data ?? const <ProdutoParaVenda>[])
              if (busca.isEmpty || _contem(p.nome, busca)) p,
          ];
          final usarDigitado = Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: const Icon(Icons.edit_note, size: 32),
              title: Text('Usar "$busca"', style: textoGrande),
              subtitle: const Text(
                'Para um produto que não está na lista',
                style: TextStyle(fontSize: 16),
              ),
              onTap: () => _escolher(nome: busca),
            ),
          );
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _busca,
                autofocus: true,
                style: textoGrande,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nome do produto',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (busca.isNotEmpty && produtos.isEmpty) usarDigitado,
              if (!snap.hasData)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              for (final p in produtos.take(100))
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: Text(p.nome, style: const TextStyle(fontSize: 17)),
                  subtitle: p.ultimoPreco == null
                      ? null
                      : Text(
                          p.ultimoPreco == 0
                              ? 'Amostra grátis'
                              : 'Você pagou ${reais(p.ultimoPreco!)}',
                          style: const TextStyle(fontSize: 15),
                        ),
                  onTap: () => _escolher(
                    nome: p.nome,
                    produtoId: p.id,
                    ultimoPreco: p.ultimoPreco,
                  ),
                ),
              // com produtos achados, a opção de digitar fica no fim da lista
              if (busca.isNotEmpty && produtos.isNotEmpty) usarDigitado,
            ],
          );
        },
      ),
    );
  }
}

class _DialogoItem extends StatefulWidget {
  const _DialogoItem({required this.nome, this.produtoId, this.ultimoPreco});
  final String nome;
  final int? produtoId;
  final int? ultimoPreco;

  @override
  State<_DialogoItem> createState() => _DialogoItemState();
}

class _DialogoItemState extends State<_DialogoItem> {
  final _preco = TextEditingController();
  int _quantidade = 1;
  String? _erro;

  @override
  void dispose() {
    _preco.dispose();
    super.dispose();
  }

  void _confirmar() {
    final preco = lerReais(_preco.text);
    if (preco == null) {
      setState(() => _erro = 'Digite o preço de cada um. Exemplo: 45,90');
      return;
    }
    Navigator.pop(context, (
      descricao: widget.nome,
      quantidade: _quantidade,
      precoUnitario: preco,
      produtoId: widget.produtoId,
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.nome),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: 'Menos um',
                iconSize: 32,
                onPressed: _quantidade > 1
                    ? () => setState(() => _quantidade--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '$_quantidade',
                  style: const TextStyle(fontSize: 28),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Mais um',
                iconSize: 32,
                onPressed: () => setState(() => _quantidade++),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CampoValor(
            controller: _preco,
            rotulo: 'Preço de cada um',
            autofocus: true,
            erro: _erro,
            ajuda: widget.ultimoPreco == null || widget.ultimoPreco == 0
                ? null
                : 'Você pagou ${reais(widget.ultimoPreco!)} na Natura',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar', style: textoGrande),
      ),
      FilledButton(
        onPressed: _confirmar,
        child: const Text('Adicionar', style: textoGrande),
      ),
    ],
  );
}
