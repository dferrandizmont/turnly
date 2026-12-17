#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Festivos locales de 2027 de las nueve comunidades de la lista «a».

    python import_2027_a.py            # reescribe 2027/ES-XX.json y muestra el informe
    python import_2027_a.py --check    # no escribe nada; solo muestra el informe
    python import_2027_a.py --dump     # además vuelca cada fila leída del boletín

Solo biblioteca estándar. Los textos de los boletines están en `_fuentes_2027/`
(carpeta excluida de git) y el índice de municipios (código INE → nombre) en
`app/assets/holidays/municipalities.json`.

Reglas (docs/festivos.md, «Locales revisados a mano»):
- Solo fiestas laborales (`kind: labour`) y solo lo que dice el boletín: no se
  completa ni se inventa un día que no esté publicado.
- Solo municipios: se descartan pedanías, entidades locales menores, EATIM,
  aldeas, parroquias y núcleos. La fila del propio municipio manda; si un
  municipio solo aparece con sus núcleos, se queda fuera y se apunta.
- Los municipios que ya están en el JSON se conservan tal cual (estaban
  revisados a mano); si la extracción da días distintos, se avisa y no se
  cambia nada.
"""
from __future__ import annotations

import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
SRC = HERE / '_fuentes_2027'
OUT = HERE / '2027'
INDEX = HERE.parents[1] / 'assets' / 'holidays' / 'municipalities.json'
YEAR = 2027

REGIONS = ['ES-AN', 'ES-AR', 'ES-AS', 'ES-CB', 'ES-EX', 'ES-GA', 'ES-VC', 'ES-RI', 'ES-IB']

# --------------------------------------------------------------------------
# Fechas
# --------------------------------------------------------------------------

MONTHS = {
    # castellano
    'ENERO': 1, 'FEBRERO': 2, 'MARZO': 3, 'ABRIL': 4, 'MAYO': 5, 'JUNIO': 6,
    'JULIO': 7, 'AGOSTO': 8, 'SEPTIEMBRE': 9, 'SETIEMBRE': 9, 'OCTUBRE': 10,
    'NOVIEMBRE': 11, 'DICIEMBRE': 12,
    # «SEPTEIMBRE» y «SSEPTIEMBRE» son erratas del BOC de Cantabria (núm. 224)
    'SEPTEIMBRE': 9, 'SSEPTIEMBRE': 9,
    # catalán (BOIB)
    'GENER': 1, 'FEBRER': 2, 'MARÇ': 3, 'MAIG': 5, 'JUNY': 6, 'JULIOL': 7,
    'AGOST': 8, 'SETEMBRE': 9, 'OCTUBRE': 10, 'NOVEMBRE': 11, 'DESEMBRE': 12,
}
_MONTH_ALT = '|'.join(sorted(MONTHS, key=len, reverse=True))

# «12 de mayo», «12 mayo», «12 demayo» (errata del BOJA), «12 d'abril» (BOIB)
# y «26 y 27 de julio» (dos días del mismo mes).
DATE_RE = re.compile(
    r'(?<!\d)(\d{1,2})\s*(?:y\s+(\d{1,2})\s*)?(?:de\s*|d[\'’]\s*)?(' + _MONTH_ALT + r')\b',
    re.IGNORECASE,
)

DAYS_IN_MONTH = {1: 31, 2: 28, 3: 31, 4: 30, 5: 31, 6: 30, 7: 31, 8: 31, 9: 30, 10: 31, 11: 30, 12: 31}


def dates_in(text: str) -> list[str]:
    """Fechas ISO (AAAA-MM-DD) que aparecen en `text`, en orden de aparición."""
    out: list[str] = []
    for m in DATE_RE.finditer(text):
        month = MONTHS[m.group(3).upper()]
        for day in (m.group(1), m.group(2)):
            if day is None:
                continue
            d = int(day)
            if d < 1 or d > DAYS_IN_MONTH[month]:
                out.append(f'INVALIDA-{d}-{month:02d}')
                continue
            out.append(f'{YEAR}-{month:02d}-{d:02d}')
    return out


def first_date(text: str):
    return DATE_RE.search(text)


# --------------------------------------------------------------------------
# Nombres: normalización y casación con el índice INE
# --------------------------------------------------------------------------

ARTICLES = {
    'EL', 'LA', 'LOS', 'LAS', 'ELS', 'LES', 'L', 'A', 'O', 'OS', 'AS', 'ES',
    'SA', 'SES', 'LO', 'EN', 'NA',
}


def norm(name: str) -> str:
    """Mayúsculas sin tildes ni puntuación: «Alacant/Alicante» → «ALACANT ALICANTE»."""
    s = unicodedata.normalize('NFKD', name)
    s = ''.join(ch for ch in s if not unicodedata.combining(ch))
    s = s.upper().replace('\u00a0', ' ').replace('\uffff', ' ')
    s = re.sub(r'[^A-Z0-9]+', ' ', s)
    return re.sub(r'\s+', ' ', s).strip()


def key_of(name: str) -> str:
    """Clave de casación: además quita el artículo inicial o pospuesto.

    «El Acebrón», «Acebrón (El)» y «ACEBRÓN, EL» dan la misma clave.
    """
    toks = norm(name).split()
    while len(toks) > 1 and toks[0] in ARTICLES:
        toks = toks[1:]
    while len(toks) > 1 and toks[-1] in ARTICLES:
        toks = toks[:-1]
    return ' '.join(toks)


def load_names() -> dict[str, dict[str, str]]:
    data = json.loads(INDEX.read_text(encoding='utf-8'))['regions']
    return {region: dict(munis) for region, munis in data.items()}


def build_index(names: dict[str, dict[str, str]]) -> dict[str, dict[str, list[str]]]:
    """región → clave → [códigos INE]; clave completa y clave sin artículo."""
    index: dict[str, dict[str, list[str]]] = {}
    for region, munis in names.items():
        table: dict[str, list[str]] = {}
        for code, name in munis.items():
            for part in name.split('/'):  # nombres bilingües: «Alcoi/Alcoy»
                for k in {norm(part), key_of(part)}:
                    if not k:
                        continue
                    table.setdefault(k, [])
                    if code not in table[k]:
                        table[k].append(code)
        index[region] = table
    return index


def candidates(name: str) -> list[str]:
    """Nombres a probar: el del boletín y, si acaba en paréntesis, sin ellos.

    El BOA escribe «Isábena (La Puebla de Roda)» (municipio y capital) y
    «Sotonera (La) (Bolea)»; el INE solo trae el municipio.
    """
    out = [name]
    cur = name.strip()
    while cur.endswith(')'):
        head, sep, _ = cur.rpartition('(')
        if not sep:
            break
        cur = head.strip()
        if cur:
            out.append(cur)
    return out


def lookup(table: dict[str, list[str]], name: str) -> list[str]:
    for cand in candidates(name):
        for k in (norm(cand), key_of(cand)):
            if k and k in table:
                return sorted(table[k])
    return []


def norm_keep(text: str) -> str:
    """Como `norm`, pero conservando «:», «;» y el salto de línea."""
    s = unicodedata.normalize('NFKD', text)
    s = ''.join(ch for ch in s if not unicodedata.combining(ch))
    s = s.upper().replace('\u00a0', ' ').replace('\uffff', ' ')
    s = re.sub(r'[^A-Z0-9:;\n]+', ' ', s)
    s = re.sub(r'[ \t]+', ' ', s)
    return s.strip()


def lookup_prefix(table: dict[str, list[str]], text: str, max_words: int = 9):
    """Prefijo más largo de `text` que casa con un municipio (tabla del BOC).

    Devuelve (código, nombre casado) o (None, None).
    """
    words = text.split()
    for n in range(min(len(words), max_words), 0, -1):
        cand = ' '.join(words[:n])
        codes = lookup(table, cand)
        if codes:
            return codes[0], cand
    return None, None


def lookup_municipality_prefix(table: dict[str, list[str]], name: str):
    """INE que es prefijo del nombre de la fila (BOIB: «Algaida i Randa»).

    Devuelve el código solo si hay exactamente uno.
    """
    words = norm(name).split()
    found: list[str] = []
    for n in range(len(words) - 1, 0, -1):
        cand = ' '.join(words[:n])
        for k in (cand, key_of(cand)):
            if k in table:
                found.extend(table[k])
    found = sorted(set(found))
    return found[0] if len(found) == 1 else None


# --------------------------------------------------------------------------
# Filas leídas de cada boletín
# --------------------------------------------------------------------------

class Row:
    """Una fila del boletín: un municipio (o un núcleo) con sus días."""

    def __init__(self, name: str, days: list[str], province: str | None = None,
                 note: str | None = None, source: str = 's1', kind: str = 'municipio',
                 prefix: bool = False, desc: list[str] | None = None):
        self.name = name
        self.days = days
        self.province = province
        self.note = note
        self.source = source
        self.kind = kind        # 'municipio', 'pedania', 'eatim'
        self.prefix = prefix    # el nombre va seguido del nombre de la fiesta
        self.desc = desc or []

    def __repr__(self) -> str:
        return f'{self.name!r} {self.days} [{self.kind}]'


def read_lines(name: str) -> list[str]:
    return (SRC / name).read_text(encoding='utf-8').split('\n')


# --- ES-AN: BOJA núm. 210, 29.10.2026 ------------------------------------

AN_HEADER = re.compile(
    r'^(00345419|Número 210|página 14189|Boletín Oficial de la Junta de Andalucía'
    r'|BOJA$|Depósito Legal: SE-410|Fiestas locales de Andalucía)'
)
AN_PROVINCES = {'ALMERIA': '04', 'CADIZ': '11', 'CORDOBA': '14', 'GRANADA': '18',
                'HUELVA': '21', 'JAEN': '23', 'MALAGA': '29', 'SEVILLA': '41'}


def parse_an() -> list[Row]:
    rows: list[Row] = []
    started = False
    province = None
    for line in read_lines('ES-AN-s1.raw.txt'):
        s = line.strip()
        if not s or AN_HEADER.match(s):
            continue
        if s == 'A N E X O':
            started = True
            continue
        if not started:
            continue
        toks = s.split()
        if len(toks) > 2 and all(len(t) == 1 for t in toks):  # «A L M E R Í A»
            province = AN_PROVINCES.get(norm(s).replace(' ', ''))
            continue
        m = first_date(s)
        if not m:
            continue
        name = s[:m.start()].strip()
        if not name:
            continue
        rows.append(Row(name, dates_in(s), province))
    return rows


# --- ES-AR: BOA núm. 230, 27.11.2026 -------------------------------------

AR_HEADER = re.compile(
    r'^(BOLETÍN OFICIAL DE ARAGÓN|27 de noviembre de 2026|csv: BOA2026|ANEXO\.?'
    r'|Relación de días festivos|provincia de (Huesca|Teruel|Zaragoza) para el año'
    r'|\d+$)'
)
AR_PROVINCES = {'HUESCA': '22', 'TERUEL': '44', 'ZARAGOZA': '50'}


def parse_ar() -> list[Row]:
    """«- Municipio. 22 de enero y 11 de octubre. San Fabián y San Sebastián.»

    Las pedanías del municipio van con viñeta («•») debajo de su municipio.
    """
    rows: list[Row] = []
    cur: Row | None = None
    province = None
    for line in read_lines('ES-AR-s1.layout.txt'):
        s = line.strip()
        if not s:
            continue
        s = re.sub(r'\s*csv: BOA\d+', '', s)
        if AR_HEADER.match(s):
            m = re.match(r'^provincia de (\w+) para el año', s)
            if m:
                province = AR_PROVINCES[norm(m.group(1))]
            continue
        if s.startswith('- ') or s.startswith('• '):
            if cur is not None:
                rows.append(cur)
            body = s[2:]
            m = first_date(body)
            name = body[:m.start()].strip().rstrip('.').strip() if m else body.strip().rstrip('.')
            cur = Row(name, dates_in(body), province,
                      kind='pedania' if s.startswith('• ') else 'municipio')
        elif cur is not None:
            cur.days += dates_in(s)  # por si un día quedó en la línea siguiente
    if cur is not None:
        rows.append(cur)
    return rows


# --- ES-AS: BOPA núm. 110, 10.6.2026 -------------------------------------

AS_HEADER = re.compile(
    r'^(https://miprincipado\.asturias\.es/bopa|BOLETÍN OFICIAL DEL PRINCIPADO DE ASTURIAS'
    r'|núm\. 110 de 10-vi-2026|Cód\. 2026-04656|Fiestas de carácter Local)'
)


def parse_as() -> list[Row]:
    """Concejo en mayúsculas y debajo un día por línea (con su fiesta)."""
    rows: list[Row] = []
    name_buf: list[str] = []
    cur: Row | None = None
    started = False
    for line in read_lines('ES-AS-s1.raw.txt'):
        s = line.strip()
        if not s or AS_HEADER.match(s):
            if s.startswith('Fiestas de carácter Local'):
                started = True
            continue
        if not started:
            continue
        m = DATE_RE.match(s)
        if m:
            if cur is None:
                cur = Row(' '.join(name_buf), [], '33', desc=[])
                name_buf = []
                rows.append(cur)
            cur.days += dates_in(s)
            cur.desc.append(s[m.end():].strip())
            continue
        if not any(c.islower() for c in s) and any(c.isalpha() for c in s):
            cur = None
            name_buf.append(s)
            continue
        if cur is not None and cur.desc:
            cur.desc[-1] += ' ' + s
    return [r for r in rows if r.days]


# --- ES-CB: BOC núm. 224, 20.11.2026 -------------------------------------

CB_HEADER = re.compile(
    r'^(Boletín Oficial de Cantabria|boc\.cantabria\.es|Pág\. \d+|VIERNES, 20 DE NOVIEMBRE'
    r'|CVE-2026-9104|\d+/\d+|Calendario Fiestas|Nacionales, Autonómicas y|Locales$|2027$'
    r'|Consejería de Industria|Innovación y Comercio|DIRECCIÓN GENERAL DE TRABAJO'
    r'|ECONOMÍA SOCIAL|Servicio de Relaciones|C/ Hernán Cortés|Teléfono 942|ANEXO$'
    r'|FIESTAS NACIONALES|DIA FECHA|FIESTAS LOCALES|AYUNTAMIENTO FESTIVIDAD|2026/9104)'
)
CB_MONTH = re.compile(r'^(?:' + _MONTH_ALT + r')$', re.IGNORECASE)


def parse_cb() -> list[Row]:
    """Tabla AYUNTAMIENTO | FESTIVIDAD | DÍA | MES leída del `raw`.

    Cada fila acaba en dos líneas de día y dos de mes; delante van el nombre
    del ayuntamiento (a veces en dos líneas y seguido del nombre de la fiesta
    en la misma línea), por lo que el nombre se casa por prefijo.
    """
    lines = [l.strip() for l in read_lines('ES-CB-s1.raw.txt')]
    rows: list[Row] = []
    buf: list[str] = []
    started = False
    i = 0
    while i < len(lines):
        s = lines[i]
        if not s:
            i += 1
            continue
        if CB_HEADER.match(s):
            if s.startswith('AYUNTAMIENTO FESTIVIDAD'):
                started = True
                buf = []
            i += 1
            continue
        if not started:
            i += 1
            continue
        if re.fullmatch(r'\d{1,2}', s):
            j = i
            days: list[str] = []
            while j < len(lines) and re.fullmatch(r'\d{1,2}', lines[j]):
                days.append(lines[j])
                j += 1
            months: list[str] = []
            while j < len(lines) and CB_MONTH.match(lines[j]):
                months.append(lines[j])
                j += 1
            if months and len(days) == len(months):
                rows.append(Row(' '.join(buf), [], '39', prefix=True))
                rows[-1].days = [f'{YEAR}-{MONTHS[m.upper()]:02d}-{int(d):02d}'
                                 for d, m in zip(days, months)]
                buf = []
                i = j
                continue
        buf.append(s)
        i += 1
    return rows


# --- ES-EX: DOE núm. 207, 27.10.2026 -------------------------------------

EX_HEADER = re.compile(
    r'^(NÚMERO \d+|Martes 27 de octubre de 2026|\d{5}$|ANEXO$|Calendario oficial'
    r'|Primero\.|Segundo\.|Mérida, 15 de octubre)'
)


def parse_ex() -> list[Row]:
    """«MUNICIPIO. 9 de febrero y 24 de junio.»"""
    rows: list[Row] = []
    province = None
    started = False
    for line in read_lines('ES-EX-s1.raw.txt'):
        s = line.strip()
        if not s:
            continue
        if s == 'ANEXO':
            started = True
            continue
        if not started:
            continue
        if s.startswith('LA PROVINCIA DE'):
            province = '06' if 'BADAJOZ' in norm(s) else '10'
            continue
        if EX_HEADER.match(s):
            continue
        m = first_date(s)
        if not m:
            continue
        name = s[:m.start()].strip().rstrip('.').strip()
        if not name:
            continue
        rows.append(Row(name, dates_in(s), province))
    return rows


# --- ES-GA: DOG núm. 204, 26.10.2026 (HTML) ------------------------------

GA_RECORD = re.compile(r'^\s*(\d+)\.\s+(.*)$')
GA_PROVINCES = {'A CORUNA': '15', 'LUGO': '27', 'OURENSE': '32', 'PONTEVEDRA': '36'}


def parse_ga() -> list[Row]:
    """«7. Baña, A: 22 de enero, San Vicente; 9 de septiembre, …»"""
    rows: list[Row] = []
    cur: Row | None = None
    province = None
    for line in read_lines('ES-GA-s1.html.txt'):
        s = line.strip()
        if not s:
            continue
        m = GA_RECORD.match(line)
        if m:
            text = m.group(2)
            head, _, rest = text.partition(':')
            cur = Row(head.strip(), dates_in(text), province)
            rows.append(cur)
            continue
        if s.startswith('Provincia:'):
            province = GA_PROVINCES.get(norm(s.split(':', 1)[1]))
            continue
        if cur is not None and re.match(r'^\d{1,2}\s', s):
            cur.days += dates_in(s)
    return rows


# --- ES-VC: DOGV núm. 10508, 4.12.2026 -----------------------------------

VC_FOOTER = re.compile(r'^(Núm\. 10508|CVE: DOGV|ANEXO$|Calendario laboral 2027|Provincia de )')
VC_PROVINCES = {'ALICANTE': '03', 'CASTELLON': '12', 'VALENCIA': '46'}


def parse_vc() -> list[Row]:
    """«AGOST: 3 de marzo, Día de la Vella; 5 de julio, Festividad de …»"""
    rows: list[Row] = []
    cur: Row | None = None
    province = None
    for line in read_lines('ES-VC-s1.raw.txt'):
        s = line.strip().lstrip('\x0c').strip()
        if not s:
            continue
        if s.startswith('Provincia de '):
            province = VC_PROVINCES.get(norm(s[13:]))
            cur = None
            continue
        if VC_FOOTER.match(s):
            continue
        if re.match(r'^[A-ZÀ-ÚÑÜÇ][^:]*:', s):
            if cur is not None:
                rows.append(cur)
            head, _, rest = s.partition(':')
            kind = 'eatim' if 'EATIM' in s.upper() else 'municipio'
            cur = Row(head.strip(), dates_in(rest), province, kind=kind)
        elif cur is not None:
            cur.days += dates_in(s)
    if cur is not None:
        rows.append(cur)
    return rows


# --- ES-RI: BOR núm. 160, 21.8.2026 --------------------------------------

RI_HEADER = re.compile(
    r'^(BOLETÍN OFICIAL DE LA RIOJA|Viernes, 21 de agosto de 2026|III\.OTRAS'
    r'|CONSEJERÍA DE ECONOMÍA|EMPRESA Y TRABAJO|Calendario laboral de fiestas locales'
    r'|202608190124032|Este documento se ha almacenado)'
)


def ri_text() -> str:
    """Texto del BOR con el artefacto U+FFFF entre palabras convertido en espacio."""
    chunks = []
    for line in read_lines('ES-RI-s1.raw.txt'):
        s = line.replace('\uffff', ' ').strip()
        if not s or RI_HEADER.match(s):
            continue
        chunks.append(re.sub(r'\s+', ' ', s))
    return '\n'.join(chunks)


RI_ALIASES: list[str] = []  # nombres del BOR que no están en el índice INE (ninguno hasta ahora)

RI_ARTICLE = r'(?:EL|LA|LOS|LAS|ELS|LES|L|A|O|OS|AS|ES|SA|SES)\s+'


def parse_ri(names: dict[str, str]) -> list[Row]:
    """«Municipio: 3 de agosto (San Esteban) y 8 de septiembre (Virgen …); Larriba: …»

    Cada entrada empieza por el nombre del municipio seguido de dos puntos, al
    principio de una línea o detrás de un punto y coma; las pedanías van
    detrás del punto y coma, en la misma entrada. El texto se normaliza (sin
    tildes) porque el PDF intercala un carácter U+FFFF entre palabras.
    """
    text = norm_keep(ri_text())
    patterns = set()
    for name in list(names.values()) + RI_ALIASES:
        for k in (norm(name), key_of(name)):
            if k:
                patterns.add(k)
    matches: list[tuple[int, int, str]] = []
    for k in patterns:
        body = r'\s+'.join(re.escape(tok) for tok in k.split())
        rx = r'(?:^|;|\n)\s*(?:' + RI_ARTICLE + r')?' + body + r'\s*:'
        for m in re.finditer(rx, text):
            matches.append((m.start(), m.end(), k))
    matches.sort(key=lambda x: (x[0], -(x[1] - x[0])))
    starts: list[tuple[int, int, str]] = []
    last_end = -1
    for s, e, k in matches:
        if s < last_end:
            continue  # dentro de un nombre más largo ya aceptado
        starts.append((s, e, k))
        last_end = e
    rows: list[Row] = []
    for i, (pos, _, _) in enumerate(starts):
        end = starts[i + 1][0] if i + 1 < len(starts) else len(text)
        record = text[pos:end].strip()
        segments = record.split(';')
        head, _, rest = segments[0].partition(':')
        days = dates_in(rest)
        if not days:
            continue
        rows.append(Row(head.strip(), days, '26'))
        for seg in segments[1:]:
            seg = seg.strip()
            if ':' not in seg:
                continue
            phead, _, prest = seg.partition(':')
            pdays = dates_in(prest)
            if pdays:
                rows.append(Row(phead.strip(), pdays, '26', kind='pedania'))
    return rows


# --- ES-IB: BOIB núm. 122, 29.9.2026 (+ corrección del núm. 142) ---------

IB_HEADER = re.compile(
    r'^(Núm\. \d+|29 de setembre de 2026|7 de novembre de 2026|Fascicle '
    r'|https://www\.caib\.es/eboibfront|Butlletí Oficial de les Illes Balears)'
)
IB_SECTION = re.compile(r'^2\.\d\.\s+Illa d')


def parse_ib() -> list[Row]:
    """«Municipio» solo en una línea y debajo «Núcleo 18 de gener fiesta».

    El nombre de un núcleo puede ocupar varias líneas y los días de una fila
    pueden seguir en la línea siguiente (salto de página).
    """
    rows: list[Row] = []
    pending: list[str] = []
    started = False
    for line in read_lines('ES-IB-full.raw.txt'):
        s = line.strip()
        if not s or IB_HEADER.match(s):
            continue
        if IB_SECTION.match(s):
            started = True
            pending = []
            continue
        if not started:
            continue
        m = first_date(s)
        if m and s[:m.start()].strip():
            rows.append(Row(s[:m.start()].strip(), dates_in(s), '07'))
            pending = []
        elif m:
            if pending:
                rows.append(Row(' '.join(pending), dates_in(s), '07'))
                pending = []
            elif rows:
                rows[-1].days += dates_in(s)
        else:
            pending.append(s)
    return rows


# --------------------------------------------------------------------------
# Excepciones y correcciones
# --------------------------------------------------------------------------

# Excepciones de nombre: el boletín no escribe el nombre como el índice INE.
# (región, nombre en el boletín normalizado) → (código INE, motivo).
# La clave se compara con el principio del texto de la fila, de modo que en el
# BOC de Cantabria (nombre y fiesta en la misma línea) basta con el municipio.
EXCEPTIONS: dict[tuple[str, str], tuple[str, str]] = {
    # --- Andalucía (BOJA): el índice INE trae el nombre corto ---
    ('ES-AN', 'ZAHARA DE LA SIERRA'): ('11042', 'el INE lo llama «Zahara»'),
    ('ES-AN', 'DOMINGO PEREZ'): ('18915', 'el INE lo llama «Domingo Pérez de Granada»'),
    ('ES-AN', 'HUETOR SANTILLAN'): ('18099', 'el BOJA omite el «de»: INE «Huétor de Santillán»'),
    ('ES-AN', 'PINAR EL'): ('18910', 'el INE lo llama «El Pinar»; sin el artículo, la clave coincide con «Píñar»'),
    ('ES-AN', 'PINAR'): ('18159', 'el INE lo llama «Píñar»; sin tildes, la clave coincide con «El Pinar»'),
    ('ES-AN', 'POLOPOS LA MAMOLA'): ('18162', 'el INE lo llama «Polopos»'),
    ('ES-AN', 'CORTELAZOR LA REAL'): ('21026', 'el INE lo llama «Cortelazor»'),
    ('ES-AN', 'HORNOS DE SEGURA'): ('23043', 'el INE lo llama «Hornos»'),
    ('ES-AN', 'ALANIS DE LA SIERRA'): ('41002', 'el INE lo llama «Alanís»'),
    # --- Aragón (BOA): el índice INE trae el nombre corto o sin guion ---
    ('ES-AR', 'BINACED VALCARCA'): ('22060', 'el INE lo llama «Binaced»'),
    ('ES-AR', 'BLECUA TORRES'): ('22064', 'el INE lo llama «Blecua y Torres»'),
    ('ES-AR', 'SANTA CILIA DE JACA'): ('22208', 'el INE lo llama «Santa Cilia»'),
    ('ES-AR', 'VERACRUZ BERANUY'): ('22246', 'el INE lo llama «Beranuy» (nombre antiguo, Veracruz)'),
    ('ES-AR', 'VILLANUEVA DE SIJENA'): ('22251', 'el INE lo escribe «Villanueva de Sigena»'),
    ('ES-AR', 'SANTA EULALIA DEL CAMPO'): ('44209', 'el INE lo llama «Santa Eulalia»'),
    ('ES-AR', 'CAMPILLO'): ('50071', 'el INE lo llama «Campillo de Aragón»; es el único municipio de Zaragoza que empieza así'),
    ('ES-AR', 'PLEITAS DE JALON'): ('50212', 'el INE lo llama «Pleitas»'),
    ('ES-AR', 'SAMPER DE SALZ'): ('50233', 'el INE lo llama «Samper del Salz»'),
    ('ES-AR', 'SAN MARTIN DE LA VIRGEN DEL MONCAYO'): ('50234', 'el INE lo llama «San Martín de la Virgen de Moncayo»'),
    ('ES-AR', 'VILLALBA DEL PEREJIL'): ('50286', 'el INE lo llama «Villalba de Perejil»'),
    ('ES-AR', 'VISTABELLA DE HUERVA'): ('50295', 'el INE lo llama «Vistabella»'),
    # --- Cantabria (BOC) ---
    ('ES-CB', 'ARENAS IGUNA'): ('39004', 'el BOC omite el «de»: INE «Arenas de Iguña»'),
    ('ES-CB', 'HDAD CAMPOO DE SUSO'): ('39032', 'el BOC abrevia «Hermandad»: INE «Hermandad de Campoo de Suso»'),
    # --- Galicia (DOG) ---
    ('ES-GA', 'GUNTIN DE PALLARES'): ('27023', 'el INE lo llama «Guntín»'),
    ('ES-GA', 'RUA DE VALDEORRAS A'): ('32072', 'el INE lo llama «A Rúa»'),
    ('ES-GA', 'CANGAS DE MORRAZO'): ('36008', 'el INE lo llama «Cangas»'),
    ('ES-GA', 'TOMILLO'): ('36054', 'el DOG escribe «Tomillo»; el municipio es «Tomiño»'),
    # --- Comunitat Valenciana (DOGV) ---
    ('ES-VC', 'CALLOSA D ENSARRIA'): ('03048', 'el INE lo llama «Callosa d\'en Sarrià»'),
    ('ES-VC', 'POBLA DE TORNESA LA'): ('12094', 'el INE lo llama «Pobla Tornesa, la»'),
}


def match_code(region: str, row: 'Row', table: dict[str, list[str]]) -> list[str]:
    """Códigos INE candidatos de una fila del boletín."""
    n = norm(row.name)
    for (reg, key), (code, _) in EXCEPTIONS.items():
        if reg == region and (n == key or n.startswith(key + ' ')):
            return [code]
    if row.prefix:
        code, _ = lookup_prefix(table, row.name)
        return [code] if code else []
    codes = lookup(table, row.name)
    if not codes and region == 'ES-IB':
        # «Algaida i Randa»: la fila del municipio con su núcleo
        code = lookup_municipality_prefix(table, row.name)
        codes = [code] if code else []
    return codes

# Corrección del BOIB núm. 142 (7.11.2026) a la resolución del núm. 122.
IB_CORRECTIONS = {
    'FORMENTERA': {'days': ['2027-08-05', '2027-12-03'], 'source': 's3',
                   'note': 'corregido por el BOIB núm. 142: 5 de agosto (Santa Maria) en lugar de 25 de julio'},
}

IB_SOURCES = {
    's2': {
        'url': 'https://www.caib.es/sites/calendarilaboral/ca/2027/archivopub.do?ctrl=MCRST402ZI569647&id=569647',
        'ref': "BOIB núm. 122, 29.9.2026 (registro 9716) — Resolució de la consellera de Treball, Funció Pública i Diàleg Social, de 25 de setembre de 2026, per la qual es fa públic el calendari laboral general i local per a l'any 2027 en l'àmbit de les Illes Balears",
        'published': '2026-09-29',
        'retrieved': '2026-12-14',
    },
    's3': {
        'url': 'https://www.caib.es/sites/calendarilaboral/ca/2027/archivopub.do?ctrl=MCRST402ZI574544&id=574544',
        'ref': "BOIB núm. 142, 7.11.2026 (registro 11225) — Resolució de correcció d'un error advertit en la Resolució de 25 de setembre de 2026 (calendari laboral 2027, Illes Balears)",
        'published': '2026-11-07',
        'retrieved': '2026-12-14',
    },
}


# --------------------------------------------------------------------------
# Fusión con el JSON existente y escritura
# --------------------------------------------------------------------------

def render(region: str, entries: dict[str, dict], sources: dict) -> str:
    out = ['{', f'"region":{json.dumps(region)},', f'"year":{YEAR},', '"kind":"labour",', '"sources":{']
    out.append(',\n'.join(
        f'{json.dumps(k)}:{json.dumps(v, ensure_ascii=False, separators=(",", ":"))}'
        for k, v in sources.items()))
    out.append('},')
    out.append('"municipalities":{')
    out.append(',\n'.join(
        f'{json.dumps(code)}:{json.dumps(entries[code], ensure_ascii=False, separators=(",", ":"))}'
        for code in sorted(entries)))
    out.append('}')
    out.append('}')
    return '\n'.join(out) + '\n'


def main() -> int:
    check = '--check' in sys.argv
    dump = '--dump' in sys.argv
    names = load_names()
    index = build_index(names)
    parsers = {
        'ES-AN': lambda: parse_an(),
        'ES-AR': lambda: parse_ar(),
        'ES-AS': lambda: parse_as(),
        'ES-CB': lambda: parse_cb(),
        'ES-EX': lambda: parse_ex(),
        'ES-GA': lambda: parse_ga(),
        'ES-VC': lambda: parse_vc(),
        'ES-RI': lambda: parse_ri(names['ES-RI']),
        'ES-IB': lambda: parse_ib(),
    }

    for region in REGIONS:
        path = OUT / f'{region}.json'
        existing = json.loads(path.read_text(encoding='utf-8'))
        sources = dict(existing['sources'])
        old = existing['municipalities']
        region_names = names[region]
        table = index[region]
        if region == 'ES-IB':
            sources.update(IB_SOURCES)

        rows = parsers[region]()
        if dump:
            for r in rows:
                print(f'  [{region}] {r.name!r} {r.days} prov={r.province} kind={r.kind}')

        matched: dict[str, Row] = {}
        unmatched: list[Row] = []
        for row in rows:
            if row.kind != 'municipio':
                continue
            codes = match_code(region, row, table)
            if not codes:
                unmatched.append(row)
                continue
            if len(codes) > 1 and row.province:
                filtered = [c for c in codes if c.startswith(row.province)]
                codes = filtered or codes
            if len(codes) > 1:
                unmatched.append(row)
                continue
            matched.setdefault(codes[0], row)

        merged = dict(old)
        added = 0
        discrepancies = []
        for code, row in matched.items():
            days = sorted(set(row.days))
            source = row.source
            note = row.note
            corr = IB_CORRECTIONS.get(key_of(row.name)) if region == 'ES-IB' else None
            if corr:
                days = corr['days']
                source = corr['source']
                note = corr['note']
            if code in old:
                if old[code]['days'] != days:
                    discrepancies.append((code, old[code]['days'], days))
                continue
            entry = {'name': region_names[code], 'days': days, 'source': source}
            if note:
                entry['note'] = note
            merged[code] = entry
            added += 1

        if not check:
            path.write_text(render(region, merged, sources), encoding='utf-8')

        missing = [c for c in region_names if c not in merged]
        print(f'== {region}: {len(region_names)} municipios INE · {len(rows)} filas leídas · '
              f'{len(matched)} casadas · {added} nuevas · {len(old)} ya estaban · '
              f'{len(merged)} con días · faltan {len(missing)}')
        for row in unmatched:
            print(f'   SIN CASAR: {row.name!r} {row.days}')
        for code, old_days, new_days in discrepancies:
            print(f'   DISCREPANCIA {code} {region_names[code]}: existente {old_days} ≠ boletín {new_days}')
        for code in missing:
            print(f'   FALTA {code} {region_names[code]}')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
