import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Onde ficam as senhas de app do Gmail. Nunca no banco (que vai para o backup).
abstract interface class CofreSenhas {
  Future<String?> ler(String endereco);
  Future<void> gravar(String endereco, String senha);
  Future<void> apagar(String endereco);
}

/// Senha de app do Google vem como "abcd efgh ijkl mnop": guarda sem espaços.
String limparSenhaDeApp(String senha) => senha.replaceAll(RegExp(r'\s'), '');

/// Armazenamento seguro do Android (Keystore).
class CofreSeguro implements CofreSenhas {
  const CofreSeguro([this._armazenamento = const FlutterSecureStorage()]);

  final FlutterSecureStorage _armazenamento;

  static String _chave(String endereco) =>
      'senha-app:${endereco.trim().toLowerCase()}';

  @override
  Future<String?> ler(String endereco) async {
    try {
      return await _armazenamento.read(key: _chave(endereco));
    } on Exception {
      // Ex.: celular restaurado de backup sem a chave do Keystore: pede a senha de novo.
      return null;
    }
  }

  @override
  Future<void> gravar(String endereco, String senha) => _armazenamento.write(
    key: _chave(endereco),
    value: limparSenhaDeApp(senha),
  );

  @override
  Future<void> apagar(String endereco) =>
      _armazenamento.delete(key: _chave(endereco));
}
