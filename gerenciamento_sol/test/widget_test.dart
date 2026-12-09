import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/main.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/banco_de_teste.dart';
import 'ingestion/falsos.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  late AppDatabase db;
  setUp(() => db = bancoDeTeste());
  tearDown(() => db.close());

  testWidgets('abre a tela inicial e convida a cadastrar o e-mail', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bancoProvider.overrideWithValue(db),
          cofreProvider.overrideWithValue(CofreEmMemoria()),
          novaCaixaProvider.overrideWithValue(ServidorFalso().novaCaixa),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gerenciamento Sol'), findsOneWidget);
    expect(find.text('Nova venda'), findsOneWidget);
    expect(find.text('Sobrou no mês'), findsOneWidget);
    expect(
      find.text('Cadastre o e-mail da Natura para importar as compras'),
      findsOneWidget,
    );
  });
}
