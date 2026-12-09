import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import '../core/datas.dart';
import 'database.dart';

/// O arquivo escolhido não serve para restaurar (com o motivo, para ela ler).
class CopiaInvalida implements Exception {
  const CopiaInvalida(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

/// O que tem dentro de uma cópia, para ela conferir antes de restaurar.
typedef ResumoCopia = ({
  int versao,
  int pedidos,
  int vendas,
  int clientes,
  DateTime? ultimaVenda,
});

/// Cópia de segurança do banco: as vendas e o fiado só existem no celular dela
/// (as compras se refazem pelos e-mails, as vendas não).
///
/// O banco fica em `<pastaDoApp>/gerenciamento_sol.sqlite` (nome do drift_flutter).
class CopiaDeSeguranca {
  CopiaDeSeguranca({required this.pastaDoApp, required this.pastaTemporaria});

  final Future<Directory> Function() pastaDoApp;
  final Future<Directory> Function() pastaTemporaria;

  static const nomeDoBanco = 'gerenciamento_sol.sqlite';
  static const _marca = 'ultima-copia.txt';

  Future<String> caminhoDoBanco() async =>
      p.join((await pastaDoApp()).path, nomeDoBanco);

  /// Gera a cópia (consistente mesmo com o app em uso) numa pasta temporária,
  /// pronta para compartilhar: `gerenciamento-sol-copia-2026-12-08.sqlite`.
  Future<File> gerar(AppDatabase db, {DateTime? agora}) async {
    final dia = diaEmBrasilia(agora ?? DateTime.now());
    final destino = File(
      p.join(
        (await pastaTemporaria()).path,
        'gerenciamento-sol-copia-$dia.sqlite',
      ),
    );
    if (await destino.exists()) await destino.delete();
    await db.customStatement('VACUUM INTO ?', [destino.path]);
    return destino;
  }

  /// Anota que ela guardou uma cópia (para o lembrete).
  Future<void> marcarFeita(DateTime quando) async => File(
    p.join((await pastaDoApp()).path, _marca),
  ).writeAsString(quando.toUtc().toIso8601String());

  Future<DateTime?> ultima() async {
    final f = File(p.join((await pastaDoApp()).path, _marca));
    if (!await f.exists()) return null;
    return DateTime.tryParse((await f.readAsString()).trim());
  }

  /// Confere se o arquivo é uma cópia deste app e conta o que tem dentro.
  static ResumoCopia conferir(File arquivo, {required int versaoDoApp}) {
    const naoE = CopiaInvalida(
      'Esse arquivo não é uma cópia do Gerenciamento Sol.',
    );
    final Database banco;
    try {
      banco = sqlite3.open(arquivo.path, mode: OpenMode.readOnly);
    } on SqliteException {
      throw naoE;
    }
    try {
      final tabelas = {
        for (final r in banco.select(
          "SELECT name FROM sqlite_master WHERE type = 'table'",
        ))
          r['name'] as String,
      };
      if (!tabelas.containsAll({
        'pedidos_compra',
        'vendas',
        'pagamentos',
        'clientes',
      })) {
        throw naoE;
      }
      final versao =
          banco.select('PRAGMA user_version').first.columnAt(0) as int;
      if (versao > versaoDoApp) {
        throw const CopiaInvalida(
          'Essa cópia veio de uma versão mais nova do app. '
          'Atualize o app e tente de novo.',
        );
      }
      int contar(String tabela) =>
          banco.select('SELECT COUNT(*) AS n FROM $tabela').first['n'] as int;
      final ultima =
          banco.select('SELECT MAX(data) AS d FROM vendas').first['d'] as int?;
      return (
        versao: versao,
        pedidos: contar('pedidos_compra'),
        vendas: contar('vendas'),
        clientes: contar('clientes'),
        ultimaVenda: ultima == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(ultima * 1000, isUtc: true),
      );
    } on SqliteException {
      throw naoE;
    } finally {
      banco.close();
    }
  }

  /// Troca o banco do app pela cópia. **O banco precisa estar fechado.**
  /// Na próxima abertura, o drift atualiza o esquema se a cópia for antiga.
  Future<void> restaurar(File copia) async {
    final destino = await caminhoDoBanco();
    for (final sufixo in ['-wal', '-shm', '-journal']) {
      final f = File('$destino$sufixo');
      if (await f.exists()) await f.delete();
    }
    await copia.copy(destino);
  }
}

/// Lembrar de fazer cópia: só quando já há vendas (elas não se refazem) e a
/// última cópia tem mais de 30 dias.
bool precisaLembrarCopia({
  required DateTime? ultima,
  required bool temVendas,
  DateTime? agora,
}) =>
    temVendas &&
    (ultima == null ||
        (agora ?? DateTime.now()).difference(ultima) >
            const Duration(days: 30));
