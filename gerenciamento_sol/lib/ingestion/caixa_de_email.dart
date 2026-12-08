import 'dart:convert';
import 'dart:typed_data';

import 'package:enough_mail/imap.dart';

/// O que o sincronizador precisa de um servidor de e-mail. A implementação real é
/// [CaixaImapGmail]; nos testes entra uma caixa falsa com as fixtures.
abstract interface class CaixaDeEmail {
  /// Entra na conta e abre a pasta com todos os e-mails (inclusive arquivados).
  /// Devolve o UIDVALIDITY da pasta: se mudar, os UIDs antigos não valem mais.
  Future<int> abrir(String endereco, String senha);

  /// UIDs, em ordem crescente, dos e-mails de pedido aprovado com UID > [depoisDe].
  Future<List<int>> buscarPedidos({int? depoisDe});

  /// O e-mail inteiro (.eml).
  Future<Uint8List> baixar(int uid);

  Future<void> fechar();
}

/// Usuário ou senha de app recusados.
class FalhaDeLogin implements Exception {
  const FalhaDeLogin(this.detalhe);
  final String detalhe;
  @override
  String toString() => 'FalhaDeLogin: $detalhe';
}

/// Sem internet, servidor fora do ar, pasta não encontrada...
class FalhaDeConexao implements Exception {
  const FalhaDeConexao(this.mensagem);
  final String mensagem;
  @override
  String toString() => 'FalhaDeConexao: $mensagem';
}

/// Gmail por IMAP, com senha de app (a senha normal da conta não funciona).
class CaixaImapGmail implements CaixaDeEmail {
  CaixaImapGmail({this.servidor = 'imap.gmail.com', this.porta = 993});

  final String servidor;
  final int porta;
  ImapClient? _cliente;

  /// Remetentes dos dois modelos (cf.natura.com e email.minhaloja.com) e o assunto
  /// "Seu pedido foi aprovado!". O importador ainda confere cada e-mail.
  static const criterio =
      'OR FROM "natura" FROM "minhaloja" SUBJECT "aprovado"';

  ImapClient get _aberto =>
      _cliente ?? (throw StateError('Caixa fechada: chame abrir() antes'));

  @override
  Future<int> abrir(String endereco, String senha) async {
    final cliente = ImapClient(
      defaultResponseTimeout: const Duration(seconds: 60),
    );
    try {
      await cliente.connectToServer(servidor, porta);
    } on Exception catch (e) {
      throw FalhaDeConexao('Não consegui falar com o Gmail ($e)');
    }
    try {
      await cliente.login(endereco, senha);
    } on ImapException catch (e) {
      await _desligar(cliente);
      throw FalhaDeLogin(e.message ?? '$e');
    }
    final pastas = await cliente.listMailboxes(recursive: true);
    final todos = pastas
        .where((p) => p.flags.contains(MailboxFlag.all))
        .firstOrNull;
    if (todos == null) {
      await _desligar(cliente);
      throw const FalhaDeConexao(
        'A pasta "Todos os e-mails" não aparece no IMAP desta conta. '
        'No Gmail do computador: Configurações > Marcadores > "Todos os e-mails" > '
        'marcar "Mostrar no IMAP".',
      );
    }
    final aberta = await cliente.selectMailbox(todos);
    _cliente = cliente;
    return aberta.uidValidity ?? 0;
  }

  @override
  Future<List<int>> buscarPedidos({int? depoisDe}) async {
    final faixa = depoisDe == null ? '' : 'UID ${depoisDe + 1}:* ';
    final resultado = await _aberto.uidSearchMessages(
      searchCriteria: '$faixa$criterio',
    );
    final uids = resultado.matchingSequence?.toList() ?? const <int>[];
    // "UID n:*" sempre devolve ao menos o último e-mail, mesmo se o UID dele for < n.
    return [
      for (final uid in uids)
        if (depoisDe == null || uid > depoisDe) uid,
    ]..sort();
  }

  @override
  Future<Uint8List> baixar(int uid) async {
    // PEEK: não marca o e-mail como lido.
    final resultado = await _aberto.uidFetchMessage(uid, 'BODY.PEEK[]');
    if (resultado.messages.isEmpty) {
      throw FalhaDeConexao('O e-mail $uid sumiu do servidor');
    }
    final email = resultado.messages.first;
    final dados = email.mimeData;
    if (dados is BinaryMimeData) return dados.data;
    return Uint8List.fromList(utf8.encode(email.renderMessage()));
  }

  @override
  Future<void> fechar() async {
    final cliente = _cliente;
    _cliente = null;
    if (cliente != null) await _desligar(cliente);
  }

  static Future<void> _desligar(ImapClient cliente) async {
    try {
      await cliente.logout();
    } on Exception {
      // Já caiu: só desconecta.
    }
    try {
      await cliente.disconnect();
    } on Exception {
      // Ignora: a conexão já está fechada.
    }
  }
}
