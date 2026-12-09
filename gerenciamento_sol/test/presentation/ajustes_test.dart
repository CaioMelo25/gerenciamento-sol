import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/core/formatos.dart';
import 'package:gerenciamento_sol/data/backup.dart';
import 'package:gerenciamento_sol/data/compras.dart';
import 'package:gerenciamento_sol/data/database.dart';
import 'package:gerenciamento_sol/data/vendas.dart';
import 'package:gerenciamento_sol/presentation/ajustes/ajustes_screen.dart';
import 'package:gerenciamento_sol/presentation/contas/adicionar_conta_screen.dart';
import 'package:gerenciamento_sol/presentation/home/home_screen.dart';
import 'package:gerenciamento_sol/providers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../ingestion/falsos.dart';

/// Arquivos de verdade (banco, cópia) precisam de `runAsync` nos testes de tela.
void main() {
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  late Directory pasta;
  late Directory temporaria;
  late CopiaDeSeguranca copias;
  late CofreEmMemoria cofre;
  late ServidorFalso servidor;
  final compartilhados = <File>[];
  File? escolhido;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    pasta = await Directory.systemTemp.createTemp('app');
    temporaria = await Directory.systemTemp.createTemp('tmp');
    copias = CopiaDeSeguranca(
      pastaDoApp: () async => pasta,
      pastaTemporaria: () async => temporaria,
    );
    cofre = CofreEmMemoria();
    servidor = ServidorFalso();
    compartilhados.clear();
    escolhido = null;
  });
  tearDown(() async {
    await pasta.delete(recursive: true);
    await temporaria.delete(recursive: true);
  });

  String caminhoDoBanco() => '${pasta.path}/${CopiaDeSeguranca.nomeDoBanco}';

  /// Banco em arquivo, como no celular (streams fecham na hora, sem timers).
  AppDatabase abrirBanco() => AppDatabase(
    DatabaseConnection(
      NativeDatabase(File(caminhoDoBanco())),
      closeStreamsSynchronously: true,
    ),
  );

  Widget app(Widget tela) => ProviderScope(
    overrides: [
      bancoProvider.overrideWith((ref) {
        final db = abrirBanco();
        ref.onDispose(db.close);
        return db;
      }),
      cofreProvider.overrideWithValue(cofre),
      novaCaixaProvider.overrideWithValue(servidor.novaCaixa),
      copiaDeSegurancaProvider.overrideWithValue(copias),
      compartilharArquivoProvider.overrideWithValue((f) async {
        compartilhados.add(f);
        return true;
      }),
      escolherArquivoProvider.overrideWithValue(() async => escolhido),
      versaoDoAppProvider.overrideWith((ref) async => '1.0.0'),
    ],
    child: MaterialApp(home: tela),
  );

  AppDatabase banco(WidgetTester tester, Type tela) =>
      ProviderScope.containerOf(
        tester.element(find.byType(tela, skipOffstage: false)),
      ).read(bancoProvider);

  /// Deixa o trabalho com arquivos de verdade andar: ele começa no relógio falso
  /// do teste, então alterna espera real e `pump` até a tela sossegar.
  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
      if (find.byType(LinearProgressIndicator).evaluate().isEmpty &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty &&
          i > 15) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, Finder alvo) async {
    await tester.tap(alvo);
    await esperar(tester);
  }

  testWidgets('fazer cópia: gera o arquivo, compartilha e anota a data', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = abrirBanco();
      await db.registrarVenda(
        data: DateTime.now(),
        total: 5000,
        pagoAgora: 5000,
      );
      await db.close();
    });
    await tester.pumpWidget(app(const AjustesScreen()));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nenhuma cópia feita ainda.'), findsOneWidget);
    expect(find.textContaining('versão 1.0.0'), findsOneWidget);

    await tocar(tester, find.text('Fazer cópia agora'));

    expect(compartilhados, hasLength(1));
    expect(
      CopiaDeSeguranca.conferir(compartilhados.single, versaoDoApp: 1).vendas,
      1,
    );
    expect(
      find.text('Última cópia: ${dataCurta(DateTime.now())}.'),
      findsOneWidget,
    );
  });

  testWidgets('restaurar: mostra o que tem na cópia e troca os dados', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = abrirBanco();
      final ana = await db.adicionarCliente('Ana');
      await db.registrarVenda(
        clienteId: ana,
        data: DateTime.utc(2026, 12, 5, 15),
        total: 5000,
      );
      final copia = await copias.gerar(db);
      escolhido = await copia.copy('${temporaria.path}/escolhida.sqlite');
      // depois da cópia: mais uma venda, que a restauração desfaz
      await db.registrarVenda(
        data: DateTime.now(),
        total: 1000,
        pagoAgora: 1000,
      );
      await db.close();
    });

    await tester.pumpWidget(app(const AjustesScreen()));
    await esperar(tester);
    await tocar(tester, find.text('Restaurar uma cópia'));
    expect(find.textContaining('1 vendas, 1 clientes'), findsOneWidget);
    expect(find.textContaining('05/12/2026'), findsOneWidget);

    await tocar(tester, find.text('Restaurar'));
    expect(find.text('Cópia restaurada.'), findsOneWidget);

    final vendas = await tester.runAsync(
      () => banco(
        tester,
        AjustesScreen,
      ).select(banco(tester, AjustesScreen).vendas).get(),
    );
    expect(vendas, hasLength(1));
    expect(vendas!.single.total, 5000);
  });

  testWidgets('restaurar um arquivo errado explica e não mexe em nada', (
    tester,
  ) async {
    escolhido = File('${temporaria.path}/foto.jpg')..writeAsStringSync('oi');
    await tester.pumpWidget(app(const AjustesScreen()));
    await esperar(tester);
    await tocar(tester, find.text('Restaurar uma cópia'));
    expect(find.text('Não dá para restaurar'), findsOneWidget);
    expect(find.textContaining('não é uma cópia'), findsOneWidget);
  });

  testWidgets('Início lembra da cópia quando há vendas e nenhuma cópia', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = abrirBanco();
      await db.registrarVenda(
        data: DateTime.now(),
        total: 5000,
        pagoAgora: 5000,
      );
      await db.close();
    });
    await tester.pumpWidget(app(const HomePage()));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Faça uma cópia de segurança das vendas'), findsOneWidget);
  });

  testWidgets(
    'conta sem senha (cópia restaurada): avisa e deixa digitar de novo',
    (tester) async {
      servidor.senhas['conta1@example.com'] = 'abcdefghijklmnop';
      await tester.runAsync(() async {
        final db = abrirBanco();
        await db.adicionarContaEmail('conta1@example.com');
        await db.close();
      });
      await tester.pumpWidget(app(const HomePage()));
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Digite de novo a senha de app de 1 conta'),
        findsOneWidget,
      );

      await tocar(
        tester,
        find.text('Digite de novo a senha de app de 1 conta'),
      );
      expect(find.textContaining('toque aqui para digitar'), findsOneWidget);
      await tocar(tester, find.textContaining('toque aqui para digitar'));
      expect(find.byType(AdicionarContaScreen), findsOneWidget);
      final email = tester.widget<TextField>(find.byType(TextField).first);
      expect(
        (email.controller!.text, email.readOnly),
        ('conta1@example.com', true),
      );

      await tester.enterText(
        find.byType(TextField).at(1),
        'abcd efgh ijkl mnop',
      );
      await tocar(tester, find.text('Testar e salvar'));

      expect(cofre.senhas['conta1@example.com'], 'abcdefghijklmnop');
      expect(find.byType(AdicionarContaScreen), findsNothing);
      expect(find.textContaining('toque aqui para digitar'), findsNothing);
      final contas = await tester.runAsync(
        () => banco(
          tester,
          HomePage,
        ).select(banco(tester, HomePage).contasEmail).get(),
      );
      expect(contas, hasLength(1)); // não duplicou a conta
    },
  );
}
