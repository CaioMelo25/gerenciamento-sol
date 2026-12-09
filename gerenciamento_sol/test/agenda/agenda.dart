import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';
import 'package:gerenciamento_sol/ingestion/categorizador.dart' show semAcento;

/// Vendas anotadas à mão na agenda dela, passadas para uma planilha
/// (`dados-locais/agenda/*.csv`, fora do git) e gravadas numa cópia do banco
/// que ela restaura no celular. Só roda no Mac, pelos testes.
///
/// Planilha: UTF-8, separada por `;`, cabeçalho opcional:
/// `data;cliente;itens;total;pago;anotacao` — data `dd/mm/aaaa`, valores em
/// reais ("175,00"), `pago` = quanto ela já recebeu (vazio = nada).
typedef LancamentoAgenda = ({
  DateTime data,
  String cliente,
  String itens,
  int total,
  int pago,
  String anotacao,
});

class AgendaInvalida implements Exception {
  const AgendaInvalida(this.motivo);
  final String motivo;
  @override
  String toString() => motivo;
}

List<LancamentoAgenda> lerAgenda(String csv) {
  final linhas = csv.replaceFirst('﻿', '').split(RegExp(r'\r?\n'));
  final lancamentos = <LancamentoAgenda>[];
  for (final (i, linha) in linhas.indexed) {
    final n = i + 1;
    if (linha.trim().isEmpty) continue;
    final colunas = linha.split(';').map((c) => c.trim()).toList();
    if (n == 1 && colunas.first.toLowerCase() == 'data') continue;
    Never erro(String motivo) => throw AgendaInvalida('Linha $n: $motivo');

    if (colunas.length < 5) {
      erro('faltam colunas (precisa de data;cliente;itens;total;pago).');
    }
    final data = _lerData(colunas[0]) ?? erro('data "${colunas[0]}" inválida.');
    final cliente = colunas[1];
    if (cliente.isEmpty) erro('falta o nome da cliente.');
    final total = lerReais(colunas[3]) ?? 0;
    if (total <= 0) erro('total "${colunas[3]}" inválido.');
    final pago = colunas[4].isEmpty
        ? 0
        : lerReais(colunas[4]) ?? erro('pago "${colunas[4]}" inválido.');
    if (pago > total) erro('pago maior que o total.');
    lancamentos.add((
      data: data,
      cliente: cliente,
      itens: colunas[2],
      total: total,
      pago: pago,
      anotacao: colunas.skip(5).join('; ').trim(),
    ));
  }
  return lancamentos;
}

/// 12:00 em Brasília (fuso fixo de 3 h, como em `core/datas.dart`):
/// longe da virada do dia, cai no mês certo em qualquer fuso.
DateTime? _lerData(String texto) {
  final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(texto);
  if (m == null) return null;
  final (d, mes, a) = (
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
  final data = DateTime.utc(a, mes, d, 15);
  if (data.day != d || data.month != mes) return null;
  return data;
}

String _chave(String nome) =>
    semAcento(nome.toLowerCase()).replaceAll(RegExp(r'\s+'), ' ').trim();

/// Texto que aparece na venda: "Da agenda: batom + brilho (presente)".
String anotacaoDaVenda(LancamentoAgenda l) {
  final extra = l.anotacao.isEmpty ? '' : ' (${l.anotacao})';
  return l.itens.isEmpty ? 'Da agenda$extra' : 'Da agenda: ${l.itens}$extra';
}

/// Grava tudo numa transação. A cliente é achada pelo nome (sem acento,
/// maiúscula ou espaço sobrando) ou cadastrada. Devolve quantas clientes novas.
Future<int> gravarAgenda(AppDatabase db, List<LancamentoAgenda> lancamentos) =>
    db.transaction(() async {
      final ids = {
        for (final c in await db.select(db.clientes).get())
          _chave(c.nome): c.id,
      };
      var novas = 0;
      for (final l in lancamentos) {
        final chave = _chave(l.cliente);
        final id = ids[chave] ??= await () {
          novas++;
          return db.adicionarCliente(l.cliente);
        }();
        await db.registrarVenda(
          clienteId: id,
          data: l.data,
          total: l.total,
          pagoAgora: l.pago,
          observacao: anotacaoDaVenda(l),
        );
      }
      return novas;
    });
