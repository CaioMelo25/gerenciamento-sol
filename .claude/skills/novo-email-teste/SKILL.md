---
name: novo-email-teste
description: Transforma um e-mail da Natura que o app leu errado (ou um modelo novo de e-mail) em fixture de teste anonimizada e corrige o parser. Use quando um pedido aparecer como "revisar" sem motivo, quando a Natura mudar o e-mail, ou quando o usuário pedir para adicionar um e-mail de teste.
---

# Novo e-mail de teste (fixture) para o parser da Natura

O repositório é **público**. E-mail real só entra no git depois de anonimizado e checado.
Contexto dos formatos: `docs/EMAILS-NATURA.md`. Regras do domínio: `CLAUDE.md`.

## Passos

1. **Achar o e-mail bruto** (fica em `dados-locais/`, fora do git):
   - Se ainda não foi baixado: `python3 tools/exportar_emails.py` (lista assuntos/remetentes) e
     `python3 tools/exportar_emails.py --baixar "<trecho do assunto>"`.
   - Remetente ou assunto novo? Anote em `docs/EMAILS-NATURA.md` antes de seguir.

2. **Anonimizar**:
   `python3 tools/anonimizar_eml.py anonimizar dados-locais/emails/contaN/<arquivo>.eml <modelo>_<aaaa-mm-dd>_<caso>`
   - Se ele recusar por termo proibido ou dado pessoal: NÃO contornar. Ajustar o anonimizador
     (ou rodar `sugerir-termos` e pedir ao usuário para revisar `dados-locais/termos-proibidos.txt`).
   - Conferir: `python3 tools/anonimizar_eml.py checar`.

3. **Gerar o esperado** (implementação independente em Python):
   `python3 tools/gerar_esperado.py` → cria `<fixture>.esperado.json`.
   **Conferir à mão** contra o e-mail (itens, quantidades, preços De/Por, resumo, forma de
   pagamento). Para mostrar ao usuário, gere um PDF do e-mail original na pasta temporária
   (nunca no repositório). Se o Python errar, corrija `tools/gerar_esperado.py` primeiro.

4. **Teste falhando**: `cd gerenciamento_sol && flutter test test/ingestion/parser_natura_test.dart`
   deve falhar no novo arquivo (se passar de primeira, ótimo: o caso já era coberto).

5. **Corrigir o parser** em `gerenciamento_sol/lib/ingestion/` (`parser_natura.dart`,
   `money.dart`, `validacao.dart`, `categorizador.dart`) até tudo passar:
   `flutter analyze && flutter test`.
   - Nunca "consertar" o esperado para bater com o parser sem conferir o e-mail.
   - Produto caiu em "Outros"? Ajuste as regras de `categorizador.dart` (palavras inteiras).

6. **Commit** só com a fixture anonimizada + esperado + correção. O hook
   `tools/hooks/pre-commit` bloqueia dados pessoais (ativo com
   `git config core.hooksPath tools/hooks`).
