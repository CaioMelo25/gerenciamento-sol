# Gerenciamento Sol

App Android **offline** (Flutter) para a mãe do autor, revendedora Natura: importa as
compras a partir dos e-mails de pedido da Natura, registra vendas (preço variável,
fiado, pagamento parcial) e mostra quanto ela gastou, recebeu, tem a receber e lucrou.

Plano completo e fases: `docs/PLANO.md`. Trabalhar uma fase por vez.

## Estrutura

- `gerenciamento_sol/` — app Flutter (Riverpod 2, Drift/SQLite, fl_chart, intl).
  - `lib/data/` — banco Drift: `tabelas.dart` (esquema), `database.dart`, e as extensões
    `compras.dart`, `vendas.dart` (vendas, fiado, pagamentos), `resumo.dart` (números do mês), `relatorios.dart` (rateio por item, custo médio, lucro, ano, estoque), `contas.dart`, `revisao.dart`,
    `backup.dart` (cópia de segurança: gerar, conferir, restaurar), `emana_pay.dart` (relatório do Emana Pay:
    importar, ligar aos pedidos dos e-mails, `comprasQueValem` = base de Gastei e comissão). Esquemas salvos em `drift_schemas/`.
  - `lib/core/datas.dart` — mês e dia sempre no fuso de Brasília.
  - `lib/core/tema.dart` — identidade visual "verde natureza" (`CoresSol`, `temaSol()`); letra Nunito
    embutida em `assets/fonts/` (funciona offline). Usar `CoresSol.entrou`/`saiu` para dinheiro
    que entra/sai, em vez de cores soltas. Ícone: `assets/icon.png` + `icon_foreground.png`
    → `dart run flutter_launcher_icons` (depois desfazer a mudança que ele faz no `project.pbxproj` do iOS).
  - `lib/ingestion/` — parser dos e-mails, `relatorio_emana_pay.dart` (lê o .xlsx do Emana Pay), validação, categorizador, deduplicação,
    `importador.dart` (.eml → banco, reprocessar), `caixa_de_email.dart` (IMAP do Gmail),
    `cofre_senhas.dart` (senhas de app no armazenamento seguro) e `sincronizador.dart`.
  - `lib/presentation/` — telas (`ajustes/`, `contas/`, `revisao/`, `vendas/`, `clientes/`, `relatorios/`, `home/`);
    `comum/campos.dart` tem o campo de valor, a escolha da forma de pagamento e o diálogo de receber; `comum/mes.dart` o seletor de mês. Providers em `lib/providers.dart`.
    Cores das categorias: tabela `categorias` (semeada de `lib/data/categorias_padrao.dart`).
  - `test/fixtures/emails/` — e-mails de teste **anonimizados** + `*.esperado.json`.
  - `test/agenda/` — vendas antigas anotadas à mão na agenda dela (jul–nov/2026): `agenda.dart` lê a
    planilha (`data;cliente;itens;total;pago;anotacao`) e grava no banco; `test/integracao/copia_agenda_test.dart`
    monta com ela a cópia que ela restaura na 1ª instalação ("Restaurar uma cópia"). Só Natura.
- `tools/` — scripts Python (só biblioteca padrão) para baixar, anonimizar e gerar o esperado dos e-mails.
  `tools/hooks/pre-commit` bloqueia dados pessoais (ativar: `git config core.hooksPath tools/hooks`).
- `dados-locais/` — `.env` com as senhas de app, e-mails brutos, `termos-proibidos.txt`,
  `agenda/` (fotos da agenda, `agenda-2026.csv` e a cópia gerada). **Gitignored, nunca commitar.**

## Comandos (rodar dentro de `gerenciamento_sol/`)

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera código do Drift
dart run drift_dev make-migrations                          # após subir schemaVersion
flutter analyze
flutter test
IMAP_REAL=1 flutter test test/integracao                    # busca de verdade nas contas do .env (só contagens)
AGENDA=1 flutter test test/integracao/copia_agenda_test.dart  # cópia com as vendas da agenda → dados-locais/agenda/
flutter build apk --release --split-per-abi                 # APK: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

Entrega de versão nova para o celular dela: `/entregar-apk` (sobe a versão, testa, confere a
assinatura da keystore, gera o "o que mudou"). Nunca pedir para ela desinstalar o app.
Na **1ª instalação**: restaurar a cópia da agenda (`dados-locais/agenda/gerenciamento-sol-copia-*.sqlite`,
por `adb push` para `/sdcard/Download`) **antes** de cadastrar as contas de e-mail — restaurar troca tudo.

## Domínio (e-mail "Seu pedido foi aprovado!" da Natura)

- Cada item tem **De** (preço de catálogo, unitário) e **Por** (preço pago, unitário) e quantidade.
- Resumo: SUBTOTAL, CONSULTORIA, DESCONTO, FRETE, TOTAL. O e-mail mistura formatos
  (`R$ 55,93` nos itens, `309.59` no resumo).
- Invariantes conferidos em todo pedido importado (tolerância de 1 centavo por item):
  - Σ(Por × qtd) = SUBTOTAL
  - Σ(De × qtd) − DESCONTO + FRETE = TOTAL
  - Se falhar → status `revisar`. Nunca gravar número errado em silêncio.
- **CONSULTORIA** (~26–32% do subtotal): comissão que a mãe **recebe em dinheiro**
  (confirmado em 2026-12-08) → entrada "Comissão Natura", separada das vendas a clientes.
- **CASHBACK UTILIZADO** (modelo minhaloja): é abatido do preço. O TOTAL PAGO do e-mail
  **não** o desconta → gasto real do pedido = TOTAL − CASHBACK UTILIZADO.
- Pedidos chegam em várias contas Gmail → deduplicar entre contas (não só por Message-ID).
- Custo efetivo de um item = Por × qtd × ((TOTAL − CASHBACK) / SUBTOTAL) (rateia frete, desconto extra e cashback).
- Detalhes dos modelos de e-mail e armadilhas do parser: `docs/EMAILS-NATURA.md`.
- **Relatório do Emana Pay** ("Exportar Vendas", .xlsx, até 90 dias; ela importa todo mês em Configurações):
  apesar do nome, são os **pedidos dela** (não vendas a clientes). "Valor Total" = TOTAL − CASHBACK do e-mail;
  "Lucro da Venda" = comissão que cai de verdade (≈ CONSULTORIA × 0,867 no Pix, × 0,85 no cartão; Minha Loja ≈ igual).
  Pedido com relatório usa os números do relatório; pedido só no relatório (ex.: conta dela, que o app não lê)
  conta sozinho, sem produtos. Ligação com o e-mail: valor pago (±3 dias) ou, sem dúvida, a comissão.
  O extrato CSV do Emana Pay não tem nome nos Pix: não serve para vendas.

## Regras

- Dinheiro sempre em **centavos (int)**, nunca `double`.
  Valor digitado por ela: `lerReais` (`lib/core/formatos.dart`); `centavos()` de `money.dart` é só
  para os e-mails (lá "15,5" viraria R$ 155).
- O repositório é **público**: e-mail real, nome, endereço, telefone ou senha nunca entram no git.
  Fixtures só depois de anonimizadas.
- Mudança no parser começa por um e-mail de teste (fixture) com o JSON esperado conferido
  à mão; depois o teste falhando; depois a correção.
- Não mudar o `applicationId` (`com.caioborges.gerenciamento_sol`) nem a keystore de release:
  isso impede atualizar o app por cima no celular dela.
- Toda mudança de esquema do Drift vem com migração e teste de migração (os dados dela
  precisam sobreviver às atualizações): subir `schemaVersion`, `make-migrations`, passo em
  `onUpgrade`, teste em `test/drift/`. Nunca renomear valores de enum gravados no banco.
- Textos da interface em português do Brasil, simples e com letra grande.
