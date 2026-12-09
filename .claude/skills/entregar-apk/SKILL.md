---
name: entregar-apk
description: Prepara uma nova versão do APK para o celular da mãe — sobe a versão, roda os testes, gera o APK assinado, confere a assinatura e escreve o "o que mudou" em português simples.
disable-model-invocation: true
---

# Entregar uma versão nova do APK

O app vive só no celular dela. Uma entrega errada pode fazer ela perder dados, então
nenhum passo é pulado. Comandos dentro de `gerenciamento_sol/`, salvo indicação.

## 1. Pré-condições (parar se falhar)

- `git status` limpo, na `main`, e `git pull` em dia.
- `android/key.properties` existe (sem ele o APK sai com a chave de debug e **não atualiza**
  por cima o app dela). Nunca mostrar o conteúdo desse arquivo.
- `git describe --tags --abbrev=0` dá a última entrega (sem tag = primeira entrega).

## 2. Versão

- Ler `version: X.Y.Z+N` do `pubspec.yaml`.
- Primeira entrega (sem tag): manter `1.0.0+1`.
- Senão: `N+1` sempre; `Z+1` para correções, `Y+1` (Z=0) quando há tela ou função nova.
  Perguntar ao usuário só se não for óbvio.
- Se `schemaVersion` em `lib/data/database.dart` mudou desde a última tag: conferir que
  existe `drift_schemas/app/drift_schema_vN.json`, o passo em `onUpgrade` e o teste em
  `test/drift/` (regra do CLAUDE.md). Sem isso, parar.

## 3. Checagens

```bash
flutter analyze
flutter test
```

Qualquer erro: parar e mostrar a saída. Não "consertar" teste para passar.

## 4. Build e assinatura

```bash
flutter build apk --release --split-per-abi
BT=$(ls -d ~/Library/Android/sdk/build-tools/* | tail -1)
$BT/apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk | grep SHA-256
```

O SHA-256 do certificado tem que ser
`f55037fb8826c1fd85d3618ff6b304120d3e12fdde27526a27752b4ec68777ac`
(keystore `~/keystores/gerenciamento-sol.jks`). Diferente = **parar**: o Android recusaria
a atualização e ela teria que desinstalar (perdendo os dados).

Copiar o APK para `../dados-locais/entregas/gerenciamento-sol-X.Y.Z.apk` (pasta fora do git).

## 5. Registrar

- Commit só do `pubspec.yaml`: `chore: versão X.Y.Z+N` (sem Co-Authored-By nem qualquer
  atribuição ao Claude).
- `git tag vX.Y.Z` e `git push origin main --tags`.

## 6. "O que mudou" para ela

A partir de `git log <tag anterior>..HEAD --format=%s` (ou do plano, na primeira entrega),
escrever 3 a 5 linhas curtas em português simples, sem termos técnicos, falando do que ela
vê e faz no app. Exemplo de tom: "Agora dá para anotar quem pagou só uma parte."

## 7. Como entregar (dizer ao usuário)

- **Primeira instalação** (pelo cabo, junto com ela): ligar a depuração USB no celular dela e
  `adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`. Depois, no app,
  cadastrar as contas com **senhas de app novas** ("Gerenciamento Sol") e fazer a primeira busca.
- **Atualizações**: antes, ela faz uma cópia em Configurações > "Fazer cópia agora".
  Mandar o APK pelo WhatsApp (como documento) ou Drive; ela abre e toca em "Atualizar"
  (na primeira vez o Android pede para permitir instalar apps daquele aplicativo).
- **Nunca desinstalar** o app para instalar de novo: apaga as vendas e o fiado.
