# E-mails da Natura: o que existe e como ler

Levantamento feito em 2026-12-08 com `tools/exportar_emails.py` nas 3 contas Gmail
(pasta "Todos os e-mails"). Os e-mails brutos ficam em `dados-locais/` (fora do git).

## Remetentes e modelos

| Modelo | Remetente | Período | Observação |
|---|---|---|---|
| **cf** | `email@cf.natura.com` | até out/2026 | "Seu pedido foi aprovado! 🎉" — 55 e-mails |
| **minhaloja** | `no-reply@email.minhaloja.com` ("Minha Loja Natura e Avon") | desde set/2026 | mesmo assunto — 15 e-mails; pode ter Natura **e** Avon no mesmo pedido |
| antigo | `email@cf.natura.com` | 2023 | "Uhul! Pagamento confirmado!" — fora do escopo por enquanto |

O robô antigo buscava só `email@cf.natura.com` na caixa de entrada: perdia os pedidos
arquivados e **todos** os do modelo minhaloja.

## Ciclo de vida de um pedido (e-mails por pedido)

| Assunto | Número do pedido | Itens e valores |
|---|---|---|
| "Oba! Recebemos o seu pedido!" (cf) / "Oba! Seu pedido foi realizado!" (minhaloja) | sim | quase nunca |
| **"Seu pedido foi aprovado!"** | **não** | **sim** ← fonte das compras |
| "Seu pedido está a caminho!" | sim | sim no cf (66 de 67), não no minhaloja |
| "Ops! Seu pedido foi cancelado" | sim | não |

- Só o **aprovado** conta como compra (pagamento confirmado).
- Cancelamentos: 14 de 15 foram de pedidos criados e cancelados no mesmo dia **sem aprovação**
  (PIX/boleto não pago) → não afetam nada. Só 1 (nov/2026) veio depois de uma aprovação:
  cancelamento com aprovação anterior → marcar o pedido para revisão, não estornar sozinho.
- Nenhum pedido aprovado se repete entre contas (70 corpos distintos); Message-IDs também não.
  A deduplicação fica como proteção contra reimportar o mesmo e-mail.

## Estrutura do e-mail de aprovado

HTML UTF-8, 8bit, com parte `text/plain` também. Texto da tabela em ordem limpa:

```
Resumo do seu pedido [Natura|Avon]
Produto | Valor Unitário De (R$) | Valor Unitário De Por (R$) | Qtd. | Valor (R$)
<nome> | R$ 106,90 | R$ 74,83 | 1 | R$ 74,83
...
SUBTOTAL (R$) | 195.29            (cf: ponto decimal)  | R$ 179,94      (minhaloja)
CONSULTORIA (R$) | 62.51                                | R$ 46,91
DESCONTO (R$) | 67.61   (às vezes VAZIO)               | DESCONTO APLICADO | - R$ R$ 62,18
                                                       | CASHBACK UTILIZADO | R$ R$ 23,55
FRETE (R$) | 0.00                                      | FRETE | GRÁTIS
TOTAL: R$ 195.29                                       | TOTAL PAGO: R$ R$ 179,94
Forma de pagamento: | PIX | CARTÃO DE CRÉDITO | BOLETO | CASHBACK | CARTÃO DE CRÉDITO (VISA) em 5x
Endereço de entrega: ...   ← dado pessoal: anonimizar nas fixtures
```

Armadilhas para o parser:
- Dois formatos de número no mesmo e-mail (`R$ 74,83` e `195.29`) e "R$ R$" duplicado.
- Rótulo sem valor (`DESCONTO (R$) | FRETE (R$) | 0.00`) — não desalinhar.
- `FRETE | GRÁTIS` = 0. Valor negativo `- R$ R$ 4,98` = desconto de 4,98.
- Pedido minhaloja com **duas tabelas** ("Resumo do seu pedido Natura" e "... Avon") e um resumo só.
- Amostras grátis: item com Por = R$ 0,00.
- 2024-03 (1 e-mail): tabela com **uma** coluna de preço e DESCONTO vazio; total ≠ soma −
  desconto → status `revisar`.

## Conferência (protótipo em Python, 70 aprovados)

- Σ(Por × qtd) = SUBTOTAL e Σ(De × qtd) − DESCONTO + FRETE = TOTAL fecham em **todos** os
  69 e-mails com colunas De/Por, depois de tratar o rótulo vazio e as duas tabelas.
- CONSULTORIA varia de ~26% a ~32% do subtotal (comissão da consultora).
- CASHBACK UTILIZADO aparece em 13 dos 15 pedidos minhaloja (desde 2026-09-03).

## Respostas da mãe (2026-12-08)

1. **CONSULTORIA** é comissão que ela **recebe em dinheiro** → entra como "Comissão Natura".
2. **CASHBACK UTILIZADO** é abatido do preço: o TOTAL PAGO do e-mail não o desconta, então o
   gasto real = TOTAL − CASHBACK. **Confirmado no app da Natura** (pedido de 2026-12-08): e-mail
   com TOTAL PAGO 163,84 e cashback 21,67; o app mostra total 142,17 pago em PIX.

Outras lições do app (mesmo pedido):
- Com cashback, o e-mail diz "Forma de pagamento: CASHBACK" mesmo quando o resto foi pago em
  **PIX** (ou outra forma) → não confiar nesse campo para saber como ela pagou.
- O preço "De" do e-mail não é o de catálogo: o app mostra 75,90 e 45,90 (o e-mail, 55,66 e 29,84).
  O "De" já vem com a promoção do dia; não usar como "preço de catálogo".
- O app mostra o número do pedido; o e-mail de aprovado não.

Em aberto: 4 pedidos do modelo cf (2026-03 a 2026-10) têm forma de pagamento "CASHBACK" sem o
valor usado → entram com o TOTAL e status `revisar`, para ela informar o cashback à mão.
