import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gerenciamento_sol/ingestion/relatorio_emana_pay.dart';

import 'planilha_falsa.dart';

void main() {
  test('lê o relatório: pago, a receber, cancelado, cartão parcelado', () {
    final linhas = lerRelatorioEmanaPay(
      planilhaXlsx([
        cabecalhoEmanaPay,
        linhaEmanaPay(
          '08/12/2026',
          '100000003',
          'A receber',
          r'R$ 142,17',
          r'R$ 36,97',
        ),
        linhaEmanaPay(
          '04/12/2026',
          '100000002',
          'Cancelado',
          r'R$ 144,84',
          r'R$ 0,00',
          parcelas: '',
        ),
        linhaEmanaPay(
          '27/11/2026',
          '100000001',
          'Pago',
          r'R$ 1.260,56',
          r'R$ 66,45',
          meio: 'Cartão de Crédito',
          parcelas: '5',
        ),
      ]),
    );
    expect(linhas, [
      (
        numero: '100000003',
        data: DateTime.utc(2026, 12, 8, 15),
        valor: 14217,
        lucro: 3697,
        status: StatusEmanaPay.aReceber,
        formaPagamento: 'Pix',
        parcelas: 1,
      ),
      (
        numero: '100000002',
        data: DateTime.utc(2026, 12, 4, 15),
        valor: 14484,
        lucro: 0,
        status: StatusEmanaPay.cancelado,
        formaPagamento: 'Pix',
        parcelas: null,
      ),
      (
        numero: '100000001',
        data: DateTime.utc(2026, 11, 27, 15),
        valor: 126056,
        lucro: 6645,
        status: StatusEmanaPay.pago,
        formaPagamento: 'Cartão de Crédito',
        parcelas: 5,
      ),
    ]);
  });

  test(
    'acha as colunas pelo título, em qualquer ordem, e pula linhas vazias',
    () {
      final linhas = lerRelatorioEmanaPay(
        planilhaXlsx([
          ['Relatório de vendas'],
          [
            'STATUS',
            'Lucro da venda',
            'Valor total',
            'Id do pedido',
            'Data da transacao',
          ],
          ['Pago', '11,92', '38,47', '100000009', '25/11/2026'],
          ['', '', '', '', ''],
        ]),
      );
      expect(linhas.single.numero, '100000009');
      expect((linhas.single.valor, linhas.single.lucro), (3847, 1192));
      expect(linhas.single.formaPagamento, isNull);
    },
  );

  test('arquivo que não é o relatório: explica o que fazer', () {
    final motivo = isA<RelatorioInvalido>().having(
      (e) => e.motivo,
      'motivo',
      contains('Exportar Vendas'),
    );
    expect(
      () => lerRelatorioEmanaPay(Uint8List.fromList(utf8.encode('a;b;c'))),
      throwsA(motivo),
    );
    expect(
      () => lerRelatorioEmanaPay(
        planilhaXlsx([
          ['Nome', 'Telefone'],
          ['Fulana', '1'],
        ]),
      ),
      throwsA(motivo),
    );
  });

  test('linha com dado estranho: diz a linha e o quê', () {
    void falha(List<String> linha, String motivo) => expect(
      () => lerRelatorioEmanaPay(planilhaXlsx([cabecalhoEmanaPay, linha])),
      throwsA(
        isA<RelatorioInvalido>().having(
          (e) => e.motivo,
          'motivo',
          'Linha 2 do relatório: $motivo',
        ),
      ),
    );
    falha(
      linhaEmanaPay('31/02/2026', '1', 'Pago', '10,00', '1,00'),
      'data "31/02/2026" inválida.',
    );
    falha(
      linhaEmanaPay('01/12/2026', '1', 'Estornado', '10,00', '1,00'),
      'situação "Estornado" desconhecida.',
    );
    falha(
      linhaEmanaPay('01/12/2026', '1', 'Pago', 'dez', '1,00'),
      'valor "dez" inválido.',
    );
  });
}
