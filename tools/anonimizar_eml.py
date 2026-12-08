"""Anonimiza e-mails da Natura para virarem fixtures de teste (Fase 1 do plano).

Uso (na raiz do repositório):
    python3 tools/anonimizar_eml.py sugerir-termos
        Cria/atualiza dados-locais/termos-proibidos.txt com nomes, e-mails e endereços achados
        nos .eml de dados-locais/emails/. REVISE o arquivo depois (um termo por linha).

    python3 tools/anonimizar_eml.py anonimizar ARQUIVO.eml NOME_DA_FIXTURE
        Grava gerenciamento_sol/test/fixtures/emails/NOME_DA_FIXTURE.eml sem dados pessoais.

    python3 tools/anonimizar_eml.py checar [ARQUIVOS...]
        Falha (código 1) se algum termo proibido aparecer nos arquivos (usado no pre-commit).

O que muda: cabeçalhos pessoais e técnicos saem; nome vira "Cliente"; nome da consultora
("Olá, me chamo …") vira "Consultora"; e-mails viram
cliente@example.com; endereço de entrega vira "Endereço de teste"; links perdem caminho e
parâmetros. O que fica intacto: produtos, preços, resumo, estrutura HTML e codificação.
"""

import re
import sys
import unicodedata
from email import message_from_bytes, policy
from email.utils import getaddresses
from html import escape, unescape
from html.parser import HTMLParser
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
PASTA_EMAILS = RAIZ / "dados-locais" / "emails"
TERMOS = RAIZ / "dados-locais" / "termos-proibidos.txt"
FIXTURES = RAIZ / "gerenciamento_sol" / "test" / "fixtures" / "emails"

CABECALHOS_MANTIDOS = {"from", "subject", "date", "mime-version", "content-type"}
DOMINIOS_NATURA = ("natura.com", "natura.net", "natura.com.br", "minhaloja.com", "example.com")
RE_EMAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
RE_URL = re.compile(r"(https?://[^/\s\"'<>()]+)[^\s\"'<>()]*")
# Partes do endereço que não identificam ninguém sozinhas.
GENERICOS = {"brasilia", "brasília", "df", "distrito federal", "brasil", "site", "app", "lojas", "cliente", "consultora"}


def sem_acento(texto):
    return "".join(
        c for c in unicodedata.normalize("NFD", texto) if unicodedata.category(c) != "Mn"
    ).casefold()


class Textos(HTMLParser):
    """Coleta os nós de texto do HTML, em ordem (sem scripts/estilos)."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.textos, self._ignorar = [], 0

    def handle_starttag(self, tag, attrs):
        if tag in ("style", "script", "title"):
            self._ignorar += 1

    def handle_endtag(self, tag):
        if tag in ("style", "script", "title") and self._ignorar:
            self._ignorar -= 1

    def handle_data(self, data):
        if not self._ignorar and data.strip():
            self.textos.append(re.sub(r"\s+", " ", data).strip())


def textos_html(html):
    parser = Textos()
    parser.feed(html)
    return parser.textos


def partes_texto(msg):
    return [p for p in msg.walk() if p.get_content_type() in ("text/html", "text/plain")]


RE_CONSULTORA = re.compile(r"me chamo\s*(?:<[^>]+>\s*)*([^<]{3,60}?)\s*<", re.IGNORECASE)
RE_OLA = re.compile(r"Olá,?\s*(?:<[^>]+>\s*)*([A-Za-zÀ-ÿ][^<!,]{1,40})", re.IGNORECASE)
RE_CEP = re.compile(r"(?<![\d.,/-])\d{5}-?\d{3}(?![\d.,/-])")
CEPS_NATURA = {"05106-000", "07790-190"}  # endereços da própria Natura no rodapé


def consultoras(msg):
    """Nome da consultora no bloco "Olá, me chamo <b>…</b> e sou da Consultoria Natura"."""
    nomes = set()
    for parte in partes_texto(msg):
        for m in RE_CONSULTORA.finditer(parte.get_content()):
            nomes.add(re.sub(r"\s+", " ", m.group(1)).strip())
    return nomes


def problemas_restantes(texto):
    """Dados pessoais que sobraram, sem depender da lista de termos (rede de segurança)."""
    corpo = texto.split("\r\n\r\n", 1)[-1] if "\r\n\r\n" in texto else texto.split("\n\n", 1)[-1]
    sem_links = RE_URL.sub("", corpo)
    achados = []
    for m in RE_CONSULTORA.finditer(corpo):
        if m.group(1).strip() != "Consultora":
            achados.append("nome da consultora")
    for m in RE_OLA.finditer(corpo):
        palavra = m.group(1).split()[0].strip()
        if palavra not in ("Cliente", "me"):
            achados.append("nome na saudação")
    for e in RE_EMAIL.findall(corpo):
        if not e.lower().endswith(DOMINIOS_NATURA) and not e.lower().endswith("example.invalid"):
            achados.append("e-mail pessoal")
    for cep in RE_CEP.findall(sem_links):
        if cep not in CEPS_NATURA:
            achados.append("CEP")
    if RE_URL.search(corpo) and any(len(m.group(0)) > len(m.group(1)) + 1 for m in RE_URL.finditer(corpo)):
        achados.append("link com caminho/parâmetros")
    return sorted(set(achados))


def dados_pessoais(msg):
    """Nomes, e-mails e linhas de endereço deste e-mail (o que precisa sumir)."""
    nomes, emails, endereco = set(), set(), []
    for campo in ("To", "Delivered-To", "Cc"):
        for nome, endereco_email in getaddresses(msg.get_all(campo, [])):
            if endereco_email:
                emails.add(endereco_email.lower())
            if nome.strip():
                nomes.add(nome.strip())
    html = next((p for p in partes_texto(msg) if p.get_content_type() == "text/html"), None)
    if html is not None:
        textos = textos_html(html.get_content())
        for i, t in enumerate(textos):
            m = re.match(r"Olá,?\s*([^!,]+)", t)
            if m and len(m.group(1).strip()) > 1:
                nomes.add(m.group(1).strip())
            elif t == "Olá," and i + 1 < len(textos):
                nomes.add(textos[i + 1].rstrip("!").strip())
            if t.startswith("Endereço de entrega"):
                endereco = [x for x in textos[i + 1 : i + 3] if not x.startswith("Forma de")]
    return nomes, emails, endereco


def sugerir_termos():
    termos = set()
    for arquivo in sorted(PASTA_EMAILS.rglob("*.eml")):
        msg = message_from_bytes(arquivo.read_bytes(), policy=policy.default)
        nomes, emails, endereco = dados_pessoais(msg)
        termos |= nomes | emails | consultoras(msg)
        termos |= {e.split("@")[0] for e in emails if len(e.split("@")[0]) >= 5}
        for linha in endereco:
            termos.add(linha)
            for pedaco in re.split(r"\s*[,;-]\s*", linha):
                if len(pedaco) >= 4 and re.search(r"[A-Za-zÀ-ÿ]", pedaco) and sem_acento(pedaco) not in GENERICOS:
                    termos.add(pedaco)
                elif re.fullmatch(r"\d{5}-?\d{3}", pedaco):  # CEP
                    termos.add(pedaco)
    termos = {t for t in termos if sem_acento(t) not in GENERICOS}
    existentes = set(ler_termos()) if TERMOS.exists() else set()
    novos = sorted(termos - existentes, key=sem_acento)
    TERMOS.parent.mkdir(parents=True, exist_ok=True)
    with TERMOS.open("a", encoding="utf-8") as f:
        if not existentes:
            f.write("# Termos que NUNCA podem aparecer no repositório (um por linha). Revise e complete.\n")
        for termo in novos:
            f.write(termo + "\n")
    print(f"{len(novos)} termos novos adicionados a {TERMOS} (total {len(existentes) + len(novos)}). Revise o arquivo.")


def ler_termos():
    if not TERMOS.exists():
        sys.exit(f"Crie antes a lista: python3 tools/anonimizar_eml.py sugerir-termos ({TERMOS})")
    return [
        t.strip()
        for t in TERMOS.read_text(encoding="utf-8").splitlines()
        if t.strip() and not t.startswith("#")
    ]


def substituir(texto, alvo, novo):
    """Troca `alvo` (e a versão com entidades HTML) ignorando maiúsculas e espaços variáveis."""
    for variante in {alvo, escape(alvo, quote=False)}:
        padrao = r"(?<!\w)" + r"\s+".join(re.escape(p) for p in variante.split()) + r"(?!\w)"
        texto = re.sub(padrao, novo, texto, flags=re.IGNORECASE)
    return texto


def limpar_corpo(texto, nomes, emails, endereco, termos, nomes_consultora):
    for linha in sorted(endereco, key=len, reverse=True):
        texto = substituir(texto, linha, "Endereço de teste")
    for nome in sorted(nomes_consultora, key=len, reverse=True):
        texto = substituir(texto, nome, "Consultora")
    texto = RE_URL.sub(lambda m: m.group(1) + "/", texto)
    texto = RE_EMAIL.sub(
        lambda m: m.group(0) if m.group(0).lower().endswith(DOMINIOS_NATURA) else "cliente@example.com",
        texto,
    )
    for nome in sorted(nomes, key=len, reverse=True):
        texto = substituir(texto, nome, "Cliente")
    for termo in sorted(termos, key=len, reverse=True):
        texto = substituir(texto, termo, "[removido]")
    return texto


def anonimizar(origem, nome_fixture):
    bruto = Path(origem).read_bytes()
    msg = message_from_bytes(bruto, policy=policy.default)
    for parte in partes_texto(msg):
        if (parte.get_content_charset() or "").lower() != "utf-8" or parte.get("Content-Transfer-Encoding", "").lower() not in ("8bit", "7bit"):
            sys.exit(f"{origem}: parte {parte.get_content_type()} não é UTF-8 8bit — trate este formato antes.")
    nomes, emails, endereco = dados_pessoais(msg)
    termos = ler_termos()

    texto = bruto.decode("utf-8")
    quebra = "\r\n" if "\r\n" in texto else "\n"
    cabecalho, corpo = texto.split(quebra * 2, 1)

    # Cabeçalhos: mantém só os necessários (com suas linhas de continuação) e cria To/Message-ID falsos.
    blocos, atual = [], []
    for linha in cabecalho.split(quebra):
        if linha[:1] in (" ", "\t") and atual:
            atual.append(linha)
        else:
            if atual:
                blocos.append(atual)
            atual = [linha]
    blocos.append(atual)
    mantidos = [b for b in blocos if b[0].split(":", 1)[0].strip().lower() in CABECALHOS_MANTIDOS]
    novos_cabecalhos = [quebra.join(b) for b in mantidos] + [
        "To: Cliente <cliente@example.com>",
        f"Message-ID: <{nome_fixture}@fixture.example.invalid>",
    ]

    nomes_consultora = consultoras(msg)
    corpo = limpar_corpo(corpo, nomes, emails, endereco, termos, nomes_consultora)
    saida = quebra.join(novos_cabecalhos) + quebra * 2 + corpo

    sobras = termos_encontrados(saida, termos + sorted(nomes) + sorted(emails) + endereco + sorted(nomes_consultora))
    if sobras:
        sys.exit(f"{origem}: ainda contém {len(sobras)} termo(s) proibido(s) — nada foi gravado.")
    restantes = problemas_restantes(saida)
    if restantes:
        sys.exit(f"{origem}: ainda contém {', '.join(restantes)} — nada foi gravado.")
    FIXTURES.mkdir(parents=True, exist_ok=True)
    destino = FIXTURES / f"{nome_fixture}.eml"
    destino.write_bytes(saida.encode("utf-8"))
    print(f"ok  {destino.relative_to(RAIZ)}")


def termos_encontrados(texto, termos):
    """Termos presentes no texto como palavras inteiras (ignora acento, maiúsculas, espaços e
    entidades HTML). Palavra inteira evita falso alarme: "una" não casa com "fortuna"."""
    normalizado = re.sub(r"\s+", " ", sem_acento(unescape(texto)))
    achados = set()
    for termo in termos:
        alvo = re.sub(r"\s+", " ", sem_acento(termo)).strip()
        if len(alvo) >= 3 and re.search(r"(?<!\w)" + re.escape(alvo) + r"(?!\w)", normalizado):
            achados.add(termo)
    return sorted(achados)


def checar(arquivos):
    if TERMOS.exists():
        termos = ler_termos()
    else:
        termos = []
        print(f"aviso: {TERMOS} não existe; checando só e-mails, CEPs, nomes e links.")
    alvos = [Path(a) for a in arquivos] if arquivos else sorted(FIXTURES.glob("*"))
    problemas = 0
    for arquivo in alvos:
        if not arquivo.is_file():
            continue
        try:
            texto = arquivo.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        achados = termos_encontrados(texto, termos)
        if achados:
            problemas += 1
            print(f"PROIBIDO: {arquivo} contém {len(achados)} termo(s) da lista de termos proibidos.")
        if arquivo.suffix == ".eml":
            restantes = problemas_restantes(texto)
            if restantes:
                problemas += 1
                print(f"PROIBIDO: {arquivo} contém {', '.join(restantes)}.")
    if problemas:
        sys.exit(1)
    print(f"ok  {len(alvos)} arquivo(s) sem termos proibidos.")


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    comando = sys.argv[1]
    if comando == "sugerir-termos":
        sugerir_termos()
    elif comando == "anonimizar" and len(sys.argv) == 4:
        anonimizar(sys.argv[2], sys.argv[3])
    elif comando == "checar":
        checar(sys.argv[2:])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
