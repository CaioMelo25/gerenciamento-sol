import 'dart:io';
import 'dart:typed_data';

import 'package:gerenciamento_sol/ingestion/caixa_de_email.dart';
import 'package:gerenciamento_sol/ingestion/cofre_senhas.dart';

/// As fixtures (e-mails reais anonimizados), em ordem, como bytes.
List<Uint8List> fixturesEml() =>
    (Directory('test/fixtures/emails')
            .listSync()
            .whereType<File>()
            .where((f) => f.path.endsWith('.eml'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
        .map((f) => f.readAsBytesSync())
        .toList();

class CofreEmMemoria implements CofreSenhas {
  final senhas = <String, String>{};
  @override
  Future<String?> ler(String endereco) async => senhas[endereco];
  @override
  Future<void> gravar(String endereco, String senha) async =>
      senhas[endereco] = limparSenhaDeApp(senha);
  @override
  Future<void> apagar(String endereco) async => senhas.remove(endereco);
}

/// Um "Gmail" de mentira: contas com senha e e-mails por UID.
class ServidorFalso {
  final senhas = <String, String>{};
  final emails = <String, Map<int, Uint8List>>{};
  int uidValidity = 7;

  /// Se definido, baixar este UID derruba a conexão.
  int? cairAoBaixar;
  bool semPastaTodos = false;
  final buscas = <int?>[];
  int abertas = 0;
  int fechadas = 0;

  CaixaDeEmail novaCaixa() => _CaixaFalsa(this);
}

class _CaixaFalsa implements CaixaDeEmail {
  _CaixaFalsa(this.s);
  final ServidorFalso s;
  String? _conta;

  @override
  Future<int> abrir(String endereco, String senha) async {
    s.abertas++;
    if (s.senhas[endereco] != senha) throw const FalhaDeLogin('senha errada');
    if (s.semPastaTodos) throw const FalhaDeConexao('sem pasta');
    _conta = endereco;
    return s.uidValidity;
  }

  @override
  Future<List<int>> buscarPedidos({int? depoisDe}) async {
    s.buscas.add(depoisDe);
    return (s.emails[_conta]?.keys ?? const <int>[])
        .where((u) => depoisDe == null || u > depoisDe)
        .toList()
      ..sort();
  }

  @override
  Future<Uint8List> baixar(int uid) async {
    if (uid == s.cairAoBaixar) throw const SocketException('caiu a internet');
    return s.emails[_conta]![uid]!;
  }

  @override
  Future<void> fechar() async => s.fechadas++;
}
