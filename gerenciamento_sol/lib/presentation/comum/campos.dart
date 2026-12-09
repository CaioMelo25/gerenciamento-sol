import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';

const textoGrande = TextStyle(fontSize: 18);

/// Formas de pagamento oferecidas (é só anotação: não muda nenhuma conta).
const formasDePagamento = ['Dinheiro', 'PIX', 'Cartão'];

/// Campo de valor em reais, com teclado numérico e letra grande.
class CampoValor extends StatelessWidget {
  const CampoValor({
    super.key,
    required this.controller,
    required this.rotulo,
    this.erro,
    this.ajuda,
    this.autofocus = false,
    this.aoMudar,
  });

  final TextEditingController controller;
  final String rotulo;
  final String? erro;
  final String? ajuda;
  final bool autofocus;
  final ValueChanged<String>? aoMudar;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    onChanged: aoMudar,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: const TextStyle(fontSize: 22),
    decoration: InputDecoration(
      labelText: rotulo,
      prefixText: 'R\$ ',
      hintText: '0,00',
      errorText: erro,
      helperText: ajuda,
      helperMaxLines: 3,
      helperStyle: const TextStyle(fontSize: 15),
      errorStyle: const TextStyle(fontSize: 15),
      errorMaxLines: 3,
      border: const OutlineInputBorder(),
    ),
  );
}

/// Dinheiro / PIX / Cartão. Tocar de novo na escolhida desmarca.
class EscolhaForma extends StatelessWidget {
  const EscolhaForma({
    super.key,
    required this.forma,
    required this.aoEscolher,
  });
  final String? forma;
  final ValueChanged<String?> aoEscolher;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final f in formasDePagamento)
        ChoiceChip(
          label: Text(f, style: const TextStyle(fontSize: 16)),
          selected: forma == f,
          onSelected: (sim) => aoEscolher(sim ? f : null),
        ),
    ],
  );
}

typedef PagamentoRecebido = ({int valor, String? forma});

/// Pergunta quanto foi recebido (já preenchido com tudo o que falta).
Future<PagamentoRecebido?> pedirPagamento(
  BuildContext context, {
  required int maximo,
  required String titulo,
}) => showDialog<PagamentoRecebido>(
  context: context,
  builder: (_) => _DialogoPagamento(maximo: maximo, titulo: titulo),
);

class _DialogoPagamento extends StatefulWidget {
  const _DialogoPagamento({required this.maximo, required this.titulo});
  final int maximo;
  final String titulo;

  @override
  State<_DialogoPagamento> createState() => _DialogoPagamentoState();
}

class _DialogoPagamentoState extends State<_DialogoPagamento> {
  late final _valor = TextEditingController(
    text: reaisSemSimbolo(widget.maximo),
  );
  String? _forma;
  String? _erro;

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  void _confirmar() {
    final v = lerReais(_valor.text);
    if (v == null || v == 0) {
      setState(() => _erro = 'Digite quanto recebeu. Exemplo: 20,00');
    } else if (v > widget.maximo) {
      setState(() => _erro = 'O que falta é só ${reais(widget.maximo)}');
    } else {
      Navigator.pop(context, (valor: v, forma: _forma));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.titulo),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Falta receber ${reais(widget.maximo)}.', style: textoGrande),
          const SizedBox(height: 16),
          CampoValor(controller: _valor, rotulo: 'Quanto recebeu', erro: _erro),
          const SizedBox(height: 16),
          EscolhaForma(
            forma: _forma,
            aoEscolher: (f) => setState(() => _forma = f),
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
        child: const Text('Receber', style: textoGrande),
      ),
    ],
  );
}

/// Pergunta sim/não antes de algo que não dá para desfazer.
Future<bool> confirmar(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String sim,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(texto, style: textoGrande),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(sim),
          ),
        ],
      ),
    ) ??
    false;

/// Botão largo e alto, fácil de acertar.
ButtonStyle get botaoGrande => FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(56),
  textStyle: textoGrande,
);

ButtonStyle get botaoGrandeContorno => OutlinedButton.styleFrom(
  minimumSize: const Size.fromHeight(56),
  textStyle: textoGrande,
);
