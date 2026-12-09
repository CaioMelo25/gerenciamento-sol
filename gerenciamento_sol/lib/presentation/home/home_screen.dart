import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/formatos.dart';
import '../../core/tema.dart';
import '../../data/relatorios.dart';
import '../../data/resumo.dart';
import '../../providers.dart';
import '../ajustes/ajustes_screen.dart';
import '../clientes/clientes_screen.dart';
import '../comum/mes.dart';
import '../relatorios/compras_do_mes_screen.dart';
import '../relatorios/grafico_categorias.dart';
import '../relatorios/relatorios_screen.dart';
import '../vendas/nova_venda_screen.dart';
import '../vendas/vendas_screen.dart';
import 'faixa_de_avisos.dart';

/// Início: o mês dela em números (definições em docs/PLANO.md) e os atalhos.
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

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // ícones brancos sobre o verde
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Cabecalho(
              resumo,
              aoAbrirAjustes: () => abrir(const AjustesScreen()),
            ),
            const FaixaDeAvisos(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      textStyle: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: () => abrir(const NovaVendaScreen()),
                    icon: const Icon(Icons.add_shopping_cart, size: 26),
                    label: const Text('Nova venda'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _Atalho(
                        icone: Icons.people_alt_outlined,
                        texto: 'Clientes',
                        aoTocar: () => abrir(const ClientesScreen()),
                      ),
                      const SizedBox(width: 10),
                      _Atalho(
                        icone: Icons.receipt_long_outlined,
                        texto: 'Vendas',
                        aoTocar: () => abrir(const VendasScreen()),
                      ),
                      const SizedBox(width: 10),
                      _Atalho(
                        icone: Icons.bar_chart_rounded,
                        texto: 'Relatórios',
                        aoTocar: () => abrir(const RelatoriosScreen()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (resumo != null) ...[
                    _Par(
                      children: [
                        CartaoNumero(
                          icone: Icons.shopping_bag_outlined,
                          titulo: 'Gastei',
                          valor: resumo.gastei,
                          detalhe: 'Compras na Natura',
                          cor: CoresSol.saiu,
                          aoTocar: () => abrir(const ComprasDoMesScreen()),
                        ),
                        CartaoNumero(
                          icone: Icons.savings_outlined,
                          titulo: 'Recebi',
                          valor: resumo.recebi,
                          detalhe:
                              'Clientes ${reais(resumo.recebiDeClientes)}\n'
                              'Comissão ${reais(resumo.comissoes)}',
                          cor: CoresSol.entrou,
                        ),
                      ],
                    ),
                    _Par(
                      children: [
                        CartaoNumero(
                          icone: Icons.sell_outlined,
                          titulo: 'Vendi',
                          valor: resumo.vendi,
                          detalhe: 'Pagas ou não',
                          cor: CoresSol.floresta,
                          aoTocar: () => abrir(const VendasScreen()),
                        ),
                        CartaoNumero(
                          icone: Icons.hourglass_bottom_rounded,
                          titulo: 'A receber',
                          valor: resumo.aReceber,
                          detalhe: 'Fiado de todos os meses',
                          cor: resumo.aReceber > 0
                              ? CoresSol.mel
                              : CoresSol.floresta,
                          aoTocar: () => abrir(const ClientesScreen()),
                        ),
                      ],
                    ),
                  ],
                  if (lucro != null) _CartaoLucro(lucro),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => abrir(const ComprasDoMesScreen()),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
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
      ),
    );
  }
}

/// Faixa verde do topo: nome do app, mês e quanto sobrou (ou faltou).
class _Cabecalho extends StatelessWidget {
  const _Cabecalho(this.resumo, {required this.aoAbrirAjustes});
  final ResumoMes? resumo;
  final VoidCallback aoAbrirAjustes;

  @override
  Widget build(BuildContext context) {
    final r = resumo;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [CoresSol.floresta, Color(0xFF3F7A5A)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        8,
        22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: CoresSol.melClaro,
                child: Icon(
                  Icons.wb_sunny_rounded,
                  color: CoresSol.mel,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Gerenciamento Sol',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Configurações',
                color: Colors.white,
                iconSize: 28,
                onPressed: aoAbrirAjustes,
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: SeletorDeMes(claro: true),
          ),
          const SizedBox(height: 18),
          if (r == null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          else ...[
            Text(
              r.caixa >= 0 ? 'Sobrou no mês' : 'Faltou no mês',
              style: const TextStyle(fontSize: 18, color: Colors.white70),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                reais(r.caixa.abs()),
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: r.caixa >= 0 ? Colors.white : const Color(0xFFFFD2BF),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pilula(
                  icone: Icons.south_west_rounded,
                  texto: 'Entrou ${reais(r.recebi)}',
                ),
                _Pilula(
                  icone: Icons.north_east_rounded,
                  texto: 'Saiu ${reais(r.gastei)}',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Pilula extends StatelessWidget {
  const _Pilula({required this.icone, required this.texto});
  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 18, color: Colors.white),
        const SizedBox(width: 6),
        Text(
          texto,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}

/// Atalho grande com ícone e nome (mais fácil que ícone sozinho no topo).
class _Atalho extends StatelessWidget {
  const _Atalho({
    required this.icone,
    required this.texto,
    required this.aoTocar,
  });
  final IconData icone;
  final String texto;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: CoresSol.brotos,
                child: Icon(icone, color: CoresSol.floresta, size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                texto,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Dois cartões lado a lado, com a mesma altura.
class _Par extends StatelessWidget {
  const _Par({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: c),
        ],
      ],
    ),
  );
}

class CartaoNumero extends StatelessWidget {
  const CartaoNumero({
    super.key,
    required this.icone,
    required this.titulo,
    required this.valor,
    required this.detalhe,
    required this.cor,
    this.aoTocar,
  });

  final IconData icone;
  final String titulo;
  final int valor;
  final String detalhe;
  final Color cor;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: cor.withValues(alpha: 0.12),
                  child: Icon(icone, color: cor, size: 20),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (aoTocar != null)
                  const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: CoresSol.textoSuave,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                reais(valor),
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: cor,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detalhe,
              style: const TextStyle(fontSize: 14, color: CoresSol.textoSuave),
            ),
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
    Widget linha(String rotulo, String valor) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: texto)),
          Text(valor, style: texto.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
    final semVendas = lucro.vendasComProdutos == 0;
    final cor = lucro.lucro >= 0 ? CoresSol.entrou : CoresSol.saiu;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: CoresSol.melClaro,
                  child: Icon(
                    Icons.auto_graph_rounded,
                    color: CoresSol.mel,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Lucro estimado',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            if (semVendas)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Para ver o lucro, escolha os produtos ao anotar as vendas.',
                  style: TextStyle(fontSize: 16, color: CoresSol.textoSuave),
                ),
              )
            else ...[
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  reais(lucro.lucro),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: cor,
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
                  style: const TextStyle(
                    fontSize: 14,
                    color: CoresSol.textoSuave,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
