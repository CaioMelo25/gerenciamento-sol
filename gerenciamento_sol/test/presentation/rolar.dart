import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Rola a lista da tela de cima até `alvo` aparecer de verdade na tela.
/// (A lista é a última ListView: a de baixo é a tela anterior.)
Future<void> rolarAte(WidgetTester tester, Finder alvo) async {
  if (alvo.evaluate().isEmpty) {
    final lista = find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(alvo, 200, scrollable: lista);
  }
  await tester.ensureVisible(alvo);
  await tester.pumpAndSettle();
}
