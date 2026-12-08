"""Gera o resultado esperado (X.esperado.json) de cada fixture de e-mail da Natura.

Uso (na raiz do repositório):
    python3 tools/gerar_esperado.py            # gera para fixtures que ainda não têm .esperado.json
    python3 tools/gerar_esperado.py --todos    # regera todos (cuidado: sobrescreve conferências)

É uma implementação independente do parser em Dart (lib/ingestion/): o teste em Dart compara
o que o app extrai com estes arquivos. Depois de gerar, CONFIRA o JSON contra o e-mail
(itens, quantidades e resumo) antes de commitar. Valores em centavos.
"""

import json
import re
import sys
from email import message_from_bytes, policy
from email.utils import parsedate_to_datetime
from datetime import timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from anonimizar_eml import FIXTURES, textos_html  # noqa: E402

RE_DINHEIRO = re.compile(r"^-?\s*(?:R\$\s*)*-?\s*[\d.,]+$|^GR[ÁA]TIS$", re.IGNORECASE)
RE_QTD = re.compile(r"^\d+$")
ROTULOS = {  # rótulo normalizado -> campo
    "SUBTOTAL": "subtotal",
    "CONSULTORIA": "consultoria",
    "DESCONTO APLICADO": "desconto",
    "DESCONTO": "desconto",
    "CASHBACK UTILIZADO": "cashback",
    "FRETE": "frete",
    "TOTAL PAGO": "total",
    "TOTAL": "total",
}


def centavos(texto):
    """'R$ 1.234,56' / '- R$ R$ 62,18' / '309.59' / '1,234.56' / 'GRÁTIS' -> centavos (int)."""
    s = re.sub(r"R\$|\s|-", "", texto)
    if s.upper() in ("GRÁTIS", "GRATIS"):
        return 0
    ultimo = max(s.rfind(","), s.rfind("."))
    if ultimo >= 0 and len(s) - ultimo - 1 == 2:
        inteiro, frac = re.sub(r"[.,]", "", s[:ultimo]), s[ultimo + 1 :]
    else:
        inteiro, frac = re.sub(r"[.,]", "", s), "00"
    return int(inteiro or "0") * 100 + int(frac)


def rotulo(token):
    """Separa 'TOTAL PAGO: R$ R$ 179,94' em ('total', 'R$ R$ 179,94'); None se não for rótulo."""
    base = re.sub(r"\(R\$\)", "", token).strip()
    for nome in ROTULOS:  # ordem importa: DESCONTO APLICADO antes de DESCONTO
        if base.upper().startswith(nome):
            resto = base[len(nome) :].strip().lstrip(":").strip()
            return ROTULOS[nome], resto
    return None


def extrair(caminho):
    msg = message_from_bytes(Path(caminho).read_bytes(), policy=policy.default)
    html = next(p for p in msg.walk() if p.get_content_type() == "text/html").get_content()
    tokens = textos_html(html)
    modelo = "minhaloja" if "minhaloja" in msg["From"] else "cf"

    itens, avisos = [], []
    resumo = {"subtotal": None, "consultoria": None, "desconto": None, "cashback": None, "frete": None, "total": None}
    formato, marca, i = None, None, 0
    while i < len(tokens):
        t = tokens[i]
        if t.startswith("Resumo do seu pedido"):
            marca = t[len("Resumo do seu pedido") :].strip(" :") or None
            i += 1
            continue
        if t == "Produto" and i + 1 < len(tokens) and tokens[i + 1].startswith("Valor Unitário"):
            cabecalho = []
            i += 1
            while i < len(tokens) and tokens[i] != "Valor (R$)":
                cabecalho.append(tokens[i])
                i += 1
            formato = "de_por" if any("Por" in c for c in cabecalho) else "um_preco"
            i += 1
            # linhas de item: nome, preço(s), qtd, valor
            n_precos = 2 if formato == "de_por" else 1
            while i < len(tokens) and not rotulo(tokens[i]) and not tokens[i].startswith("Resumo do seu pedido"):
                nome = []
                while i < len(tokens) and not RE_DINHEIRO.match(tokens[i]):
                    nome.append(tokens[i])
                    i += 1
                bloco = tokens[i : i + n_precos + 2]
                if len(bloco) < n_precos + 2 or not RE_QTD.match(bloco[n_precos]):
                    avisos.append("linha de item não reconhecida")
                    break
                precos = [centavos(x) for x in bloco[:n_precos]]
                itens.append({
                    "marca": marca,
                    "nome": " ".join(nome),
                    "precoDe": precos[0],
                    "precoPor": precos[-1],
                    "quantidade": int(bloco[n_precos]),
                    "valor": centavos(bloco[n_precos + 1]),
                })
                i += n_precos + 2
            continue
        r = rotulo(t)
        if r and formato:
            campo, resto = r
            if resto and RE_DINHEIRO.match(resto):
                resumo[campo] = centavos(resto)
            elif i + 1 < len(tokens) and RE_DINHEIRO.match(tokens[i + 1]) and not rotulo(tokens[i + 1]):
                resumo[campo] = centavos(tokens[i + 1])
                i += 1
            i += 1
            continue
        if t.startswith("Forma de pagamento"):
            break
        i += 1
    pagamento = None
    if "Forma de pagamento:" in tokens:
        pagamento = tokens[tokens.index("Forma de pagamento:") + 1]

    # Conferências
    if not itens:
        avisos.append("nenhum item encontrado")
    if any(x["precoPor"] * x["quantidade"] != x["valor"] for x in itens):
        avisos.append("valor de uma linha difere de preço × quantidade")
    soma_por = sum(x["precoPor"] * x["quantidade"] for x in itens)
    soma_de = sum(x["precoDe"] * x["quantidade"] for x in itens)
    tolerancia = max(1, len(itens))
    if resumo["subtotal"] is None or abs(soma_por - resumo["subtotal"]) > tolerancia:
        avisos.append("soma dos itens difere do subtotal")
    if resumo["total"] is None or abs(soma_de - (resumo["desconto"] or 0) + (resumo["frete"] or 0) - resumo["total"]) > tolerancia:
        avisos.append("total não fecha com itens − desconto + frete")
    if pagamento and "CASHBACK" in pagamento.upper() and resumo["cashback"] is None:
        avisos.append("pago com cashback, mas o e-mail não informa o valor usado")

    data = parsedate_to_datetime(msg["Date"]).astimezone(timezone.utc)
    return {
        "modelo": modelo,
        "formato": formato,
        "data": data.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "itens": itens,
        **resumo,
        "formaPagamento": pagamento,
        "status": "revisar" if avisos else "ok",
        "avisos": avisos,
    }


def main():
    todos = "--todos" in sys.argv
    for eml in sorted(FIXTURES.glob("*.eml")):
        destino = eml.with_suffix(".esperado.json")
        if destino.exists() and not todos:
            continue
        resultado = extrair(eml)
        destino.write_text(json.dumps(resultado, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"{resultado['status']:7} {len(resultado['itens']):2} itens  {eml.name}  {resultado['avisos'] or ''}")


if __name__ == "__main__":
    main()
