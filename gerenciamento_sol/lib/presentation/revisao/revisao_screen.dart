import 'package:enough_mail/mime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/compras.dart';
import '../../data/revisao.dart';
import '../../ingestion/html_texto.dart';
import '../../ingestion/importador.dart';
import '../../providers.dart';
import '../comum/campos.dart';

/// Avisos do parser em palavras simples.
String avisoParaLer(String aviso) => switch (aviso) {
  'pago com cashback, mas o e-mail não informa o valor usado' =>
    'O e-mail não diz quanto de cashback foi usado.',
  'total não fecha com itens − desconto + frete' =>
    'O total do e-mail não bate com a soma dos produtos.',
  'soma dos itens difere do subtotal' =>
    'A soma dos produtos não bate com o subtotal.',
  'nenhum item encontrado' => 'Não consegui ler os produtos deste e-mail.',
  'valor de uma linha difere de preço × quantidade' =>
    'Algum produto tem valor diferente de preço × quantidade.',
  'linha de item não reconhecida' => 'Uma linha de produto não foi entendida.',
  _ => aviso,
};

bool _faltaCashback(String avisos) => avisos.contains('cashback');

/// Lista dos pedidos cujas contas não fecharam.
class RevisaoScreen extends ConsumerWidget {
  const RevisaoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pedidos = ref.watch(pedidosParaRevisarProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pedidos para revisar')),
      body: pedidos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (lista) => lista.isEmpty
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Nenhum pedido para revisar.',
                    style: TextStyle(fontSize: 20),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final p in lista)
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          'Pedido de ${dataCurta(p.data)}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        subtitle: Text(
                          [
                            if (p.total != null) 'Total ${reais(p.total!)}',
                            avisoParaLer(p.avisos.split('\n').first),
                          ].join('\n'),
                          style: const TextStyle(fontSize: 16),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => RevisarPedidoScreen(pedidoId: p.id),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Um pedido: o que não fechou, os números, os produtos e o e-mail original.
class RevisarPedidoScreen extends ConsumerStatefulWidget {
  const RevisarPedidoScreen({super.key, required this.pedidoId});
  final int pedidoId;

  @override
  ConsumerState<RevisarPedidoScreen> createState() =>
      _RevisarPedidoScreenState();
}

class _RevisarPedidoScreenState extends ConsumerState<RevisarPedidoScreen> {
  late final Future<PedidoParaRevisar> _pedido = ref
      .read(bancoProvider)
      .pedidoParaRevisar(widget.pedidoId);
  final _cashback = TextEditingController();
  String? _erroCashback;

  @override
  void dispose() {
    _cashback.dispose();
    super.dispose();
  }

  Future<void> _conferir() async {
    final cashback = lerReais(_cashback.text);
    if (_cashback.text.trim().isNotEmpty && cashback == null) {
      setState(() => _erroCashback = 'Valor inválido. Exemplo: 21,67');
      return;
    }
    final total = (await _pedido).pedido.total;
    if (cashback != null && total != null && cashback > total) {
      setState(
        () => _erroCashback =
            'O cashback não pode passar do total (${reais(total)}).',
      );
      return;
    }
    await ref
        .read(bancoProvider)
        .conferirPedido(widget.pedidoId, cashback: cashback);
    _voltar('Pedido conferido.');
  }

  Future<void> _cancelar() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pedido cancelado?'),
        content: const Text(
          'Ele sai das contas de gastos. Use só se a Natura cancelou este pedido.',
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Foi cancelado'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    await ref.read(bancoProvider).marcarPedidoCancelado(widget.pedidoId);
    _voltar('Pedido marcado como cancelado.');
  }

  void _voltar(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const texto = TextStyle(fontSize: 18);
    return Scaffold(
      appBar: AppBar(title: const Text('Revisar pedido')),
      body: FutureBuilder(
        future: _pedido,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Erro: ${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (:pedido, :itens, :nomesDosItens) = snap.data!;
          final cores = Theme.of(context).colorScheme;
          String valor(int? v) => v == null ? '—' : reais(v);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Pedido de ${dataCurta(pedido.data)}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Card(
                color: cores.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final a in pedido.avisos.split('\n'))
                        if (a.isNotEmpty)
                          Text('• ${avisoParaLer(a)}', style: texto),
                    ],
                  ),
                ),
              ),
              if (_faltaCashback(pedido.avisos)) ...[
                const SizedBox(height: 16),
                CampoValor(
                  controller: _cashback,
                  rotulo: 'Cashback usado neste pedido',
                  ajuda:
                      'Veja no app da Natura: Meus pedidos > pedido de '
                      '${dataCurta(pedido.data)}. Depois toque em "Está certo".',
                  erro: _erroCashback,
                ),
                if (pedido.total != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _cashback.text = reaisSemSimbolo(pedido.total!);
                        _erroCashback = null;
                      }),
                      child: Text(
                        'Foi tudo com cashback (${reais(pedido.total!)})',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              for (final (rotulo, v) in [
                ('Subtotal', valor(pedido.subtotal)),
                ('Desconto', valor(pedido.desconto)),
                ('Frete', valor(pedido.frete)),
                ('Cashback usado', valor(pedido.cashback)),
                ('Total do e-mail', valor(pedido.total)),
                ('Pagamento', pedido.formaPagamento ?? '—'),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(rotulo, style: texto)),
                      Text(
                        v,
                        style: texto.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              const Divider(height: 32),
              Text('Produtos', style: Theme.of(context).textTheme.titleMedium),
              for (var i = 0; i < itens.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    nomesDosItens[i],
                    style: const TextStyle(fontSize: 16),
                  ),
                  subtitle: Text(
                    '${itens[i].quantidade} × ${reais(itens[i].precoPor)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  trailing: Text(reais(itens[i].valor), style: texto),
                ),
              _EmailOriginal(pedidoId: widget.pedidoId),
              const Divider(height: 32),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: texto,
                ),
                onPressed: _conferir,
                child: const Text('Está certo'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: texto,
                ),
                onPressed: _cancelar,
                child: const Text('Este pedido foi cancelado'),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// O texto do e-mail original, aberto só quando ela pede.
class _EmailOriginal extends ConsumerWidget {
  const _EmailOriginal({required this.pedidoId});
  final int pedidoId;

  Future<String> _carregar(WidgetRef ref) async {
    final email = await ref.read(bancoProvider).emailDoPedido(pedidoId);
    if (email == null) return 'O e-mail original não está guardado.';
    final mime = MimeMessage.parseFromData(
      Importador.descompactar(email.conteudoGzip),
    );
    final html = mime.decodeTextHtmlPart();
    return html == null
        ? (mime.decodeTextPlainPart() ?? '')
        : textosDoHtml(html).join('\n');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text('Ver o e-mail', style: TextStyle(fontSize: 18)),
      children: [
        FutureBuilder(
          future: _carregar(ref),
          builder: (context, snap) => snap.hasData
              ? SelectableText(snap.data!, style: const TextStyle(fontSize: 15))
              : const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
        ),
      ],
    );
  }
}
