import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/backup.dart';
import '../../data/emana_pay.dart';
import '../../ingestion/relatorio_emana_pay.dart';
import '../../providers.dart';
import '../comum/campos.dart';
import '../contas/contas_screen.dart';

/// Configurações: contas de e-mail, cópia de segurança e a versão do app.
class AjustesScreen extends ConsumerStatefulWidget {
  const AjustesScreen({super.key});

  @override
  ConsumerState<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends ConsumerState<AjustesScreen> {
  bool _ocupado = false;

  void _avisar(String texto) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(texto, style: const TextStyle(fontSize: 16))),
  );

  Future<void> _fazerCopia() async {
    setState(() => _ocupado = true);
    try {
      final copias = ref.read(copiaDeSegurancaProvider);
      final arquivo = await copias.gerar(ref.read(bancoProvider));
      final guardou = await ref.read(compartilharArquivoProvider)(arquivo);
      if (guardou) {
        await copias.marcarFeita(DateTime.now());
        ref.invalidate(ultimaCopiaProvider);
        if (mounted) _avisar('Cópia feita.');
      }
    } on Exception catch (e) {
      if (mounted) _avisar('Não consegui fazer a cópia: $e');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _restaurar() async {
    if (ref.read(buscaPedidosProvider).buscando) {
      _avisar('Espere terminar a busca de pedidos e tente de novo.');
      return;
    }
    final arquivo = await ref.read(escolherArquivoProvider)();
    if (arquivo == null || !mounted) return;
    final db = ref.read(bancoProvider);
    final ResumoCopia resumo;
    try {
      resumo = CopiaDeSeguranca.conferir(
        arquivo,
        versaoDoApp: db.schemaVersion,
      );
    } on CopiaInvalida catch (e) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Não dá para restaurar'),
          content: Text(e.motivo, style: textoGrande),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendi'),
            ),
          ],
        ),
      );
      return;
    }
    if (!mounted) return;
    final sim = await confirmar(
      context,
      titulo: 'Restaurar esta cópia?',
      texto:
          'A cópia tem ${resumo.vendas} vendas, ${resumo.clientes} clientes e '
          '${resumo.pedidos} pedidos da Natura.'
          '${resumo.ultimaVenda == null ? '' : ' Última venda: ${dataCurta(resumo.ultimaVenda!)}.'}'
          '\n\nTudo o que está no app agora será trocado pelo que está na cópia.',
      sim: 'Restaurar',
    );
    if (!sim || !mounted) return;

    setState(() => _ocupado = true);
    try {
      await db.close();
      await ref.read(copiaDeSegurancaProvider).restaurar(arquivo);
    } finally {
      // reabre o banco (agora com o conteúdo da cópia) e tudo o que lê dele
      ref.invalidate(bancoProvider);
      ref.invalidate(contasSemSenhaProvider);
    }
    if (!mounted) return;
    setState(() => _ocupado = false);
    _avisar('Cópia restaurada.');
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _importarEmanaPay() async {
    final bytes = await ref.read(escolherPlanilhaProvider)();
    if (bytes == null || !mounted) return;
    final List<LinhaEmanaPay> linhas;
    try {
      linhas = lerRelatorioEmanaPay(bytes);
    } on RelatorioInvalido catch (e) {
      await _mostrar('Não dá para importar', e.motivo);
      return;
    }
    setState(() => _ocupado = true);
    final ResultadoEmanaPay r;
    try {
      r = await ref.read(bancoProvider).importarEmanaPay(linhas);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
    if (!mounted) return;
    final pedidos = r.comEmail + r.semEmail;
    await _mostrar(
      'Relatório importado',
      [
        if (r.desde != null)
          'De ${dataCurta(r.desde!)} a ${dataCurta(r.ate!)}: $pedidos '
              '${pedidos == 1 ? 'pedido' : 'pedidos'}.',
        if (r.comEmail > 0)
          '${r.comEmail} já ${r.comEmail == 1 ? 'estava' : 'estavam'} no app '
              'pelos e-mails.',
        if (r.semEmail > 0)
          '${r.semEmail} ${r.semEmail == 1 ? 'entrou' : 'entraram'} agora, '
              'sem os produtos.',
        'Comissão que caiu na conta: ${reais(r.comissao)}.',
        if (r.cancelados > 0)
          '${r.cancelados} ${r.cancelados == 1 ? 'cancelado não conta' : 'cancelados não contam'}.',
      ].join('\n\n'),
    );
  }

  Future<void> _mostrar(String titulo, String texto) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(texto, style: textoGrande),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Entendi'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ultima = ref.watch(ultimaCopiaProvider).valueOrNull;
    final versao = ref.watch(versaoDoAppProvider).valueOrNull;
    final titulo = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: const Icon(Icons.mail_outline, size: 32),
              title: const Text('Contas de e-mail', style: textoGrande),
              subtitle: const Text(
                'De onde vêm os pedidos da Natura',
                style: TextStyle(fontSize: 16),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ContasScreen())),
            ),
          ),
          const SizedBox(height: 24),
          Text('Cópia de segurança', style: titulo),
          const SizedBox(height: 8),
          const Text(
            'As vendas e o fiado ficam só neste celular. Se ele quebrar ou for '
            'trocado, só a cópia traz tudo de volta. Guarde a cópia no Google '
            'Drive ou mande para o seu próprio WhatsApp.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            ultima == null
                ? 'Nenhuma cópia feita ainda.'
                : 'Última cópia: ${dataCurta(ultima)}.',
            style: textoGrande.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: botaoGrande,
            onPressed: _ocupado ? null : _fazerCopia,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Fazer cópia agora'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: botaoGrandeContorno,
            onPressed: _ocupado ? null : _restaurar,
            icon: const Icon(Icons.restore),
            label: const Text('Restaurar uma cópia'),
          ),
          const SizedBox(height: 32),
          Text('Emana Pay', style: titulo),
          const SizedBox(height: 8),
          const Text(
            'Todo mês, no app Emana Pay, use "Exportar Vendas" com "Mês '
            'anterior" e "Todos", abra o e-mail que chegar e escolha o arquivo '
            'aqui. Assim entram os pedidos que não vieram por e-mail e a '
            'comissão que caiu de verdade.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: botaoGrandeContorno,
            onPressed: _ocupado ? null : _importarEmanaPay,
            icon: const Icon(Icons.upload_file),
            label: const Text('Importar relatório do Emana Pay'),
          ),
          if (_ocupado) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 32),
          if (versao != null)
            Text(
              'Gerenciamento Sol, versão $versao',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15),
            ),
        ],
      ),
    );
  }
}
