# Gerenciamento Sol

App Android **offline** (Flutter) para a mãe do Caio, revendedora Natura: importa as
compras a partir dos e-mails de pedido da Natura, registra vendas (preço variável,
fiado, pagamento parcial) e mostra quanto ela gastou, recebeu, tem a receber e lucrou.

Plano completo e fases: `docs/PLANO.md`. Trabalhar uma fase por vez.

## Estrutura

- `gerenciamento_sol/` — app Flutter (Riverpod 2, Drift/SQLite, fl_chart, intl).
  - `lib/data/` — banco Drift (Fase 2).
  - `lib/ingestion/` — leitura IMAP, parser dos e-mails, validação, deduplicação (Fases 1 e 3).
  - `lib/presentation/` — telas. `lib/core/constants.dart` — cores das categorias.
  - `test/fixtures/emails/` — e-mails de teste **anonimizados** + `*.esperado.json`.
- `data-engine/` — robô Python antigo (IMAP + Supabase). Vai virar `tools/` na Fase 1.
- `dados-locais/` — e-mails brutos e dados pessoais. **Gitignored, nunca commitar.**

## Comandos (rodar dentro de `gerenciamento_sol/`)

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera código do Drift
flutter analyze
flutter test
flutter build apk --release --split-per-abi                 # APK: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

## Domínio (e-mail "Seu pedido foi aprovado!" da Natura)

- Cada item tem **De** (preço de catálogo, unitário) e **Por** (preço pago, unitário) e quantidade.
- Resumo: SUBTOTAL, CONSULTORIA, DESCONTO, FRETE, TOTAL. O e-mail mistura formatos
  (`R$ 55,93` nos itens, `309.59` no resumo).
- Invariantes conferidos em todo pedido importado (tolerância de 1 centavo por item):
  - Σ(Por × qtd) = SUBTOTAL
  - Σ(De × qtd) − DESCONTO + FRETE = TOTAL
  - Se falhar → status `revisar`. Nunca gravar número errado em silêncio.
- **CONSULTORIA** (~26% do subtotal): significado ainda não confirmado pela mãe.
  **Não** contar como receita; mostrar à parte como "a confirmar".
- Pedidos chegam em várias contas Gmail → deduplicar entre contas (não só por Message-ID).
- Custo efetivo de um item = Por × qtd × (TOTAL / SUBTOTAL) (rateia frete e desconto extra).

## Regras

- Dinheiro sempre em **centavos (int)**, nunca `double`.
- O repositório é **público**: e-mail real, nome, endereço, telefone ou senha nunca entram no git.
  Fixtures só depois de anonimizadas.
- Mudança no parser começa por um e-mail de teste (fixture) com o JSON esperado conferido
  à mão; depois o teste falhando; depois a correção.
- Não mudar o `applicationId` (`com.caioborges.gerenciamento_sol`) nem a keystore de release:
  isso impede atualizar o app por cima no celular dela.
- Toda mudança de esquema do Drift vem com migração e teste de migração (os dados dela
  precisam sobreviver às atualizações).
- Textos da interface em português do Brasil, simples e com letra grande.
