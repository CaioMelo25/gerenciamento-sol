import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../ajustes/ajustes_screen.dart';
import '../contas/contas_screen.dart';
import '../revisao/revisao_screen.dart';

/// Topo da tela inicial: busca em andamento, convite para cadastrar a primeira
/// conta, senha de app faltando, pedidos para revisar e lembrete de cópia.
class FaixaDeAvisos extends ConsumerWidget {
  const FaixaDeAvisos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buscando = ref.watch(buscaPedidosProvider).buscando;
    final semContas = ref.watch(contasProvider).valueOrNull?.isEmpty ?? false;
    final revisar =
        ref.watch(pedidosParaRevisarProvider).valueOrNull?.length ?? 0;
    final semSenha = ref.watch(contasSemSenhaProvider).valueOrNull ?? const [];
    final lembrarCopia = ref.watch(lembrarCopiaProvider);
    final cores = Theme.of(context).colorScheme;

    void abrir(Widget tela) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (buscando) ...[
          const LinearProgressIndicator(),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text('Buscando pedidos...', style: TextStyle(fontSize: 16)),
          ),
        ],
        if (semContas)
          _Faixa(
            cor: cores.primaryContainer,
            icone: Icons.mail_outline,
            texto: 'Cadastre o e-mail da Natura para importar as compras',
            aoTocar: () => abrir(const ContasScreen()),
          ),
        if (semSenha.isNotEmpty)
          _Faixa(
            cor: cores.errorContainer,
            icone: Icons.key_outlined,
            texto: semSenha.length == 1
                ? 'Digite de novo a senha de app de 1 conta'
                : 'Digite de novo a senha de app de ${semSenha.length} contas',
            aoTocar: () => abrir(const ContasScreen()),
          ),
        if (revisar > 0)
          _Faixa(
            cor: cores.errorContainer,
            icone: Icons.fact_check_outlined,
            texto: revisar == 1
                ? '1 pedido para revisar'
                : '$revisar pedidos para revisar',
            aoTocar: () => abrir(const RevisaoScreen()),
          ),
        if (lembrarCopia)
          _Faixa(
            cor: cores.tertiaryContainer,
            icone: Icons.cloud_upload_outlined,
            texto: 'Faça uma cópia de segurança das vendas',
            aoTocar: () => abrir(const AjustesScreen()),
          ),
      ],
    );
  }
}

class _Faixa extends StatelessWidget {
  const _Faixa({
    required this.cor,
    required this.icone,
    required this.texto,
    required this.aoTocar,
  });
  final Color cor;
  final IconData icone;
  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: cor,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: ListTile(
        leading: Icon(icone, size: 30),
        title: Text(texto, style: const TextStyle(fontSize: 18)),
        trailing: const Icon(Icons.chevron_right),
        onTap: aoTocar,
      ),
    );
  }
}
