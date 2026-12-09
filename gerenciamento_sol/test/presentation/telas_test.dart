import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/contas.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/ingestion/importador.dart';
import 'package:gerenciamento_sol/presentation/contas/adicionar_conta_screen.dart';
import 'package:gerenciamento_sol/presentation/contas/contas_screen.dart';
import 'package:gerenciamento_sol/presentation/revisao/revisao_screen.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../data/banco_de_teste.dart';
import '../ingestion/falsos.dart';
import 'rolar.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  late AppDatabase db;
  late ServidorFalso servidor;
  late CofreEmMemoria cofre;

  setUp(() {
    db = bancoDeTeste();
    servidor = ServidorFalso()
      ..senhas['conta1@example.com'] = 'abcdefghijklmnop'
      ..emails['conta1@example.com'] = {
        for (final (i, e) in fixturesEml().indexed) 10 + i: e,
      };
    cofre = CofreEmMemoria();
  });
  tearDown(() => db.close());

  Widget app(Widget tela) => ProviderScope(
    overrides: [
      bancoProvider.overrideWithValue(db),
      cofreProvider.overrideWithValue(cofre),
      novaCaixaProvider.overrideWithValue(servidor.novaCaixa),
    ],
    child: MaterialApp(home: tela),
  );

  testWidgets('adicionar conta: senha errada avisa; certa salva e busca', (
    tester,
  ) async {
    await tester.pumpWidget(app(const ContasScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma conta ainda'), findsOneWidget);

    await tester.tap(find.text('Adicionar conta'));
    await tester.pumpAndSettle();
    expect(find.byType(AdicionarContaScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'conta1@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'errada');
    await tester.tap(find.text('Testar e salvar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('O Gmail recusou'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'abcd efgh ijkl mnop');
    await tester.tap(find.text('Testar e salvar'));
    await tester.pumpAndSettle();

    expect(find.byType(AdicionarContaScreen), findsNothing);
    expect(find.text(emailQuebravel('conta1@example.com')), findsOneWidget);
    expect(find.textContaining('pedidos novos'), findsOneWidget);
    expect(await db.select(db.pedidosCompra).get(), isNotEmpty);
  });

  testWidgets('revisar: informa o cashback e confere o pedido', (tester) async {
    final conta = await db.adicionarContaEmail('conta1@example.com');
    for (final e in fixturesEml()) {
      await Importador(db).importar(contaId: conta, bruto: e);
    }
    await tester.pumpWidget(app(const RevisaoScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Pedido de '), findsNWidgets(4));

    await tester.tap(find.textContaining('não diz quanto de cashback').first);
    await tester.pumpAndSettle();
    expect(find.text('Revisar pedido'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '15,00');
    await rolarAte(tester, find.text('Está certo'));
    await tester.tap(find.text('Está certo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Pedido de '), findsNWidgets(3));
    final conferido = await (db.select(
      db.pedidosCompra,
    )..where((t) => t.status.equalsValue(StatusCompra.conferido))).getSingle();
    expect(conferido.cashback, 1500);
    expect(await db.contas(), hasLength(1));
  });
}
