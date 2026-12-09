import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/vendas.dart';
import '../../providers.dart';
import '../comum/campos.dart';
import 'escolher.dart';

enum ComoPagou { tudo, parte, fiado }

/// Venda rápida: o valor, quem comprou e se pagou. Produtos são opcionais.
class NovaVendaScreen extends ConsumerStatefulWidget {
  const NovaVendaScreen({super.key, this.cliente});

  /// Já vem escolhido quando a venda começa na tela do cliente.
  final ClienteEscolhido? cliente;

  @override
  ConsumerState<NovaVendaScreen> createState() => _NovaVendaScreenState();
}

class _NovaVendaScreenState extends ConsumerState<NovaVendaScreen> {
  final _total = TextEditingController();
  final _pagoAgora = TextEditingController();
  final _anotacao = TextEditingController();
  late ClienteEscolhido? _cliente = widget.cliente;
  ComoPagou _como = ComoPagou.tudo;
  String? _forma;

  /// null = agora.
  DateTime? _data;
  final _itens = <ItemVendaNovo>[];

  /// Ela digitou o total: a soma dos produtos não o sobrescreve mais.
  bool _totalDigitado = false;
  bool _salvando = false;
  String? _erroTotal;
  String? _erroPago;
  String? _erroCliente;

  @override
  void dispose() {
    _total.dispose();
    _pagoAgora.dispose();
    _anotacao.dispose();
    super.dispose();
  }

  int get _somaDosItens =>
      _itens.fold(0, (s, i) => s + i.quantidade * i.precoUnitario);

  void _itensMudaram() {
    if (!_totalDigitado) {
      _total.text = _itens.isEmpty ? '' : reaisSemSimbolo(_somaDosItens);
    }
    setState(() => _erroTotal = null);
  }

  Future<void> _adicionarItem() async {
    final item = await Navigator.of(context).push<ItemVendaNovo>(
      MaterialPageRoute(builder: (_) => const EscolherProdutoScreen()),
    );
    if (item == null) return;
    _itens.add(item);
    _itensMudaram();
  }

  Future<void> _escolherCliente() async {
    final c = await Navigator.of(context).push<ClienteEscolhido>(
      MaterialPageRoute(builder: (_) => const EscolherClienteScreen()),
    );
    if (c != null) {
      setState(() {
        _cliente = c;
        _erroCliente = null;
      });
    }
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final dia = await showDatePicker(
      context: context,
      initialDate: _data ?? hoje,
      firstDate: DateTime(2024),
      lastDate: hoje,
    );
    if (dia == null) return;
    final ehHoje =
        dia.year == hoje.year && dia.month == hoje.month && dia.day == hoje.day;
    // Meio-dia: longe da virada do dia em qualquer fuso.
    setState(() => _data = ehHoje ? null : dia.add(const Duration(hours: 12)));
  }

  Future<void> _salvar() async {
    final total = lerReais(_total.text);
    final pagoParte = lerReais(_pagoAgora.text);
    setState(() {
      _erroTotal = (total == null || total == 0)
          ? 'Digite o valor da venda. Exemplo: 89,90'
          : null;
      _erroPago = null;
      _erroCliente = null;
      if (_erroTotal != null) return;
      if (_como == ComoPagou.parte &&
          (pagoParte == null || pagoParte == 0 || pagoParte >= total!)) {
        _erroPago = pagoParte != null && pagoParte >= total!
            ? 'Tem que ser menos que ${reais(total)}. Se pagou tudo, escolha "Pagou tudo".'
            : 'Digite quanto pagou agora.';
      }
      if (_como != ComoPagou.tudo && _cliente == null) {
        _erroCliente =
            'Escolha o cliente: assim o app sabe quem ficou devendo.';
      }
    });
    if (_erroTotal != null || _erroPago != null || _erroCliente != null) return;

    final pago = switch (_como) {
      ComoPagou.tudo => total!,
      ComoPagou.parte => pagoParte!,
      ComoPagou.fiado => 0,
    };
    setState(() => _salvando = true);
    final anotacao = _anotacao.text.trim();
    await ref
        .read(bancoProvider)
        .registrarVenda(
          clienteId: _cliente?.id,
          data: _data ?? DateTime.now(),
          total: total!,
          pagoAgora: pago,
          formaPagamento: pago > 0 ? _forma : null,
          observacao: anotacao.isEmpty ? null : anotacao,
          itens: _itens,
        );
    if (!mounted) return;
    final falta = total - pago;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          falta == 0
              ? 'Venda de ${reais(total)} salva.'
              : 'Venda salva. ${_cliente!.nome} ficou devendo ${reais(falta)}.',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final titulo = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Nova venda')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          CampoValor(
            controller: _total,
            rotulo: 'Valor da venda',
            autofocus: widget.cliente == null,
            erro: _erroTotal,
            ajuda: _itens.isNotEmpty && lerReais(_total.text) != _somaDosItens
                ? 'A soma dos produtos dá ${reais(_somaDosItens)}'
                : null,
            aoMudar: (t) => setState(() {
              _totalDigitado = t.trim().isNotEmpty;
              _erroTotal = null;
            }),
          ),
          const SizedBox(height: 24),
          Text('Cliente', style: titulo),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            shape: _erroCliente == null
                ? null
                : RoundedRectangleBorder(
                    side: BorderSide(color: cores.error, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              leading: const Icon(Icons.person_outline, size: 32),
              title: Text(
                _cliente?.nome ?? 'Escolher cliente',
                style: textoGrande,
              ),
              subtitle: _cliente == null
                  ? const Text(
                      'Opcional se pagou tudo',
                      style: TextStyle(fontSize: 15),
                    )
                  : null,
              trailing: _cliente == null
                  ? const Icon(Icons.chevron_right)
                  : IconButton(
                      tooltip: 'Tirar cliente',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _cliente = null),
                    ),
              onTap: _escolherCliente,
            ),
          ),
          if (_erroCliente != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Text(
                _erroCliente!,
                style: TextStyle(color: cores.error, fontSize: 15),
              ),
            ),
          const SizedBox(height: 24),
          Text('Pagamento', style: titulo),
          const SizedBox(height: 8),
          SegmentedButton<ComoPagou>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontSize: 16),
            ),
            segments: const [
              ButtonSegment(value: ComoPagou.tudo, label: Text('Pagou tudo')),
              ButtonSegment(value: ComoPagou.parte, label: Text('Pagou parte')),
              ButtonSegment(value: ComoPagou.fiado, label: Text('Fiado')),
            ],
            selected: {_como},
            onSelectionChanged: (s) => setState(() {
              _como = s.first;
              _erroPago = null;
              _erroCliente = null;
            }),
          ),
          if (_como == ComoPagou.parte) ...[
            const SizedBox(height: 16),
            CampoValor(
              controller: _pagoAgora,
              rotulo: 'Quanto pagou agora',
              erro: _erroPago,
            ),
          ],
          if (_como != ComoPagou.fiado) ...[
            const SizedBox(height: 12),
            EscolhaForma(
              forma: _forma,
              aoEscolher: (f) => setState(() => _forma = f),
            ),
          ],
          if (_como != ComoPagou.tudo) _AvisoFiado(_cliente, _como),
          const SizedBox(height: 24),
          Text('Produtos (opcional)', style: titulo),
          for (final (i, item) in _itens.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.descricao, style: const TextStyle(fontSize: 17)),
              subtitle: Text(
                '${item.quantidade} × ${reais(item.precoUnitario)}',
                style: const TextStyle(fontSize: 16),
              ),
              trailing: IconButton(
                tooltip: 'Tirar produto',
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  _itens.removeAt(i);
                  _itensMudaram();
                },
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: botaoGrandeContorno,
            onPressed: _adicionarItem,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar produto'),
          ),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event, size: 28),
            title: Text(
              _data == null ? 'Hoje' : dataCurta(_data!),
              style: textoGrande,
            ),
            trailing: TextButton(
              onPressed: _escolherData,
              child: const Text('Mudar data', style: TextStyle(fontSize: 16)),
            ),
          ),
          TextField(
            controller: _anotacao,
            style: textoGrande,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Anotação (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            style: botaoGrande,
            onPressed: _salvando ? null : _salvar,
            icon: const Icon(Icons.check),
            label: const Text('Salvar venda'),
          ),
        ],
      ),
    );
  }
}

class _AvisoFiado extends StatelessWidget {
  const _AvisoFiado(this.cliente, this.como);
  final ClienteEscolhido? cliente;
  final ComoPagou como;

  @override
  Widget build(BuildContext context) {
    final quem = cliente?.nome ?? 'O cliente';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        como == ComoPagou.fiado
            ? '$quem fica devendo o valor todo.'
            : '$quem fica devendo o resto.',
        style: const TextStyle(fontSize: 16),
      ),
    );
  }
}
