import '../data/compras.dart';
import '../data/contas.dart';
import '../data/database.dart';
import 'caixa_de_email.dart';
import 'cofre_senhas.dart';
import 'importador.dart';

/// O que aconteceu numa conta ao buscar pedidos.
class ResultadoConta {
  ResultadoConta(this.endereco);

  final String endereco;
  int novos = 0;
  int repetidos = 0;
  int ignorados = 0;
  int erros = 0;

  /// Mensagem para ela, se a busca não terminou.
  String? falha;

  bool get ok => falha == null;
}

/// Busca os e-mails novos de cada conta e importa (só o que ainda não foi lido).
class Sincronizador {
  Sincronizador({
    required this.db,
    required this.cofre,
    required this.novaCaixa,
    Importador? importador,
  }) : importador = importador ?? Importador(db);

  final AppDatabase db;
  final CofreSenhas cofre;
  final CaixaDeEmail Function() novaCaixa;
  final Importador importador;

  /// Ao abrir o app: busca de novo se alguma conta está há mais de [intervalo] sem busca.
  Future<bool> precisaBuscar({
    Duration intervalo = const Duration(hours: 6),
    DateTime? agora,
  }) async {
    final limite = (agora ?? DateTime.now()).subtract(intervalo);
    return (await db.contas()).any(
      (c) => c.ultimaSync == null || c.ultimaSync!.isBefore(limite),
    );
  }

  Future<List<ResultadoConta>> buscarTodas() async => [
    for (final conta in await db.contas()) await buscarConta(conta),
  ];

  Future<ResultadoConta> buscarConta(ContaEmail conta) async {
    final resultado = ResultadoConta(conta.endereco);
    final senha = await cofre.ler(conta.endereco);
    if (senha == null) {
      return resultado..falha = 'Falta a senha de app desta conta.';
    }
    final caixa = novaCaixa();
    try {
      final validade = await caixa.abrir(conta.endereco, senha);
      // UIDVALIDITY mudou: os UIDs antigos não valem; relê tudo (repetidos são pulados).
      var ultimo = conta.uidValidity == validade ? conta.ultimoUid : null;
      for (final uid in await caixa.buscarPedidos(depoisDe: ultimo)) {
        final bruto = await caixa.baixar(uid);
        switch (await importador.importar(
          contaId: conta.id,
          bruto: bruto,
          uid: uid,
        )) {
          case ResultadoEmail.pedidoNovo:
            resultado.novos++;
          case ResultadoEmail.pedidoRepetido || ResultadoEmail.jaGuardado:
            resultado.repetidos++;
          case ResultadoEmail.ignorado:
            resultado.ignorados++;
          case ResultadoEmail.erro:
            resultado.erros++;
        }
        ultimo = uid;
        await db.marcarProgresso(
          conta.id,
          uidValidity: validade,
          ultimoUid: ultimo,
        );
      }
      await db.marcarProgresso(
        conta.id,
        uidValidity: validade,
        ultimoUid: ultimo,
        ultimaSync: DateTime.now(),
      );
    } on FalhaDeLogin {
      resultado.falha =
          'O Gmail recusou a senha de app. Gere uma nova e cadastre de novo.';
    } on FalhaDeConexao catch (e) {
      resultado.falha = e.mensagem;
    } on Exception catch (e) {
      resultado.falha = 'A busca parou no meio ($e). Tente de novo mais tarde.';
    } finally {
      await caixa.fechar();
    }
    return resultado;
  }

  /// Testa a conta antes de salvar: entra, abre a pasta e sai.
  Future<void> testarConta(String endereco, String senha) async {
    final caixa = novaCaixa();
    try {
      await caixa.abrir(endereco, limparSenhaDeApp(senha));
    } finally {
      await caixa.fechar();
    }
  }

  /// Testa e, se der certo, cadastra a conta e guarda a senha no cofre.
  Future<int> adicionarConta(String endereco, String senha) async {
    final limpo = endereco.trim().toLowerCase();
    await testarConta(limpo, senha);
    await cofre.gravar(limpo, senha);
    return db.adicionarContaEmail(limpo);
  }

  /// Senha nova para uma conta já cadastrada (senha trocada no Google, ou
  /// celular novo/cópia restaurada: a senha não vem junto). Testa antes de gravar.
  Future<void> trocarSenha(String endereco, String senha) async {
    await testarConta(endereco, senha);
    await cofre.gravar(endereco, senha);
  }

  Future<void> removerConta(ContaEmail conta) async {
    await cofre.apagar(conta.endereco);
    await db.removerConta(conta.id);
  }
}
