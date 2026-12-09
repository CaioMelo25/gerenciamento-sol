import 'dart:typed_data';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'core/datas.dart';
import 'data/backup.dart';
import 'data/contas.dart';
import 'data/database.dart';
import 'data/relatorios.dart';
import 'data/resumo.dart';
import 'data/revisao.dart';
import 'data/vendas.dart';
import 'ingestion/caixa_de_email.dart';
import 'ingestion/cofre_senhas.dart';
import 'ingestion/importador.dart';
import 'ingestion/sincronizador.dart';

/// Banco local, aberto uma vez e fechado junto com o app.
final bancoProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Senhas de app (armazenamento seguro do Android). Nos testes: cofre em memória.
final cofreProvider = Provider<CofreSenhas>((ref) => const CofreSeguro());

/// Como abrir uma caixa de e-mail. Nos testes: servidor falso.
final novaCaixaProvider = Provider<CaixaDeEmail Function()>(
  (ref) => CaixaImapGmail.new,
);

final sincronizadorProvider = Provider<Sincronizador>(
  (ref) => Sincronizador(
    db: ref.watch(bancoProvider),
    cofre: ref.watch(cofreProvider),
    novaCaixa: ref.watch(novaCaixaProvider),
  ),
);

final contasProvider = StreamProvider<List<ContaEmail>>(
  (ref) => ref.watch(bancoProvider).watchContas(),
);

final pedidosParaRevisarProvider = StreamProvider<List<PedidoCompra>>(
  (ref) => ref.watch(bancoProvider).watchPedidosParaRevisar(),
);

class EstadoBusca {
  const EstadoBusca({this.buscando = false, this.ultima});
  final bool buscando;

  /// Resultado da última busca feita com o app aberto (null = nenhuma ainda).
  final List<ResultadoConta>? ultima;
}

/// Busca de pedidos nos e-mails: pelo botão ou sozinha ao abrir o app.
class BuscaPedidos extends Notifier<EstadoBusca> {
  @override
  EstadoBusca build() => const EstadoBusca();

  Future<void> buscar() async {
    if (state.buscando) return;
    state = EstadoBusca(buscando: true, ultima: state.ultima);
    try {
      final resultado = await ref.read(sincronizadorProvider).buscarTodas();
      state = EstadoBusca(ultima: resultado);
    } catch (_) {
      state = EstadoBusca(ultima: state.ultima);
      rethrow;
    }
  }

  /// Ao abrir (ou voltar para) o app: relê e-mails se o parser mudou e busca se
  /// a última busca tem mais de 6 horas. Falhas aparecem na tela de contas.
  Future<void> aoAbrir() async {
    if (state.buscando) return;
    await Importador(ref.read(bancoProvider)).reprocessarAntigos();
    if (await ref.read(sincronizadorProvider).precisaBuscar()) await buscar();
  }
}

final buscaPedidosProvider = NotifierProvider<BuscaPedidos, EstadoBusca>(
  BuscaPedidos.new,
);

// Números do mês e relatórios.

/// Mês mostrado no Início e nas compras do mês (começa no mês atual, em Brasília).
final mesSelecionadoProvider = StateProvider<({int ano, int mes})>(
  (ref) => mesEmBrasilia(),
);

final resumoMesProvider = StreamProvider<ResumoMes>((ref) {
  final m = ref.watch(mesSelecionadoProvider);
  return ref.watch(bancoProvider).watchResumoMes(m.ano, m.mes);
});

final gastosPorCategoriaProvider = StreamProvider<List<GastoCategoria>>((ref) {
  final m = ref.watch(mesSelecionadoProvider);
  return ref.watch(bancoProvider).watchGastosPorCategoria(m.ano, m.mes);
});

final lucroMesProvider = StreamProvider<LucroMes>((ref) {
  final m = ref.watch(mesSelecionadoProvider);
  return ref.watch(bancoProvider).watchLucroMes(m.ano, m.mes);
});

final comprasDoMesProvider = StreamProvider.autoDispose<List<CompraProduto>>((
  ref,
) {
  final m = ref.watch(mesSelecionadoProvider);
  return ref.watch(bancoProvider).watchComprasDoMes(m.ano, m.mes);
});

final anoProvider = StreamProvider.autoDispose.family<List<MesDoAno>, int>(
  (ref, ano) => ref.watch(bancoProvider).watchAno(ano),
);

final estoqueProvider = StreamProvider.autoDispose<List<ItemEstoque>>(
  (ref) => ref.watch(bancoProvider).watchEstoque(),
);

// Vendas, clientes e fiado.

final saldosClientesProvider = StreamProvider<List<SaldoCliente>>(
  (ref) => ref.watch(bancoProvider).watchSaldosClientes(),
);

final clienteProvider = StreamProvider.autoDispose.family<Cliente, int>(
  (ref, id) => ref.watch(bancoProvider).watchCliente(id),
);

/// Vendas de um cliente, ou todas (null).
final vendasProvider = StreamProvider.autoDispose
    .family<List<VendaResumo>, int?>(
      (ref, clienteId) =>
          ref.watch(bancoProvider).watchVendas(clienteId: clienteId),
    );

final vendaProvider = StreamProvider.autoDispose.family<VendaResumo?, int>(
  (ref, id) => ref.watch(bancoProvider).watchVenda(id),
);

final itensDaVendaProvider = StreamProvider.autoDispose
    .family<List<ItemVenda>, int>(
      (ref, id) => ref.watch(bancoProvider).watchItensDaVenda(id),
    );

final pagamentosDaVendaProvider = StreamProvider.autoDispose
    .family<List<Pagamento>, int>(
      (ref, id) => ref.watch(bancoProvider).watchPagamentosDaVenda(id),
    );

// Contas sem senha (celular novo ou cópia restaurada: a senha não vem junto).

final contasSemSenhaProvider = FutureProvider<List<String>>((ref) async {
  final contas = await ref.watch(contasProvider.future);
  final cofre = ref.watch(cofreProvider);
  return [
    for (final c in contas)
      if (await cofre.ler(c.endereco) == null) c.endereco,
  ];
});

// Cópia de segurança.

final copiaDeSegurancaProvider = Provider<CopiaDeSeguranca>(
  (ref) => CopiaDeSeguranca(
    pastaDoApp: getApplicationDocumentsDirectory,
    pastaTemporaria: getTemporaryDirectory,
  ),
);

final ultimaCopiaProvider = FutureProvider<DateTime?>(
  (ref) => ref.watch(copiaDeSegurancaProvider).ultima(),
);

final temVendasProvider = StreamProvider<bool>(
  (ref) => ref.watch(bancoProvider).watchTemVendas(),
);

/// Já há vendas e a última cópia tem mais de 30 dias (ou nunca foi feita).
final lembrarCopiaProvider = Provider<bool>((ref) {
  final ultima = ref.watch(ultimaCopiaProvider);
  final temVendas = ref.watch(temVendasProvider).valueOrNull;
  if (!ultima.hasValue || temVendas == null) return false;
  return precisaLembrarCopia(ultima: ultima.value, temVendas: temVendas);
});

/// Abre o "compartilhar" do Android com o arquivo. true = ela escolheu para onde.
/// Nos testes: substituído.
final compartilharArquivoProvider = Provider<Future<bool> Function(File)>(
  (ref) => (arquivo) async {
    final r = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(arquivo.path, mimeType: 'application/octet-stream')],
        subject: 'Cópia de segurança do Gerenciamento Sol',
      ),
    );
    return r.status != ShareResultStatus.dismissed;
  },
);

/// Deixa ela escolher um arquivo (Drive, Downloads, WhatsApp...) e devolve uma
/// cópia local dele. null = desistiu. Nos testes: substituído.
final escolherArquivoProvider = Provider<Future<File?> Function()>(
  (ref) => () async {
    final escolhido = await FilePicker.pickFile();
    if (escolhido == null) return null;
    final destino = File(
      '${(await getTemporaryDirectory()).path}/copia-para-restaurar.sqlite',
    );
    await destino.writeAsBytes(await escolhido.xFile.readAsBytes());
    return destino;
  },
);

/// Escolhe uma planilha no celular (o relatório do Emana Pay) e devolve o conteúdo.
/// Trocado nos testes.
final escolherPlanilhaProvider = Provider<Future<Uint8List?> Function()>(
  (ref) => () async {
    final escolhido = await FilePicker.pickFile();
    return escolhido == null ? null : await escolhido.xFile.readAsBytes();
  },
);

/// "1.0.0" (o número de build do APK por arquitetura, ex. 2001, não ajuda ela).
final versaoDoAppProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);
