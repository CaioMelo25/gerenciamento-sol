# Plano — retomada do Gerenciamento Sol

## Contexto

A mãe do autor é revendedora Natura e não sabe quanto gasta, vende e lucra. A 1ª versão (set/2025) era um app Flutter offline com lançamentos manuais (Drift). Em fev/2026 virou um robô Python que lia os e-mails "Seu pedido foi aprovado!" e gravava no Supabase, e o app passou a ler do Supabase. Ficou pela metade: itens faltando, totais estranhos, telas de histórico/lançamento viraram "em manutenção", e o app deixou de ser offline.

Objetivo: um APK **offline** no celular dela que (1) importa sozinho as compras a partir dos e-mails da Natura, (2) deixa registrar vendas em poucos toques (preço variável, fiado, pagamento parcial) e (3) mostra quanto gastou, recebeu, tem a receber e lucrou.

Decisões já tomadas em out/2026 (mantidas): leitura dos e-mails **no próprio celular** (IMAP), Supabase sai, várias contas Gmail com remoção de pedidos repetidos, vendas com preço variável e fiado, "CONSULTORIA" é comissão recebida em dinheiro e o cashback é abatido do preço (confirmados pela mãe em 2026-12-08).

## Diagnóstico — o que está errado hoje

**Extração (`data-engine/parser.py`, `robot.py`)** — explica os "dados faltando":
1. **Itens somem:** o nome é lido de `colunas[0]`, mas no e-mail as células de preço vêm antes do nome (ver `pedido.pdf`). O nome sai vazio/errado e o filtro `len(nome) > 10` descarta o item.
2. **Preço e quantidade errados:** pega a última coluna (total da linha) como preço e fixa `qtd: 1`; o preço "De" (catálogo) é descartado.
3. **Totais frágeis:** procura palavras ("Subtotal", "Cupom", "Ganho", "Margem") em qualquer `<tr>`, inclusive tabelas que contêm o e-mail inteiro; a última que casar sobrescreve. O remendo `frete == subtotal → 0` é sintoma disso.
4. **Números ≥ R$ 1.000:** o e-mail mistura `R$ 55,93` e `309.59`; algo como `1,234.56` vira 1.23456.
5. **Decodificação:** `.decode()` assume UTF-8 (e-mail em ISO-8859-1 quebra) e só guarda a última parte HTML.
6. **Busca estreita:** só a caixa de entrada e só o assunto "Seu pedido foi aprovado!". Pedidos arquivados, outros modelos de e-mail (pedido de consultora, cancelamento) ficam de fora.
7. **Sem rede de segurança:** não guarda o e-mail original (não dá para reprocessar depois de corrigir o parser), não valida as somas e engole erros com `print`.

**App (`gerenciamento_sol/`)**
- "Entradas" no dashboard = soma da CONSULTORIA (`lib/services/supabase_service.dart:53`), ou seja, conceito errado; vendas reais nunca são registradas.
- Drift foi removido do `pubspec.yaml`, mas `lib/presentation/reports/transaction_detail_screen.dart` ainda importa `data/database.dart` (que não existe).
- `coresCategorias` está em 3 lugares (`lib/core/constants.dart`, `home_screen.dart`, `ranking_screen.dart`); `test/widget_test.dart` é o teste do contador do modelo.
- Android: dois conjuntos de build. O Groovy (`com.example.gerenciamento_sol`, usado no APK de set/2025) e o `.kts` (`com.caioborges.gerenciamento_sol`, fev/2026). O manifesto principal não tem permissão `INTERNET` (APK release não acessa rede).
- **Segurança:** `lib/core/supabase_config.dart` (fora do git) tem uma chave `sb_secret_…`, que dá acesso total ao banco e não pode ir num APK. O repositório é **público** no GitHub, então e-mails reais nunca podem ser commitados.

**Validação já feita com o `pedido.pdf` (17/01/2026):**
Σ(Por×qtd) = 309,59 = SUBTOTAL ✓ e Σ(De×qtd) − DESCONTO + FRETE = 402,20 − 133,91 + 12,99 = 281,28 = TOTAL ✓. CONSULTORIA 80,49 = 26% do subtotal. Essas duas igualdades viram a checagem automática de cada pedido importado (confirmar no corpus da Fase 1).

## Arquitetura recomendada

```
Celular (offline-first)
 ├─ Sincronização (botão "Buscar pedidos" + ao abrir, se última > 6h)
 │    enough_mail (IMAP Gmail, senha de app no flutter_secure_storage)
 │    → guarda e-mail bruto → parser Dart → valida somas → deduplica → grava
 ├─ Drift/SQLite: única fonte de verdade, dinheiro em CENTAVOS (int)
 └─ Telas: Início · Compras · Vendas · Clientes/Fiado · Relatórios · Contas
```

Por que assim: o parser por regras + e-mails de teste reais + checagem das somas é previsível, roda offline e é barato. Gmail API exigiria OAuth com escopo restrito (tokens expiram a cada 7 dias em modo teste). IA exigiria internet e custo, e manda dados dela para fora.

**Esquema Drift (novo, em `lib/data/`)**
- `contas_email` (endereço, uidvalidity, último UID, última sync). A senha fica só no secure storage.
- `emails_brutos` (conta, message_id, uid, data, assunto, html gzip, versao_parser, status `ok|revisar|ignorado`, erro, pedido_id). Unique (conta, message_id).
- `pedidos_compra` (data, subtotal, consultoria, desconto, cashback, frete, total, forma_pgto, impressao_digital UNIQUE, status_validacao)
- `itens_compra` (pedido, produto, qtd, preco_de, preco_por)
- `produtos` (nome_normalizado UNIQUE, nome, categoria — escolha manual da mãe vence a automática); `categorias` (nome, **cor** → acaba com os 3 mapas duplicados)
- `clientes` (nome, telefone); `vendas` (cliente?, data, total, obs); `itens_venda` (venda, produto? opcional, descrição, qtd, preço livre); `pagamentos` (venda, data, valor, forma). Fiado = total − Σ pagamentos.

**Definições dos números (para não repetir o erro da consultoria):**
Gastei = Σ (total − cashback utilizado) dos pedidos · Vendi = Σ vendas · Recebi = Σ pagamentos de clientes + Σ comissões (CONSULTORIA), mostradas em linhas separadas · A receber = Σ saldos de fiado · Caixa do mês = Recebi − Gastei · Lucro estimado = Vendas + comissões − custo efetivo dos itens vendidos. Custo efetivo do item = Por×qtd × ((TOTAL − cashback)/SUBTOTAL), o que rateia frete, desconto extra e cashback.

**Dedup entre contas:** usar número do pedido se existir no HTML (verificar nos e-mails de teste); senão, impressão digital = hash(dia do pedido + total + itens ordenados `nome|qtd|por`). O e-mail repetido é ligado ao pedido existente.

## Fases

### Fase 0 — Ambiente e limpeza
- Salvar este plano em `docs/PLANO.md` (versionado) e criar `CLAUDE.md` (ver seção Claude).
- Instalar Flutter + Android SDK (`local.properties` apontava para `/opt/homebrew/share/flutter` → cask do Homebrew).
- `pubspec.yaml`: tirar `supabase_flutter`; voltar `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider`, `drift_dev`; `flutter pub upgrade --major-versions` e corrigir o que quebrar.
- Apagar `lib/services/supabase_service.dart`, `lib/core/supabase_config.dart`, `models/opportunity_model.dart`/`category_trend_model.dart` (eram das views do Supabase). Trocar `test/widget_test.dart` por um teste de fumaça real.
- Android: manter `.kts` + `com.caioborges.gerenciamento_sol`; apagar `android/app/build.gradle`, `android/build.gradle`, `android/settings.gradle` e `kotlin/com/example/`. O APK antigo não dá para atualizar de qualquer jeito: a chave debug que o assinou não existe mais nesta máquina (`~/.android` ausente). O novo app instala ao lado. Adicionar `INTERNET` no `AndroidManifest.xml` principal e trocar o nome exibido para "Gerenciamento Sol".
- Criar keystore de release (fora do repo) + `android/key.properties` (gitignored) + `signingConfigs.release`. **Backup da keystore e senhas em 2 lugares**: sem ela, não há como atualizar o app no celular dela.
- Revogar a chave secreta e apagar o projeto Supabase (os dados se refazem a partir dos e-mails).

### Fase 1 — E-mails de teste e parser em Dart (o coração do projeto)
- `tools/exportar_emails.py`: reaproveita o loop IMAP de `data-engine/robot.py` e o `.env` atual. (a) Lista **todos os assuntos** de remetentes Natura nas 3 contas, em todas as pastas (`[Gmail]/Todos os e-mails`), para descobrir os modelos de e-mail que faltavam. (b) Salva `.eml` brutos em `dados-locais/` (gitignored).
- `tools/anonimizar_eml.py`: troca nome, e-mails, endereço, telefone e tokens de links; grava em `gerenciamento_sol/test/fixtures/emails/`. Um **pre-commit hook** (`tools/hooks/pre-commit`) bloqueia commit se achar termos de `dados-locais/termos-proibidos.txt`.
- Parser em Dart puro (sem Flutter, testável rápido) em `lib/ingestion/`:
  - `money.dart`: "R$ 1.234,56" / "309.59" / "1,234.56" → centavos.
  - `parser_natura.dart`: enough_mail decodifica MIME/charset; `package:html` monta o DOM; acha a tabela do "Resumo do seu pedido" pelo cabeçalho; lê por item nome + De + Por + qtd; resumo por rótulo normalizado (sem acento, sem "(R$)"). Devolve `PedidoExtraido` + avisos; um parser por modelo de e-mail descoberto.
  - `validacao.dart`: as duas igualdades (tolerância 1 centavo/item). Falhou → `revisar`, nunca grava número errado calado.
  - `categorizador.dart`: porta `mapear_categoria` de `parser.py` com **limite de palavra**, porque hoje "base" casa com "à base de" e "una" com "fortuna".
- Testes golden: cada `X.eml` tem um `X.esperado.json` **conferido à mão contra o e-mail**; o teste percorre a pasta e também confere as igualdades. Meta: 20–30 e-mails cobrindo todas as contas e modelos.
- `data-engine/` é removido ao final da fase (vira `tools/`).

### Fase 2 — Banco local
- `lib/data/database.dart` + tabelas acima; categorias semeadas a partir de `lib/ingestion/categorizador.dart` (Perfumes, Corpo, Sabonetes, Cabelos, Maquiagens, Rosto, Infantil, Presentes, Amostras, Embalagens, Outros) com cor.
- Consultas como streams (padrão do Drift antigo em `git show 1ac4d13:gerenciamento_sol/lib/data/database.dart`, ex. `watchDashboardData`).
- Migrações versionadas desde já (schema dumps + testes de migração do `drift_dev`). Cada atualização do APK tem que preservar os dados dela.

**Feito (dez/2026):** esquema v1 em `lib/data/tabelas.dart`; `Importador` (.eml → e-mail guardado
compactado + pedido, numa transação; repetido entre contas é ligado ao pedido existente pela
impressão digital); pedido `cancelado` sai do gasto e das comissões; gasto por categoria rateia
(total − cashback) entre os itens pelo maior resto, então soma exatamente o "Gastei"; venda fiado
exige cliente e pagamento não passa do saldo. O teste de esquema (`test/drift/`) falha se uma
tabela mudar sem subir a versão.

### Fase 3 — Sincronização no celular
- `lib/ingestion/imap_sync.dart`: login com senha de app, pasta "Todos os e-mails" (flag `\All`), busca incremental por UID (respeitando UIDVALIDITY), baixa só o novo, grava bruto → parse → valida → dedup numa transação.
- Tela **Contas** (adicionar Gmail + senha de app, testar conexão) e tela **Revisar pedidos** (os `revisar`, com o e-mail renderizado ao lado para corrigir/aceitar).
- "Reprocessar tudo" quando a versão do parser subir (por isso guardamos o bruto).
- Sincronização em segundo plano (`workmanager`) fica opcional, depois que o manual estiver estável.

**Feito (dez/2026):** `CaixaImapGmail` (pasta com flag `\All`, busca `OR FROM "natura" FROM "minhaloja"
SUBJECT "aprovado"` a partir do último UID, `BODY.PEEK[]` sem marcar como lido) atrás da interface
`CaixaDeEmail` (testes usam um servidor falso com as fixtures); progresso salvo a cada e-mail;
UIDVALIDITY novo → relê tudo sem duplicar. Testado contra as 3 contas reais: 70 pedidos (65 ok,
5 revisar), igual ao levantamento em Python; segunda busca vazia. Telas: Contas (adicionar com teste
da senha, remover, buscar agora), Revisar pedido (avisos em palavras simples, números, produtos,
e-mail original em texto, informar cashback, "Está certo" → `conferido`, "foi cancelado"), faixa
de avisos no Início. Busca sozinha ao abrir/voltar ao app se a última tiver mais de 6 h; reprocessa
e-mails de parser antigo sem desfazer o que ela conferiu ou cancelou.
Pendente para a Fase 6: excluir o armazenamento seguro do Auto Backup (senha restaurada não
decifra; hoje o app só pede a senha de novo).

### Fase 4 — Vendas, clientes e fiado (o mínimo de digitação)
- **Venda rápida**: valor total + cliente (opcional) + "pagou tudo / pagou parte / fiado". Itens opcionais, escolhidos da lista de produtos já comprados, com preço livre.
- Clientes/Fiado: quem deve quanto, registrar pagamento com 1 toque.
- Reaproveitar formulário e histórico da versão Drift (`git show 1ac4d13:gerenciamento_sol/lib/presentation/transactions/add_transaction_screen.dart` e `.../history/history_screen.dart`).

**Feito (dez/2026):** Nova venda (valor, cliente opcional, "Pagou tudo / Pagou parte / Fiado",
Dinheiro/PIX/Cartão, produtos opcionais escolhidos entre os já comprados com "Você pagou R$ X na
Natura", soma vira o total, data e anotação). Fiado ou parcial exige cliente, que pode ser
cadastrado na hora. Clientes e fiado: quem deve mais primeiro, total a receber, "Recebi um
pagamento" quita as vendas mais antigas primeiro. Vendas: histórico por mês, detalhe com produtos e
pagamentos, receber e apagar venda lançada por engano. Valor digitado aceita "15", "15,5",
"1.234,56" e "15.50". Sem mudança de esquema (continua v1).

### Fase 5 — Início e relatórios
- Início: Gastei / Vendi / Recebi / A receber do mês + Caixa. Reusar `_FilterCard`, `_DashboardCard` e os gráficos de pizza de `lib/presentation/home/home_screen.dart` e o ranking de `ranking_screen.dart`, agora lendo do Drift.
- Lucro estimado, gastos por categoria e estoque estimado (comprado − vendido) quando as vendas tiverem itens.

**Feito (dez/2026):** Início com seletor de mês (‹ › , não passa do mês atual), "Sobrou/Faltou no
mês" (Recebi − Gastei), cartões Gastei (→ Compras do mês), Recebi (clientes + comissão), Vendi
(→ Vendas), A receber (→ Clientes), Lucro estimado e pizza de gastos por categoria com valores.
Compras do mês: categorias e produtos com o gasto real rateado. Relatórios: o ano mês a mês
(totais, barras entrou × saiu, tocar no mês abre o Início nele) e Estoque estimado.
Lucro estimado = vendas com todos os produtos escolhidos da lista − custo médio desses produtos
+ comissão do mês; vendas sem produtos ficam fora da conta e são contadas na tela. Custo médio de
um produto = gasto real rateado ÷ unidades, de todas as compras não canceladas. Estoque = comprado
− vendido (sem amostras grátis); só desconta vendas com produtos escolhidos, então sem isso mostra
tudo o que foi comprado desde 2024. Sem mudança de esquema (continua v1).

### Fase 6 — Backup e entrega
- "Exportar backup" (cópia do SQLite via compartilhar → Drive/WhatsApp) e "Restaurar"; manter Auto Backup do Android ligado. Compras se refazem pelos e-mails, mas vendas e fiado não.
- Build: `flutter build apk --release --split-per-abi` → `app-arm64-v8a-release.apk`.
- 1ª instalação: no cabo (`flutter install`), junto com ela, configurando as contas. Atualizações: mandar o APK por WhatsApp/Drive. Mesmo ID + mesma keystore atualiza por cima sem perder dados. Subir o `version: x.y.z+N` do pubspec a cada entrega.

**Feito (dez/2026):** Configurações (engrenagem no Início): contas de e-mail, cópia de segurança
e versão. "Fazer cópia agora" gera um retrato do banco (`VACUUM INTO`) e abre o compartilhar
(Drive, WhatsApp, Gmail); "Restaurar uma cópia" escolhe o arquivo, confere se é deste app e não
é de versão mais nova, mostra quantas vendas/clientes/pedidos tem e a última venda, e só troca
depois do "Restaurar" (fecha o banco, copia, reabre; o drift migra cópias antigas). Lembrete no
Início quando há vendas e a última cópia tem mais de 30 dias. Auto Backup do Android continua
ligado para o banco, mas as senhas de app ficam fora (`res/xml/backup_rules.xml` e
`data_extraction_rules.xml`); contas sem senha (celular novo, cópia restaurada) aparecem no
Início e na tela de contas, e tocar na conta deixa digitar a senha de novo. Skill
`/entregar-apk` (versão, testes, build, conferência da assinatura, tag, "o que mudou").

## Como trabalhar comigo neste projeto

- **`CLAUDE.md` na raiz (o que mais rende):** propósito, glossário do domínio (De/Por, consultoria, as duas igualdades), comandos (`flutter test`, `dart run build_runner build`, build do APK), regras (dinheiro em centavos; e-mail real nunca no git; UI em PT-BR; mudança no parser começa por um e-mail de teste).
- **Skills de projeto** (`.claude/skills/`):
  - `/novo-email-teste`: o fluxo que vai se repetir. E-mail não lido direito → anonimizar → fixture → JSON esperado conferido → teste falhando → corrigir parser → rodar tudo.
  - `/entregar-apk`: subir versão, rodar testes, build assinado, gerar o texto curto de "o que mudou" para ela. Com `disable-model-invocation: true` (só roda quando você chama).
- **Hook** em `.claude/settings.json`: depois de editar `.dart`, roda `dart format`. O pre-commit de dados pessoais é hook do **git** (vale com ou sem mim).
- **Agentes: não precisa.** O projeto é pequeno; os embutidos (Explore, Plan, `/code-review`) bastam. Reavaliar só se o corpus de e-mails crescer muito.
- **Ritmo:** uma fase por sessão/branch, começando em plan mode; os testes são o critério de pronto; `/code-review` antes de juntar na main.

## Verificação

- `flutter analyze` sem erros; `flutter test` verde. Inclui: golden de todos os e-mails + igualdades; `money.dart` (formatos BR/US, ≥ R$ 1.000); consultas do Drift com banco em memória (`NativeDatabase.memory()`); testes de migração.
- Ponta a ponta no emulador/celular de teste: cadastrar conta com senha de app → sincronizar. A contagem de pedidos tem que bater com a busca `from:natura` no Gmail, e zero `revisar` sem explicação. Rodar de novo → nada duplica. Lançar venda fiado + pagamento parcial → números do Início batem com a conta feita à mão. Exportar backup → reinstalar → restaurar.
- Instalar a versão N+1 por cima da N num aparelho de teste e confirmar que os dados ficam.

## O que preciso de você

1. Instalar Flutter + Android Studio/SDK (bloqueia build e testes).
2. Rodar (ou me deixar rodar) o `exportar_emails.py` com o `.env` atual, que gera o corpus da Fase 1.
3. Perguntar à mãe o que é a CONSULTORIA (26% do subtotal). Não bloqueia: até lá aparece "a confirmar".
4. Confirmar se ela tem algo digitado no app antigo que queira manter. Não dá para migrar automaticamente; o app novo instala ao lado.
5. Revogar a chave secreta/apagar o projeto no painel do Supabase.
