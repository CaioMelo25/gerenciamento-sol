import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:gerenciamento_sol/main.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  testWidgets('abre a tela inicial com os totais do mês', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.text('Controle Financeiro'), findsOneWidget);
    expect(find.text('Entradas'), findsOneWidget);
    expect(find.text('Gastos'), findsOneWidget);
    expect(find.text('Saldo do Mês'), findsOneWidget);
  });
}
