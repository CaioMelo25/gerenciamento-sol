import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'presentation/home/home_screen.dart';
import 'providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciamento Sol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5A67D8),
          surface: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const BuscaAoAbrir(child: HomePage()),
    );
  }
}

/// Busca pedidos ao abrir o app e ao voltar para ele (se a última busca for antiga).
class BuscaAoAbrir extends ConsumerStatefulWidget {
  const BuscaAoAbrir({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<BuscaAoAbrir> createState() => _BuscaAoAbrirState();
}

class _BuscaAoAbrirState extends ConsumerState<BuscaAoAbrir>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_buscar);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _buscar();
  }

  Future<void> _buscar() async {
    try {
      await ref.read(buscaPedidosProvider.notifier).aoAbrir();
    } on Exception catch (e) {
      // Sem internet etc.: a tela de contas mostra o resultado quando ela buscar.
      debugPrint('Busca ao abrir falhou: $e');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
