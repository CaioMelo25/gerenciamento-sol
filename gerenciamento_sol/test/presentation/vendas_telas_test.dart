import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';
import 'package:gerenciamento_sol/presentation/clientes/clientes_screen.dart';
import 'package:gerenciamento_sol/presentation/vendas/nova_venda_screen.dart';
import 'package:gerenciamento_sol/presentation/vendas/vendas_screen.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../data/banco_de_teste.dart';
import 'rolar.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  late AppDatabase db;
  setUp(() => db = bancoDeTeste());
  tearDown(() => db.close());

  /// A tela aberta por cima de uma "tela inicial", para dar para voltar.
  Future<void> abrir(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => tela)),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('venda fiado: pede o cliente, cadastra na hora e salva', (
    tester,
  ) async {
    await abrir(tester, const NovaVendaScreen());

    await tester.enterText(find.byType(TextField).first, '89,90');
    await tester.tap(find.text('Fiado'));
    await rolarAte(tester, find.text('Salvar venda'));
    await tester.tap(find.text('Salvar venda'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Escolha o cliente'), findsOneWidget);
    expect(await db.select(db.vendas).get(), isEmpty);

    await rolarAte(tester, find.text('Escolher cliente'));
    await tester.tap(find.text('Escolher cliente'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ana');
    await tester.pump();
    await tester.tap(find.text('Cadastrar "Ana"'));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Ana fica devendo o valor todo.'), findsOneWidget);

    await rolarAte(tester, find.text('Salvar venda'));
    await tester.tap(find.text('Salvar venda'));
    await tester.pumpAndSettle();

    expect(find.byType(NovaVendaScreen), findsNothing);
    expect(find.textContaining('Ana ficou devendo'), findsOneWidget);
    final venda = await db.select(db.vendas).getSingle();
    expect(venda.total, 8990);
    expect(await db.select(db.pagamentos).get(), isEmpty);
    expect((await db.watchSaldosClientes().first).single.deve, 8990);
  });

  testWidgets('venda com produto da Natura: total vem da soma, pago no PIX', (
    tester,
  ) async {
    await db.gravarPedido(
      pedidoDeTeste(DateTime.utc(2026, 11, 3, 15), [('Kaiak Masculino', 9000)]),
    );
    await abrir(tester, const NovaVendaScreen());

    await rolarAte(tester, find.text('Adicionar produto'));
    await tester.tap(find.text('Adicionar produto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Você pagou'), findsOneWidget);
    await tester.tap(find.text('Kaiak Masculino'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Mais um'));
    await tester.enterText(find.byType(TextField).last, '45,90');
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    expect(find.text('Kaiak Masculino'), findsOneWidget);
    final total = tester.widget<TextField>(find.byType(TextField).first);
    expect(total.controller!.text, '91,80');

    await rolarAte(tester, find.text('PIX'));
    await tester.tap(find.text('PIX'));
    await rolarAte(tester, find.text('Salvar venda'));
    await tester.tap(find.text('Salvar venda'));
    await tester.pumpAndSettle();

    final venda = await db.select(db.vendas).getSingle();
    expect((venda.total, venda.clienteId), (9180, null));
    final pagamento = await db.select(db.pagamentos).getSingle();
    expect((pagamento.valor, pagamento.forma), (9180, 'PIX'));
    final item = await db.select(db.itensVenda).getSingle();
    expect((item.quantidade, item.precoUnitario), (2, 4590));
    expect(item.produtoId, isNotNull);
  });

  testWidgets('cliente: recebe parte do fiado com um toque', (tester) async {
    final ana = await db.adicionarCliente('Ana');
    await db.registrarVenda(
      clienteId: ana,
      data: DateTime.utc(2026, 11, 3, 15),
      total: 5000,
    );
    await db.registrarVenda(
      clienteId: ana,
      data: DateTime.utc(2026, 11, 20, 15),
      total: 4000,
      pagoAgora: 1000,
    );
    await abrir(tester, const ClientesScreen());
    expect(find.textContaining('80,00'), findsWidgets); // a receber e o da Ana

    await tester.tap(find.text('Ana'));
    await tester.pumpAndSettle();
    expect(find.text('Está devendo'), findsOneWidget);
    await tester.tap(find.text('Recebi um pagamento'));
    await tester.pumpAndSettle();

    final campo = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(campo).controller!.text, '80,00');
    await tester.enterText(campo, '30');
    await tester.tap(find.text('Dinheiro'));
    await tester.tap(find.text('Receber'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ainda deve'), findsOneWidget);
    expect((await db.watchSaldosClientes().first).single.deve, 5000);
    final vendas = await db.watchVendas(clienteId: ana).first;
    expect(
      [for (final v in vendas) v.falta],
      [3000, 2000],
    ); // mais antiga quitou antes
  });

  testWidgets('lista: venda sem produtos mostra a anotação', (tester) async {
    final ana = await db.adicionarCliente('Ana');
    await db.registrarVenda(
      clienteId: ana,
      data: DateTime.utc(2026, 12, 1, 15),
      total: 4200,
      observacao: 'Da agenda: batom + brilho',
    );
    await db.registrarVenda(
      clienteId: ana,
      data: DateTime.utc(2026, 12, 2, 15),
      total: 3000,
      pagoAgora: 3000,
      observacao: 'para o aniversário',
      itens: const [
        (
          descricao: 'Creme',
          quantidade: 1,
          precoUnitario: 3000,
          produtoId: null,
        ),
      ],
    );
    await abrir(tester, const VendasScreen());
    expect(find.textContaining('Da agenda: batom + brilho'), findsOneWidget);
    expect(find.textContaining('1× Creme'), findsOneWidget);
    expect(find.textContaining('para o aniversário'), findsNothing);
  });

  testWidgets('apagar venda lançada por engano', (tester) async {
    await db.registrarVenda(
      data: DateTime.utc(2026, 12, 1, 15),
      total: 2500,
      pagoAgora: 2500,
    );
    await abrir(tester, const VendasScreen());
    expect(find.text('Venda sem cliente'), findsOneWidget);

    await tester.tap(find.text('Venda sem cliente'));
    await tester.pumpAndSettle();
    await rolarAte(tester, find.text('Apagar esta venda'));
    await tester.tap(find.text('Apagar esta venda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apagar'));
    await tester.pumpAndSettle();

    expect(find.byType(VendaScreen), findsNothing);
    expect(find.textContaining('Nenhuma venda ainda'), findsOneWidget);
    expect(await db.select(db.vendas).get(), isEmpty);
  });
}
