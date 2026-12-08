import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/contas.dart';
import '../../ingestion/caixa_de_email.dart';
import '../../providers.dart';

/// Cadastro de uma conta do Gmail com senha de app (testa antes de salvar).
class AdicionarContaScreen extends ConsumerStatefulWidget {
  const AdicionarContaScreen({super.key});

  @override
  ConsumerState<AdicionarContaScreen> createState() =>
      _AdicionarContaScreenState();
}

class _AdicionarContaScreenState extends ConsumerState<AdicionarContaScreen> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _testando = false;
  bool _mostrarSenha = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    final email = _email.text.trim().toLowerCase();
    final senha = _senha.text;
    if (!email.contains('@') || senha.trim().isEmpty) {
      setState(() => _erro = 'Preencha o e-mail e a senha de app.');
      return;
    }
    final db = ref.read(bancoProvider);
    if ((await db.contas()).any((c) => c.endereco == email)) {
      setState(() => _erro = 'Essa conta já está cadastrada.');
      return;
    }
    setState(() {
      _testando = true;
      _erro = null;
    });
    try {
      await ref.read(sincronizadorProvider).adicionarConta(email, senha);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta adicionada. Buscando pedidos...')),
      );
      Navigator.of(context).pop();
      ref.read(buscaPedidosProvider.notifier).buscar().ignore();
    } on FalhaDeLogin {
      _mostrarErro(
        'O Gmail recusou. Confira o e-mail e a senha de app '
        '(não é a senha normal do Gmail).',
      );
    } on FalhaDeConexao catch (e) {
      _mostrarErro(e.mensagem);
    } on Exception {
      _mostrarErro(
        'Não consegui conectar. Verifique a internet e tente de novo.',
      );
    }
  }

  void _mostrarErro(String mensagem) {
    if (mounted) {
      setState(() {
        _testando = false;
        _erro = mensagem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const texto = TextStyle(fontSize: 18);
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar conta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            style: texto,
            decoration: const InputDecoration(
              labelText: 'E-mail do Gmail',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _senha,
            obscureText: !_mostrarSenha,
            autocorrect: false,
            enableSuggestions: false,
            style: texto,
            decoration: InputDecoration(
              labelText: 'Senha de app (16 letras)',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: _mostrarSenha ? 'Esconder' : 'Mostrar',
                icon: Icon(
                  _mostrarSenha ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _mostrarSenha = !_mostrarSenha),
              ),
            ),
          ),
          if (_erro != null) ...[
            const SizedBox(height: 12),
            Text(
              _erro!,
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              textStyle: texto,
            ),
            onPressed: _testando ? null : _salvar,
            child: Text(_testando ? 'Testando...' : 'Testar e salvar'),
          ),
          const SizedBox(height: 32),
          Text(
            'Como conseguir a senha de app',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            '1. No navegador, entre em myaccount.google.com/apppasswords '
            'com essa conta (precisa ter a verificação em duas etapas ligada).\n'
            '2. Crie uma senha com o nome "Gerenciamento Sol".\n'
            '3. Copie as 16 letras e cole aqui.\n\n'
            'A senha fica guardada só neste celular. O app apenas lê os e-mails '
            'de pedido da Natura; não envia nem apaga nada.',
            style: TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
