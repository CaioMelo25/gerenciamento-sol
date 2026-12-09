import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/ingestion/pedido_extraido.dart';

/// Banco em memória para testes (streams fecham na hora, sem timers pendentes).
AppDatabase bancoDeTeste() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Pedido "ok" simples (De = Por, quantidade 1), para gravar com `gravarPedido`.
PedidoExtraido pedidoDeTeste(
  DateTime data,
  List<(String, int)> itens, {
  int consultoria = 0,
  int frete = 0,
  int? cashback,
}) {
  final soma = itens.fold<int>(0, (s, i) => s + i.$2);
  return PedidoExtraido(
    modelo: ModeloEmail.cf,
    formato: FormatoTabela.dePor,
    data: data,
    itens: [
      for (final (nome, preco) in itens)
        ItemExtraido(
          marca: null,
          nome: nome,
          precoDe: preco,
          precoPor: preco,
          quantidade: 1,
          valor: preco,
        ),
    ],
    subtotal: soma,
    consultoria: consultoria,
    desconto: 0,
    cashback: cashback,
    frete: frete,
    total: soma + frete,
    formaPagamento: 'PIX',
    status: StatusPedido.ok,
    avisos: const [],
  );
}
