"""Levanta e exporta os e-mails da Natura das contas Gmail (Fase 1 do plano).

Uso (na raiz do repositório):
    python3 tools/exportar_emails.py                    # só lista remetentes/assuntos (não baixa nada)
    python3 tools/exportar_emails.py --baixar "pedido"  # baixa .eml cujo assunto contém o texto

Credenciais: lidas de dados-locais/.env (fora do git),
com EMAIL_1/PASS_1, EMAIL_2/PASS_2, ... (senhas de app do Gmail).
Os .eml baixados vão para dados-locais/emails/ — pasta fora do git, com dados pessoais.
"""

import argparse
import email
import imaplib
import re
import sys
import unicodedata
from collections import Counter, defaultdict
from email.header import decode_header, make_header
from email.utils import parseaddr, parsedate_to_datetime
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PASTA_SAIDA = RAIZ / "dados-locais" / "emails"
ARQUIVOS_ENV = [RAIZ / "dados-locais" / ".env"]

# Assuntos que parecem ser de pedido/compra (destacados no levantamento).
PALAVRAS_PEDIDO = re.compile(
    r"pedido|compra|pagamento|aprovad|entreg|enviad|cancel|estorn|boleto|nota fiscal|fatur|pix",
    re.IGNORECASE,
)
LOTE = 400


def carregar_contas():
    for arquivo in ARQUIVOS_ENV:
        if arquivo.exists():
            valores = {}
            for linha in arquivo.read_text().splitlines():
                linha = linha.strip()
                if linha and not linha.startswith("#") and "=" in linha:
                    chave, valor = linha.split("=", 1)
                    valores[chave.strip()] = valor.strip().strip("'\"")
            contas = []
            n = 1
            while f"EMAIL_{n}" in valores:
                if valores.get(f"PASS_{n}"):
                    contas.append((n, valores[f"EMAIL_{n}"], valores[f"PASS_{n}"]))
                n += 1
            return contas
    sys.exit("Crie dados-locais/.env com EMAIL_1/PASS_1, EMAIL_2/PASS_2, ... (senhas de app do Gmail).")


def texto_cabecalho(valor):
    if not valor:
        return ""
    try:
        return str(make_header(decode_header(valor))).strip()
    except Exception:
        return valor.strip()


def normalizar_assunto(assunto):
    """Agrupa assuntos que só mudam em números/nomes (ex.: nº do pedido)."""
    s = re.sub(r"\d+", "#", assunto)
    return re.sub(r"\s+", " ", s).strip()


def pasta_todos_emails(imap):
    """Pasta 'Todos os e-mails' do Gmail (flag \\All), qualquer que seja o idioma."""
    _, linhas = imap.list()
    for linha in linhas:
        texto = linha.decode(errors="replace")
        if "\\All" in texto:
            return texto.rsplit(' "/" ', 1)[-1].strip()
    return "INBOX"


def buscar_uids(imap):
    _, dados = imap.uid("SEARCH", None, '(FROM "natura")')
    return dados[0].split()


def cabecalhos(imap, uids):
    """Gera (uid, remetente, assunto, data) sem marcar nada como lido."""
    for i in range(0, len(uids), LOTE):
        lote = b",".join(uids[i : i + LOTE])
        _, resposta = imap.uid(
            "FETCH", lote, "(BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])"
        )
        for parte in resposta:
            if not isinstance(parte, tuple):
                continue
            uid = re.search(rb"UID (\d+)", parte[0])
            msg = email.message_from_bytes(parte[1])
            try:
                data = parsedate_to_datetime(msg.get("Date"))
            except Exception:
                data = None
            yield (
                uid.group(1) if uid else b"?",
                parseaddr(texto_cabecalho(msg.get("From")))[1].lower(),
                texto_cabecalho(msg.get("Subject")),
                data,
            )


def sem_acento(texto):
    return "".join(
        c for c in unicodedata.normalize("NFD", texto) if unicodedata.category(c) != "Mn"
    ).lower()


def levantar(contas):
    for n, usuario, senha in contas:
        print(f"\n=== Conta {n} ===")
        try:
            imap = imaplib.IMAP4_SSL("imap.gmail.com")
            imap.login(usuario, senha)
        except Exception as erro:
            print(f"  ERRO ao entrar: {erro}")
            continue
        pasta = pasta_todos_emails(imap)
        imap.select(pasta, readonly=True)
        uids = buscar_uids(imap)
        print(f"  Pasta: {pasta} — {len(uids)} e-mails de remetentes com 'natura'")

        por_remetente = Counter()
        grupos = defaultdict(list)
        for _, remetente, assunto, data in cabecalhos(imap, uids):
            por_remetente[remetente] += 1
            grupos[(remetente, normalizar_assunto(assunto))].append(data)
        imap.logout()

        print("  Remetentes:")
        for remetente, qtd in por_remetente.most_common():
            print(f"    {qtd:5d}  {remetente}")

        print("  Assuntos que parecem de pedido (qtd · de → até):")
        outros = 0
        for (remetente, assunto), datas in sorted(grupos.items(), key=lambda g: -len(g[1])):
            if not PALAVRAS_PEDIDO.search(sem_acento(assunto)):
                outros += len(datas)
                continue
            validas = [d for d in datas if d]
            periodo = (
                f"{min(validas):%Y-%m-%d} → {max(validas):%Y-%m-%d}" if validas else "?"
            )
            print(f"    {len(datas):5d}  [{remetente}] {assunto}  ({periodo})")
        print(f"  ({outros} e-mails com outros assuntos — provavelmente promoções)")


def baixar(contas, trecho):
    alvo = sem_acento(trecho)
    for n, usuario, senha in contas:
        imap = imaplib.IMAP4_SSL("imap.gmail.com")
        imap.login(usuario, senha)
        imap.select(pasta_todos_emails(imap), readonly=True)
        destino = PASTA_SAIDA / f"conta{n}"
        destino.mkdir(parents=True, exist_ok=True)
        escolhidos = [
            (uid, data)
            for uid, _, assunto, data in cabecalhos(imap, buscar_uids(imap))
            if alvo in sem_acento(assunto)
        ]
        novos = 0
        for uid, data in escolhidos:
            nome = f"{data:%Y-%m-%d_%H%M}_{uid.decode()}.eml" if data else f"{uid.decode()}.eml"
            arquivo = destino / nome
            if arquivo.exists():
                continue
            _, resposta = imap.uid("FETCH", uid, "(BODY.PEEK[])")
            bruto = next(p[1] for p in resposta if isinstance(p, tuple))
            arquivo.write_bytes(bruto)
            novos += 1
        imap.logout()
        print(f"Conta {n}: {len(escolhidos)} e-mails com '{trecho}', {novos} novos salvos em {destino}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--baixar", metavar="TRECHO_DO_ASSUNTO", help="baixa os .eml cujo assunto contém este texto")
    args = parser.parse_args()
    contas = carregar_contas()
    if args.baixar:
        baixar(contas, args.baixar)
    else:
        levantar(contas)


if __name__ == "__main__":
    main()
