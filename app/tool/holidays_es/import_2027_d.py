"""Importa los festivos locales de 2027 de Cataluña (DOGC núm. 9816, Ordre EMT/252/2026).

Sin opciones escribe 2027/ES-CT.json; --check no escribe y sale con error si el JSON no coincide con el
boletín; --dump imprime la extracción sin escribir. Solo biblioteca estándar. El texto está en
_fuentes_2027/ (no se versiona): CT-dogc-9816-emt252.layout.txt, de `pdftotext -layout` (Latin-1).

Formato del boletín: una línea por municipio («Nombre, D de mes i D de mes.»), agrupadas por comarca. El
artículo va invertido tras una coma («Pla de Santa Maria, el»). Las líneas con sangría bajo un municipio son
sus agregados o núcleos y nunca son municipios. Un nombre sin días seguido solo de líneas con sangría es un
municipio que da los días por núcleo: se deja fuera. «Proposta no formulada» no lleva entrada.
"""
import argparse
import datetime
import json
import re
import sys
import unicodedata
from pathlib import Path

from import_2027_b import INDEX, YEAR
from import_2027_c import RETRIEVED, render

HERE = Path(__file__).resolve().parent
SOURCE_FILE = HERE / '_fuentes_2027' / 'CT-dogc-9816-emt252.layout.txt'
REGION = 'ES-CT'

CT_SOURCE = {
    'url': 'https://dogc.gencat.cat/ca/document-del-dogc/?documentId=1061695',
    'ref': 'DOGC núm. 9816, 16.12.2026 — ORDRE EMT/252/2026, de 14 de desembre, per la qual s\'estableix el '
           'calendari de festes locals a Catalunya per a l\'any 2027 (CVE-DOGC-A-26349020-2026)',
    'published': '2026-12-16',
    'retrieved': '2026-12-17',
}
assert RETRIEVED  # se importa para fijar el mismo formato que los demás importadores

CA_MONTHS = dict(zip(
    'gener febrer març abril maig juny juliol agost setembre octubre novembre desembre'.split(),
    range(1, 13),
))
MONTH = '|'.join(CA_MONTHS)
DAY = r"(?P<day{n}>\d{{1,2}}) d(?:e|')\s?(?P<month{n}>{months})"
ROW = re.compile(
    r'^(?P<indent>\s*)(?P<name>\S.*?),\s+' + DAY.format(n=1, months=MONTH) + ' [iI] ' + DAY.format(n=2, months=MONTH)
    + r'\.?\s*$')
NOT_PROPOSED = re.compile(r'^(?P<indent>\s*)(?P<name>\S.*?),\s+Proposta no formulada\.\s*$')
PAGE_NOISE = re.compile(r'^\s*(?:\d+/\d+\s+Diari Oficial|CVE-DOGC-|ISSN\s)')
ARTICLE = re.compile(r"^(?:el|la|els|les|l['’]|los|las)(?:\s+|(?<=['’]))", re.I)
TRAILING_ARTICLE = re.compile(r"^(?P<name>.*?),\s+(?P<article>el|la|els|les|l['’])$", re.I)

# Nombres del boletín que no casan con el índice del INE tras normalizar; cada uno, verificado a mano
# (el INE usa el nombre oficial completo del municipio; el boletín, solo la primera parte o el artículo local).
ALIASES = {
    'Bòrdes, Es': '25057',                # Es Bòrdes (artículo aranés)
    'Brunyola': '17028',                  # Brunyola i Sant Martí Sapresa
    'Calonge': '17034',                   # Calonge i Sant Antoni
    "Castell-Platja d'Aro": '17048',      # Castell d'Aro, Platja d'Aro i s'Agaró
    'Masarac': '17100',                   # Masarac i Vilarnadal
    'Bigues i Riells': '08023',           # Bigues i Riells del Fai (da los días por núcleo)
}
# Filas sin sangría que el boletín da pero que no son municipios del INE: no se toman.
NOT_MUNICIPALITIES = {
    'Avellanes, les': 'repite, con los mismos días, a Les Avellanes i Santa Linya (su fila ya está)',
    'Butsènit': 'núcleo (Oliola, que sí es municipio, va con sangría bajo él); no está en el índice del INE',
}


def norm(name):
    """Clave de comparación: sin artículo (inicial o invertido), acentos, apóstrofos, guiones ni «y»/«i»."""
    name = name.strip()
    inverted = TRAILING_ARTICLE.match(name)
    if inverted:
        name = inverted['name']
    name = ARTICLE.sub('', name)
    name = unicodedata.normalize('NFKD', name.casefold())
    name = ''.join(char for char in name if char.isascii() and (char.isalnum() or char == ' '))
    return re.sub(r'\s+(?:i|y)\s+', ' ', name).replace(' ', '')


def lookup(name):
    if name in NOT_MUNICIPALITIES:
        return None
    if name in ALIASES:
        return ALIASES[name]
    codes = [code for code, value in INDEX[REGION].items() if norm(value) == norm(name)]
    return codes[0] if len(codes) == 1 else None


def parse():
    """Devuelve el contenido del boletín ya clasificado, sin casar con el INE."""
    text = SOURCE_FILE.read_text(encoding='latin-1').replace('\r', '').replace('\f', '\n')
    text = text.split('termini concedit.', 1)[1].split('\nDisposici', 1)[0]
    result = {
        'rows': [],           # (comarca, nombre, [días ISO])
        'not_proposed': [],   # (comarca, nombre)
        'per_nucleus': [],    # (comarca, nombre, [(núcleo, texto)])
        'nuclei': 0,
        'odd': [],
        'comarques': [],
    }
    comarca = group = None
    for raw in text.splitlines():
        if not raw.strip() or PAGE_NOISE.match(raw):
            continue
        row, absent = ROW.match(raw), NOT_PROPOSED.match(raw)
        if row and row['indent']:
            result['nuclei'] += 1
            if group is not None:
                group[2].append((row['name'], raw.strip()))
        elif absent and absent['indent']:
            result['nuclei'] += 1
        elif row:
            group = None
            days = []
            for month_name, day in ((row['month1'], row['day1']), (row['month2'], row['day2'])):
                days.append(datetime.date(YEAR, CA_MONTHS[month_name], int(day)).isoformat())
            if row['name'].isupper():
                result['odd'].append(raw)
            result['rows'].append((comarca, row['name'], days))
        elif absent:
            group = None
            result['not_proposed'].append((comarca, absent['name']))
        elif raw.strip().isupper() and not raw[0].isspace():
            comarca, group = raw.strip(), None
            result['comarques'].append(comarca)
        elif not raw[0].isspace() and not re.search(r'\d', raw):
            # Municipio sin días propios: solo da días por núcleo (sus líneas con sangría).
            group = (comarca, raw.strip(), [])
            result['per_nucleus'].append(group)
        else:
            result['odd'].append(raw)
    return result


def build():
    parsed = parse()
    report = {'unmatched': [], 'duplicate': [], 'not_proposed': [], 'per_nucleus': [], 'aliases': {},
              'identical_days': [], 'absent': [], 'excluded': []}
    rows = {}
    for comarca, name, days in parsed['rows']:
        code = lookup(name)
        if name in NOT_MUNICIPALITIES:
            report['excluded'].append((name, NOT_MUNICIPALITIES[name]))
            continue
        if code is None:
            report['unmatched'].append((comarca, name))
            continue
        if name in ALIASES:
            report['aliases'][name] = (code, INDEX[REGION][code])
        if len(set(days)) != 2:
            report['identical_days'].append((code, name, days))
            continue
        if code in rows:
            report['duplicate'].append((code, name))
            continue
        rows[code] = (sorted(days), name)
    covered = set(rows)
    for comarca, name in parsed['not_proposed']:
        code = lookup(name)
        report['not_proposed'].append((code, name))
        if code is None:
            report['unmatched'].append((comarca, name))
        covered.add(code)
    for comarca, name, nuclei in parsed['per_nucleus']:
        code = lookup(name)
        report['per_nucleus'].append((code, name, nuclei))
        covered.add(code)
    report['absent'] = [(code, name) for code, name in INDEX[REGION].items() if code not in covered]
    municipalities = {
        code: {'name': INDEX[REGION][code], 'days': days, 'source': 's1'}
        for code, (days, _) in rows.items()
    }
    return render(REGION, {'s1': CT_SOURCE}, municipalities), rows, parsed, report


def dump(rows, parsed, report):
    index = INDEX[REGION]
    print(f'Cataluña: filas con días {len(parsed["rows"])}; con entrada {len(rows)} de {len(index)}')
    print(f'  Comarcas: {len(parsed["comarques"])}; líneas de núcleos (sangría): {parsed["nuclei"]}')
    print(f'  Proposta no formulada ({len(report["not_proposed"])}):',
          '; '.join(f'{code} {name}' for code, name in report['not_proposed']))
    print(f'  Solo por núcleos, sin fila propia ({len(report["per_nucleus"])}):')
    for code, name, nuclei in report['per_nucleus']:
        print(f'    {code} {name}: ' + '; '.join(text for _, text in nuclei))
    print('  Alias usados:', report['aliases'])
    print('  Excluidas (no son municipios):', report['excluded'])
    print('  Sin casar:', report['unmatched'])
    print('  Duplicados:', report['duplicate'])
    print('  Días repetidos:', report['identical_days'])
    print('  Líneas raras:', parsed['odd'])
    print('  Del índice del INE y ausentes del boletín:', [f'{code} {name}' for code, name in report['absent']])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='no escribe; error si el JSON no coincide')
    parser.add_argument('--dump', action='store_true', help='imprime la extracción sin escribir')
    args = parser.parse_args()
    text, rows, parsed, report = build()

    if args.dump:
        dump(rows, parsed, report)
    # Comprobaciones de la regla de oro: lo que el boletín dice, tal cual (los núcleos no pisan al municipio).
    expected = {
        '08019': ['2027-05-17', '2027-09-24'],   # Barcelona
        '17079': ['2027-07-26', '2027-10-29'],   # Girona
        '08279': ['2027-03-25', '2027-07-05'],   # Terrassa
        '43001': ['2027-08-16', '2027-12-13'],   # Aiguamúrcia
        '43108': ['2027-01-07', '2027-03-25'],   # El Pla de Santa Maria
    }
    for code, days in expected.items():
        assert rows[code][0] == days, (code, rows.get(code))
    assert not parsed['odd'], parsed['odd']
    assert not report['unmatched'], report['unmatched']
    assert not report['duplicate'] and not report['identical_days'], report

    if args.dump:
        return
    path = HERE / '2027' / 'ES-CT.json'
    stale = not path.exists() or path.read_text(encoding='utf-8') != text
    if args.check:
        if stale:
            print(f'Desactualizado: {path}')
        sys.exit(1 if stale else 0)
    if stale:
        path.write_text(text, encoding='utf-8', newline='\n')
    dump(rows, parsed, report)


if __name__ == '__main__':
    main()
