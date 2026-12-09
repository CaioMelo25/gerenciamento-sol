import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/backup.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/resumo.dart';
import 'package:gerenciamento_sol/data/vendas.dart';

import '../data/banco_de_teste.dart';
import 'agenda.dart';

// Nomes inventados (a planilha de verdade fica em dados-locais/, fora do git).
const exemplo =
    '﻿data;cliente;itens;total;pago;anotacao\r\n'
    '01/07/2026;Fulana;batom + brilho;42,00;42,00;\r\n'
    '01/07/2026;Beltrana;5 caixas de sabonete;157,00;0;\r\n'
    '\r\n'
    '01/08/2026;Fulâna ;creme + 2 brilhos;175,00;87,50;pagou metade\r\n'
    '01/08/2026;Ciclana;;220,00;;anotado a lápis\r\n';

void main() {
  late AppDatabase db;
  setUp(() => db = bancoDeTeste());
  tearDown(() => db.close());

  test('lê a planilha: BOM, CRLF, linha vazia, pago vazio = 0', () {
    final l = lerAgenda(exemplo);
    expect(l, hasLength(4));
    expect(l.first, (
      data: DateTime.utc(2026, 7, 1, 15),
      cliente: 'Fulana',
      itens: 'batom + brilho',
      total: 4200,
      pago: 4200,
      anotacao: '',
    ));
    expect(
      (l[2].total, l[2].pago, l[2].anotacao),
      (17500, 8750, 'pagou metade'),
    );
    expect((l[3].itens, l[3].pago), ('', 0));
  });

  test('erros dizem a linha e o motivo', () {
    void falha(String linha, String motivo) => expect(
      () => lerAgenda('data;cliente;itens;total;pago\n$linha'),
      throwsA(
        isA<AgendaInvalida>().having(
          (e) => e.motivo,
          'motivo',
          'Linha 2: $motivo',
        ),
      ),
    );
    falha('31/02/2026;Fulana;x;10;0', 'data "31/02/2026" inválida.');
    falha('2026-07-01;Fulana;x;10;0', 'data "2026-07-01" inválida.');
    falha('01/07/2026;;x;10;0', 'falta o nome da cliente.');
    falha('01/07/2026;Fulana;x;0;0', 'total "0" inválido.');
    falha('01/07/2026;Fulana;x;dez;0', 'total "dez" inválido.');
    falha('01/07/2026;Fulana;x;10;1,0,0', 'pago "1,0,0" inválido.');
    falha('01/07/2026;Fulana;x;10;11', 'pago maior que o total.');
    falha(
      '01/07/2026;Fulana;x;10',
      'faltam colunas '
          '(precisa de data;cliente;itens;total;pago).',
    );
  });

  test(
    'grava: mesma cliente com e sem acento, pago integral, parcial e zero',
    () async {
      final novas = await gravarAgenda(db, lerAgenda(exemplo));
      expect(novas, 3);

      final saldos = {
        for (final s in await db.watchSaldosClientes().first)
          s.nome: (s.comprou, s.pagou, s.deve),
      };
      expect(saldos, {
        'Fulana': (21700, 12950, 8750),
        'Beltrana': (15700, 0, 15700),
        'Ciclana': (22000, 0, 22000),
      });

      final vendas = await db.watchVendas().first;
      expect(
        vendas.map((v) => v.observacao),
        containsAll([
          'Da agenda: batom + brilho',
          'Da agenda: creme + 2 brilhos (pagou metade)',
          'Da agenda (anotado a lápis)',
        ]),
      );
    },
  );

  test('cliente que já existe no banco não é cadastrada de novo', () async {
    final id = await db.adicionarCliente('Beltrana');
    expect(await gravarAgenda(db, lerAgenda(exemplo)), 2);
    final vendas = await db.watchVendas(clienteId: id).first;
    expect(vendas.single.total, 15700);
  });

  test('venda do dia 1º cai no mês certo (fuso de Brasília)', () async {
    await gravarAgenda(db, lerAgenda(exemplo));
    final julho = await db.watchResumoMes(2026, 7).first;
    expect((julho.vendi, julho.recebiDeClientes), (19900, 4200));
    final agosto = await db.watchResumoMes(2026, 8).first;
    expect((agosto.vendi, agosto.recebiDeClientes), (39500, 8750));
    expect(agosto.aReceber, 8750 + 15700 + 22000);
    final junho = await db.watchResumoMes(2026, 6).first;
    expect(junho.vendi, 0);
  });

  test('a cópia gerada é aceita para restaurar, com as contagens', () async {
    final pasta = await Directory.systemTemp.createTemp('agenda');
    addTearDown(() => pasta.delete(recursive: true));
    await gravarAgenda(db, lerAgenda(exemplo));
    final copia = await CopiaDeSeguranca(
      pastaDoApp: () async => pasta,
      pastaTemporaria: () async => pasta,
    ).gerar(db, agora: DateTime.utc(2026, 12, 9, 15));
    final resumo = CopiaDeSeguranca.conferir(
      copia,
      versaoDoApp: db.schemaVersion,
    );
    expect(
      (resumo.versao, resumo.pedidos, resumo.vendas, resumo.clientes),
      (db.schemaVersion, 0, 4, 3),
    );
    expect(resumo.ultimaVenda, DateTime.utc(2026, 8, 1, 15));
  });
}
