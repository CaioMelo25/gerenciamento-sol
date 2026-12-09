import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/backup.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/data/vendas.dart';

import '../agenda/agenda.dart';
import '../data/banco_de_teste.dart';

/// Monta a cópia do banco com as vendas da agenda dela, para restaurar no
/// celular ("Restaurar uma cópia"). A planilha e a cópia ficam em
/// ../dados-locais/agenda/ (fora do git). Só roda quando pedido:
///   AGENDA=1 flutter test test/integracao/copia_agenda_test.dart
void main() {
  final pasta = Directory('../dados-locais/agenda');
  final planilha = File('${pasta.path}/agenda-2026.csv');
  final ligado = Platform.environment['AGENDA'] == '1' && planilha.existsSync();

  test(
    'gera a cópia da agenda e confere com a planilha',
    () async {
      final lancamentos = lerAgenda(planilha.readAsStringSync());
      final db = bancoDeTeste();
      addTearDown(db.close);
      await gravarAgenda(db, lancamentos);

      // O banco tem de bater com a planilha, cliente por cliente.
      final esperado = <String, (int, int)>{};
      for (final l in lancamentos) {
        final (t, p) = esperado[l.cliente] ?? (0, 0);
        esperado[l.cliente] = (t + l.total, p + l.pago);
      }
      final saldos = await db.watchSaldosClientes().first;
      expect({for (final s in saldos) s.nome: (s.comprou, s.pagou)}, esperado);

      final copia = await CopiaDeSeguranca(
        pastaDoApp: () async => pasta,
        pastaTemporaria: () async => pasta,
      ).gerar(db);
      final resumo = CopiaDeSeguranca.conferir(
        copia,
        versaoDoApp: db.schemaVersion,
      );
      expect(resumo.vendas, lancamentos.length);
      expect(resumo.clientes, esperado.length);
      expect(resumo.pedidos, 0);

      final linhas = <String>[
        'cópia: ${copia.path}',
        '${resumo.vendas} vendas, ${resumo.clientes} clientes, '
            'última venda ${dataCurta(resumo.ultimaVenda!)}',
      ];
      final meses = {for (final l in lancamentos) (l.data.year, l.data.month)};
      for (final (ano, mes) in meses) {
        final r = await db.watchResumoMes(ano, mes).first;
        final falta = lancamentos
            .where((l) => l.data.year == ano && l.data.month == mes)
            .fold(0, (s, l) => s + l.total - l.pago);
        linhas.add(
          '$mes/$ano: vendi ${reais(r.vendi)}, '
          'recebi ${reais(r.recebiDeClientes)}, falta ${reais(falta)}',
        );
      }
      final devendo = saldos.where((s) => s.deve > 0).toList()
        ..sort((a, b) => b.deve.compareTo(a.deve));
      linhas.add('a receber: ${reais(devendo.fold(0, (s, c) => s + c.deve))}');
      for (final c in devendo) {
        linhas.add('  ${c.nome}: ${reais(c.deve)}');
      }
      // ignore: avoid_print
      print(linhas.join('\n'));
    },
    skip: ligado
        ? false
        : 'só com AGENDA=1 e ../dados-locais/agenda/agenda-2026.csv',
  );
}
