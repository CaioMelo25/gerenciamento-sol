import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../data/relatorios.dart';
import '../../data/resumo.dart';
import '../../providers.dart';
import '../ajustes/ajustes_screen.dart';
import '../clientes/clientes_screen.dart';
import '../comum/mes.dart';
import '../relatorios/compras_do_mes_screen.dart';
import '../relatorios/grafico_categorias.dart';
import '../relatorios/relatorios_screen.dart';
import '../vendas/vendas_screen.dart';
import 'faixa_de_avisos.dart';

const _verde = Color(0xFF15803D);
const _vermelho = Color(0xFFB91C1C);

/// Início: o mês dela em números (definições em docs/PLANO.md).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumo = ref.watch(resumoMesProvider).valueOrNull;
    // ao trocar de mês, não mostrar o lucro do mês anterior enquanto calcula
    final lucroAsync = ref.watch(lucroMesProvider);
    final lucro = lucroAsync.isLoading ? null : lucroAsync.valueOrNull;
    final gastos = ref.watch(gastosPorCategoriaProvider).valueOrNull;

    void abrir(Widget tela) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => tela));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Início',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.people_outline),
            onPressed: () => abrir(const ClientesScreen()),
            tooltip: 'Clientes e fiado',
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => abrir(const VendasScreen()),
            tooltip: 'Vendas',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => abrir(const RelatoriosScreen()),
            tooltip: 'Relatórios',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => abrir(const AjustesScreen()),
            tooltip: 'Configurações',
          ),
        ],
      ),
      floatingActionButton: const BotaoNovaVenda(),
      body: Column(
        children: [
          const FaixaDeAvisos(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                const SeletorDeMes(),
                const SizedBox(height: 12),
                if (resumo == null)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  _CartaoCaixa(resumo),
                  const SizedBox(height: 8),
                  _Par(
                    children: [
                      Expanded(
                        child: CartaoNumero(
                          titulo: 'Gastei',
                          valor: resumo.gastei,
                          detalhe: 'Compras na Natura',
                          cor: _vermelho,
                          aoTocar: () => abrir(const ComprasDoMesScreen()),
                        ),
                      ),
                      Expanded(
                        child: CartaoNumero(
                          titulo: 'Recebi',
                          valor: resumo.recebi,
                          detalhe:
                              'Clientes ${reais(resumo.recebiDeClientes)}\n'
                              'Comissão ${reais(resumo.comissoes)}',
                          cor: _verde,
                        ),
                      ),
                    ],
                  ),
                  _Par(
                    children: [
                      Expanded(
                        child: CartaoNumero(
                          titulo: 'Vendi',
                          valor: resumo.vendi,
                          detalhe: 'Pagas ou não',
                          aoTocar: () => abrir(const VendasScreen()),
                        ),
                      ),
                      Expanded(
                        child: CartaoNumero(
                          titulo: 'A receber',
                          valor: resumo.aReceber,
                          detalhe: 'Fiado de todos os meses',
                          cor: resumo.aReceber > 0 ? _vermelho : null,
                          aoTocar: () => abrir(const ClientesScreen()),
                        ),
                      ),
                    ],
                  ),
                  if (lucro != null) ...[
                    const SizedBox(height: 8),
                    _CartaoLucro(lucro),
                  ],
                ],
                const SizedBox(height: 8),
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => abrir(const ComprasDoMesScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gastos por categoria',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          if (gastos != null) GraficoCategorias(gastos),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Recebi − Gastei: quanto sobrou (ou faltou) de dinheiro no mês.
/// Dois cartões lado a lado, com a mesma altura.
class _Par extends StatelessWidget {
  const _Par({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _CartaoCaixa extends StatelessWidget {
  const _CartaoCaixa(this.resumo);
  final ResumoMes resumo;

  @override
  Widget build(BuildContext context) {
    final caixa = resumo.caixa;
    final cor = caixa >= 0 ? _verde : _vermelho;
    return Card(
      color: caixa >= 0 ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              caixa >= 0 ? 'Sobrou no mês' : 'Faltou no mês',
              style: const TextStyle(fontSize: 18),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                reais(caixa.abs()),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
            ),
            Text(
              'Entrou ${reais(resumo.recebi)} · saiu ${reais(resumo.gastei)}',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

class CartaoNumero extends StatelessWidget {
  const CartaoNumero({
    super.key,
    required this.titulo,
    required this.valor,
    required this.detalhe,
    this.cor,
    this.aoTocar,
  });

  final String titulo;
  final int valor;
  final String detalhe;
  final Color? cor;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(titulo, style: const TextStyle(fontSize: 18)),
                ),
                if (aoTocar != null) const Icon(Icons.chevron_right, size: 20),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                reais(valor),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(detalhe, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    ),
  );
}

class _CartaoLucro extends StatelessWidget {
  const _CartaoLucro(this.lucro);
  final LucroMes lucro;

  @override
  Widget build(BuildContext context) {
    const texto = TextStyle(fontSize: 16);
    Widget linha(String rotulo, String valor) => Row(
      children: [
        Expanded(child: Text(rotulo, style: texto)),
        Text(valor, style: texto),
      ],
    );
    final semVendas = lucro.vendasComProdutos == 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lucro estimado', style: TextStyle(fontSize: 18)),
            if (semVendas)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Para ver o lucro, escolha os produtos ao anotar as vendas.',
                  style: texto,
                ),
              )
            else ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  reais(lucro.lucro),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: lucro.lucro >= 0 ? _verde : _vermelho,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              linha('Vendas com produtos', reais(lucro.vendasComProdutos)),
              linha('− Custo desses produtos', reais(lucro.custo)),
              linha('+ Comissão Natura', reais(lucro.comissoes)),
            ],
            if (lucro.quantasSemProdutos > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  lucro.quantasSemProdutos == 1
                      ? '1 venda sem produtos escolhidos ficou fora desta conta.'
                      : '${lucro.quantasSemProdutos} vendas sem produtos escolhidos '
                            'ficaram fora desta conta.',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
