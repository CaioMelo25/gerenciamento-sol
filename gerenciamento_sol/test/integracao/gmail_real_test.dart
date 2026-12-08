import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/contas.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/ingestion/caixa_de_email.dart';
import 'package:gerenciamento_sol/ingestion/sincronizador.dart';

import '../data/banco_de_teste.dart';
import '../ingestion/falsos.dart';

/// Busca de verdade no Gmail, com as contas de ../dados-locais/.env (fora do git).
/// Só roda quando pedido:  IMAP_REAL=1 flutter test test/integracao
/// Imprime só contagens (nada de endereço ou conteúdo).
void main() {
  final env = File('../dados-locais/.env');
  final ligado = Platform.environment['IMAP_REAL'] == '1' && env.existsSync();

  test(
    'busca nas contas reais: tudo importado, nada repetido, segunda busca vazia',
    () async {
      final valores = <String, String>{
        for (final linha in env.readAsLinesSync())
          if (linha.contains('=') && !linha.trimLeft().startsWith('#'))
            linha.substring(0, linha.indexOf('=')).trim(): linha
                .substring(linha.indexOf('=') + 1)
                .trim()
                .replaceAll(RegExp(r'''^["']|["']$'''), ''),
      };
      final db = bancoDeTeste();
      final cofre = CofreEmMemoria();
      final sync = Sincronizador(
        db: db,
        cofre: cofre,
        novaCaixa: CaixaImapGmail.new,
      );
      for (var n = 1; valores.containsKey('EMAIL_$n'); n++) {
        await sync.adicionarConta(valores['EMAIL_$n']!, valores['PASS_$n']!);
      }

      final primeira = await sync.buscarTodas();
      for (final (i, r) in primeira.indexed) {
        // ignore: avoid_print
        print(
          'conta ${i + 1}: novos=${r.novos} repetidos=${r.repetidos} '
          'ignorados=${r.ignorados} erros=${r.erros} ok=${r.ok}',
        );
      }
      final pedidos = await db.select(db.pedidosCompra).get();
      final porStatus = <StatusCompra, int>{};
      for (final p in pedidos) {
        porStatus[p.status] = (porStatus[p.status] ?? 0) + 1;
      }
      // ignore: avoid_print
      print('pedidos: ${pedidos.length} $porStatus');
      expect(primeira.every((r) => r.ok), isTrue);
      expect(primeira.every((r) => r.erros == 0), isTrue);

      final segunda = await sync.buscarTodas();
      expect(segunda.every((r) => r.ok && r.novos + r.repetidos == 0), isTrue);
      expect((await db.contas()).every((c) => c.ultimaSync != null), isTrue);
      await db.close();
    },
    skip: ligado ? false : 'defina IMAP_REAL=1 (usa dados-locais/.env)',
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
