import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/datas.dart';
import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';
import 'package:gerenciamento_sol/presentation/comum/mes.dart';
import 'package:gerenciamento_sol/presentation/home/home_screen.dart';
import 'package:gerenciamento_sol/presentation/relatorios/compras_do_mes_screen.dart';
import 'package:gerenciamento_sol/presentation/relatorios/estoque_screen.dart';
import 'package:gerenciamento_sol/presentation/relatorios/relatorios_screen.dart';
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

  final hoje = mesEmBrasilia();
  final anterior = mesEmBrasilia(
    inicioDoMes(hoje.ano, hoje.mes).subtract(const Duration(days: 1)),
  );
  DateTime dia(({int ano, int mes}) m) =>
      inicioDoMes(m.ano, m.mes).add(const Duration(hours: 12));

  /// Mês atual: gastou 100,00 (comissão 30,00), vendeu 150,00 e recebeu 100,00
  /// na hora (deve 50,00). Mês anterior: gastou 40,00.
  Future<void> popular() async {
    await db.gravarPedido(
      pedidoDeTeste(dia(hoje), [
        ('Kaiak Masculino', 6000),
        ('Batom Faces', 4000),
      ], consultoria: 3000),
    );
    await db.gravarPedido(
      pedidoDeTeste(dia(anterior), [('Batom Faces', 4000)]),
    );
    final ana = await db.adicionarCliente('Ana');
    final kaiak = (await db.select(db.produtos).get())
        .firstWhere((p) => p.nome == 'Kaiak Masculino')
        .id;
    await db.registrarVenda(
      clienteId: ana,
      data: dia(hoje),
      total: 15000,
      pagoAgora: 10000,
      itens: [
        (
          descricao: 'Kaiak',
          quantidade: 1,
          precoUnitario: 15000,
          produtoId: kaiak,
        ),
      ],
    );
  }

  Future<void> abrir(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(db)],
        child: MaterialApp(home: tela),
      ),
    );
    await tester.pumpAndSettle();
  }

  String r(int c) => reais(c);

  testWidgets('Início: números do mês, lucro e categorias', (tester) async {
    await popular();
    await abrir(tester, const HomePage());

    // entrou 100 + 30 de comissão = 130, saiu 100 → sobrou 30
    expect(find.text('Sobrou no mês'), findsOneWidget);
    expect(find.text(r(3000)), findsWidgets);
    expect(find.text(r(13000)), findsWidgets); // recebi
    expect(find.text(r(10000)), findsWidgets); // gastei
    expect(find.text(r(15000)), findsWidgets); // vendi
    expect(find.text(r(5000)), findsOneWidget); // a receber
    await rolarAte(tester, find.text('Lucro estimado'));
    // 150 − 60 (custo do Kaiak) + 30 de comissão
    expect(find.text(r(12000)), findsOneWidget);
    await rolarAte(tester, find.text('Perfumes'));
    expect(find.text('60%'), findsOneWidget);
  });

  testWidgets('mês anterior e próximo; não passa do mês atual', (tester) async {
    await popular();
    await abrir(tester, const HomePage());
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_right).first,
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip('Mês anterior'));
    await tester.pumpAndSettle();
    expect(find.text('Faltou no mês'), findsOneWidget);
    expect(find.text(r(4000)), findsWidgets);
    await rolarAte(tester, find.textContaining('escolha os produtos'));
    expect(find.textContaining('escolha os produtos'), findsOneWidget);
  });

  testWidgets('compras do mês: produtos com o gasto real', (tester) async {
    await popular();
    await abrir(tester, const ComprasDoMesScreen());
    expect(find.text('Gastei ${r(10000)}'), findsOneWidget);
    await rolarAte(tester, find.text('Kaiak Masculino'));
    expect(find.text('1 un · Perfumes'), findsOneWidget);
  });

  testWidgets('relatórios: ano com totais; tocar no mês abre o Início nele', (
    tester,
  ) async {
    await popular();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bancoProvider.overrideWithValue(db)],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Relatórios'));
    await tester.pumpAndSettle();
    expect(find.byType(RelatoriosScreen), findsOneWidget);
    expect(find.text('${hoje.ano}'), findsOneWidget);

    if (anterior.ano == hoje.ano) {
      expect(find.text(r(14000)), findsWidgets); // saiu no ano: 100 + 40
      // tocar no mês anterior volta ao Início mostrando aquele mês
      await rolarAte(tester, find.text(soMes(anterior.mes)));
      await tester.tap(find.text(soMes(anterior.mes)));
      await tester.pumpAndSettle();
      expect(find.byType(RelatoriosScreen), findsNothing);
      expect(find.text(nomeDoMes(anterior.ano, anterior.mes)), findsOneWidget);
      expect(find.text('Faltou no mês'), findsOneWidget);
      await tester.tap(find.byTooltip('Relatórios'));
      await tester.pumpAndSettle();
    }
    await rolarAte(tester, find.text('Estoque estimado'));
    await tester.tap(find.text('Estoque estimado'));
    await tester.pumpAndSettle();
    expect(find.byType(EstoqueScreen), findsOneWidget);
    // Batom: comprou 2, não vendeu; Kaiak: comprou 1, vendeu 1
    expect(find.textContaining('Comprou 2 · vendeu 0'), findsOneWidget);
    expect(find.textContaining('Kaiak'), findsNothing);
  });
}
