"""Importa los festivos municipales de 2027 de Madrid (BOCM) y Canarias (BOC y sus modificaciones).

Sin opciones escribe 2027/ES-MD.json y actualiza 2027/ES-CN.json. --check no escribe y sale con
error si los JSON no coinciden con los boletines; --dump imprime la extracción sin escribir.
Solo biblioteca estándar. Los textos están en _fuentes_2027/ (no se versionan).
"""
import argparse
import datetime
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

from import_2027_b import INDEX, MONTHS, WRITTEN_DATE, YEAR, norm, written_dates

HERE = Path(__file__).resolve().parent
SOURCES = HERE / '_fuentes_2027'
RETRIEVED = '2026-12-14'

MD_SOURCE = {
    'url': 'https://www.bocm.es/bocm-20261214-29',
    'ref': 'BOCM núm. 299, 14.12.2026 — Resolución de 2 de diciembre de 2026, de la Dirección General de '
           'Trabajo, por la que se declaran las Fiestas Laborales de Ámbito Local en la Comunidad de '
           'Madrid para el año 2027 (BOCM-20261214-29)',
    'published': '2026-12-14',
    'retrieved': RETRIEVED,
}

# Denominaciones del boletín que difieren del índice del INE (verificadas a mano).
MD_EXCEPTIONS = {
    'Berzosa de Lozoya': '28020',
    'Braojos de la Sierra': '28024',
    'Buitrago de Lozoya': '28027',
}
# Núcleos o entidades que el boletín lista como filas propias pero que no son municipios.
MD_NOT_MUNICIPALITIES = {
    'Cerceda': 'núcleo de El Boalo, no es municipio',
    'Mataelpino': 'núcleo de El Boalo, no es municipio',
    'El Espartal': 'no es municipio del INE',
}
# Filas con fechas distintas por núcleo: no se puede dar un par para el municipio.
MD_PER_NUCLEUS = {'Valdeolmos-Alalpardo'}

# Amendments de Canarias, en el orden en que se aplican. El resto de campos va a sources.
CN_AMENDMENTS = [
    ('s2', 'CN-boc-234-4068', {
        'url': 'https://www.gobiernodecanarias.org/boc/2026/234/4068.html',
        'ref': 'BOC núm. 234, 20.11.2026 — ORDEN de 11 de noviembre de 2026, por la que se modifica la '
               'Orden de 7 de agosto de 2026, que determina las fiestas locales propias de cada municipio '
               'de la Comunidad Autónoma de Canarias para el año 2027 (BOC-A-2026-234-4068)',
        'published': '2026-11-20',
        'retrieved': RETRIEVED,
    }),
    ('s3', 'CN-boc-248-4339', {
        'url': 'https://www.gobiernodecanarias.org/boc/2026/248/4339.html',
        'ref': 'BOC núm. 248, 11.12.2026 — ORDEN de 30 de noviembre de 2026, por la que se modifica la '
               'Orden de 7 de agosto de 2026, que determina las fiestas locales propias de cada municipio '
               'de la Comunidad Autónoma de Canarias para el año 2027 (BOC-A-2026-248-4339)',
        'published': '2026-12-11',
        'retrieved': RETRIEVED,
    }),
    ('s4', 'CN-boc-249-4358', {
        'url': 'https://www.gobiernodecanarias.org/boc/2026/249/4358.html',
        'ref': 'BOC núm. 249, 14.12.2026 — ORDEN de 2 de diciembre de 2026, por la que se modifica la '
               'Orden de 7 de agosto de 2026, que determina las fiestas locales propias de cada municipio '
               'de la Comunidad Autónoma de Canarias para el año 2027 (BOC-A-2026-249-4358)',
        'published': '2026-12-14',
        'retrieved': RETRIEVED,
    }),
]
CN_EXCEPTIONS = {}
# Revisadas a mano contra el BOC 168 el 31-oct-2026: se conservan tal cual.
CN_HAND_CHECKED = {'35016', '38038'}
SPACES = re.compile(r'[\s\x07]+')


def read(name, encoding):
    return (SOURCES / name).read_text(encoding=encoding).replace('\r', '')


def lookup(region, name, exceptions=None):
    exceptions = exceptions or {}
    if name in exceptions:
        return exceptions[name]
    codes = [code for code, value in INDEX[region].items()
             if norm(value) == norm(name) or norm(name) in map(norm, value.split('/'))]
    return codes[0] if len(codes) == 1 else None


def madrid():
    """Devuelve (filas, informe). filas: código -> (días, nombre del boletín)."""
    text = read('MD.raw.txt', 'latin-1')
    text = SPACES.sub(' ', text.split('en la lista siguiente:', 1)[1].split('En Madrid, a 2 de diciembre', 1)[0])
    text = text.replace(' BOCM-20261214-29', '')
    # Cabecera de página que la extracción deja en medio del texto.
    text = re.sub(
        r' BOCM (?:Pág\. \d+|B\.O\.C\.M\. Núm\. 299) BOLETÍN OFICIAL DE LA COMUNIDAD DE MADRID '
        r'LUNES 14 DE DICIEMBRE DE 2026(?: (?:Pág\. \d+|B\.O\.C\.M\. Núm\. 299))?', '', text)
    report = {'unmatched': [], 'not_communicated': [], 'excluded': [], 'odd': [], 'rows': 0}
    rows = {}
    for chunk in re.split(r'\s*--\s+', text)[1:]:
        name, _, rest = chunk.partition(': ')
        name, rest = name.strip(), rest.strip()
        report['rows'] += 1
        if name in MD_NOT_MUNICIPALITIES:
            report['excluded'].append((name, MD_NOT_MUNICIPALITIES[name]))
            continue
        if name in MD_PER_NUCLEUS:
            report['excluded'].append((name, f'fechas distintas por núcleo: {rest}'))
            continue
        code = lookup('ES-MD', name, MD_EXCEPTIONS)
        if code is None:
            report['unmatched'].append(name)
            continue
        if rest.rstrip('.') == 'No comunicado por el Ayuntamiento':
            report['not_communicated'].append((code, name))
            continue
        # Debe ser exactamente «D de mes y D de mes.» o «D y D de mes.».
        if not re.fullmatch(rf'{WRITTEN_DATE.pattern}(?: y {WRITTEN_DATE.pattern})?\.', rest, re.I):
            report['odd'].append((name, rest))
            continue
        days = sorted({day.isoformat() for day in written_dates(rest)})
        if len(days) != 2 or code in rows:
            report['odd'].append((name, rest))
            continue
        rows[code] = (days, name)
    return rows, report


def cn_rows(text, start, end=None):
    """Lee «NOMBRE.» seguido de líneas «D de mes: fiesta.» entre dos marcas."""
    text = text.split(start, 1)[1]
    if end:
        text = text.split(end, 1)[0]
    rows, name = {}, None
    for line in (line.strip() for line in text.splitlines()):
        if re.fullmatch(r'[A-ZÁÉÍÓÚÜÑ][A-ZÁÉÍÓÚÜÑ ,.\-/()]*\.', line) and line.isupper():
            name = line[:-1]
            rows[name] = []
        elif name and (match := re.match(rf'(\d{{1,2}} de (?:{"|".join(MONTHS)}))(?::|\s)', line)):
            # Garachico: «26 de julio Festividad…» sin dos puntos en el BOC.
            rows[name].extend(written_dates(match[1]))
        elif name and line.startswith(('Segundo.-', '©')):
            break
    return rows


def canarias():
    """Devuelve (filas, informe). filas: código -> (días ISO, id de fuente)."""
    report = {'unmatched': [], 'odd': [], 'amended': defaultdict(list)}
    final = {}

    def apply(rows, source_id, base):
        for name, days in rows.items():
            code = lookup('ES-CN', name, CN_EXCEPTIONS)
            if code is None:
                report['unmatched'].append((source_id, name))
                continue
            iso = sorted({day.isoformat() for day in days})
            if len(iso) != 2 or any(day.year != YEAR for day in days):
                report['odd'].append((source_id, name, iso))
                continue
            if not base and code not in final:
                report['odd'].append((source_id, name, 'enmienda de un municipio sin fila base'))
                continue
            if not base:
                report['amended'][code].append((source_id, final[code][0], iso))
            final[code] = (iso, source_id)

    apply(cn_rows(read('CN-boc-168-3035.raw.txt', 'utf-8'), '\nANEXO\n'), 's1', True)
    for source_id, stem, _ in CN_AMENDMENTS:
        apply(cn_rows(read(f'{stem}.raw.txt', 'utf-8'), 'en los siguientes términos:', 'Segundo.- Efectos'),
              source_id, False)
    return final, report


def compact(value):
    return json.dumps(value, ensure_ascii=False, separators=(',', ':'))


def render(region, sources, municipalities):
    entries = lambda items: ',\n'.join(f'{compact(key)}:{compact(value)}' for key, value in items)
    return '\n'.join([
        '{', f'"region":{compact(region)},', f'"year":{YEAR},', '"kind":"labour",',
        '"sources":{', entries(sources.items()), '},',
        '"municipalities":{', entries(sorted(municipalities.items())), '}', '}', '',
    ])


def build():
    md_rows, md_report = madrid()
    md = render('ES-MD', {'s1': MD_SOURCE}, {
        code: {'name': INDEX['ES-MD'][code], 'days': days, 'source': 's1'}
        for code, (days, _) in md_rows.items()
    })

    path = HERE / '2027' / 'ES-CN.json'
    doc = json.loads(path.read_text(encoding='utf-8'))
    cn_final, cn_report = canarias()
    warnings = []
    municipalities = {}
    for code, (days, source_id) in cn_final.items():
        if code in CN_HAND_CHECKED:
            existing = doc['municipalities'][code]
            if existing['days'] != days:
                warnings.append((code, INDEX['ES-CN'][code], existing['days'], days))
            municipalities[code] = existing
        else:
            municipalities[code] = {'name': INDEX['ES-CN'][code], 'days': days, 'source': source_id}
    sources = {'s1': doc['sources']['s1'], **{sid: meta for sid, _, meta in CN_AMENDMENTS}}
    cn = render('ES-CN', sources, municipalities)
    return (md, md_rows, md_report), (cn, municipalities, cn_report, warnings)


def dump(md_rows, md_report, cn_municipalities, cn_report, warnings):
    index = INDEX['ES-MD']
    print(f'Madrid: filas del boletín {md_report["rows"]}; con días {len(md_rows)} de {len(index)}')
    print('  No comunicados:', '; '.join(f'{code} {name}' for code, name in md_report['not_communicated']))
    print('  Excluidos:', *md_report['excluded'], sep='\n    ')
    print('  Sin casar:', md_report['unmatched'])
    print('  Filas raras:', md_report['odd'])
    absent = [f'{code} {name}' for code, name in index.items()
              if code not in md_rows and (code, name) not in md_report['not_communicated']]
    print('  Del índice y ausentes del boletín o excluidos:', absent)
    print(f'Canarias: {len(cn_municipalities)} de {len(INDEX["ES-CN"])}')
    print('  Sin casar:', cn_report['unmatched'])
    print('  Filas raras:', cn_report['odd'])
    print('  Enmiendas:')
    for code, changes in cn_report['amended'].items():
        print('   ', code, INDEX['ES-CN'][code], changes)
    print('  Distintos de lo ya revisado a mano (se conserva lo antiguo):', warnings)
    print('  Faltan:', [name for code, name in INDEX['ES-CN'].items() if code not in cn_municipalities])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='no escribe; error si los JSON no coinciden')
    parser.add_argument('--dump', action='store_true', help='imprime la extracción sin escribir')
    args = parser.parse_args()
    (md, md_rows, md_report), (cn, cn_municipalities, cn_report, warnings) = build()

    # Comprobaciones de la regla de oro: lo que el boletín dice, tal cual.
    expected = {
        '28079': ['2027-05-15', '2027-11-09'],
        '28022': ['2027-05-17', '2027-10-04'],
        '28023': ['2027-01-20', '2027-05-15'],
    }
    for code, days in expected.items():
        assert md_rows[code][0] == days, (code, md_rows.get(code))
    assert not md_report['unmatched'], md_report['unmatched']
    assert not md_report['odd'], md_report['odd']
    assert not cn_report['unmatched'] and not cn_report['odd'], cn_report
    assert len(cn_municipalities) == len(INDEX['ES-CN']) == 88, len(cn_municipalities)

    if args.dump:
        dump(md_rows, md_report, cn_municipalities, cn_report, warnings)
        return
    targets = {HERE / '2027' / 'ES-MD.json': md, HERE / '2027' / 'ES-CN.json': cn}
    stale = [path for path, text in targets.items() if not path.exists() or path.read_text(encoding='utf-8') != text]
    if args.check:
        for path in stale:
            print(f'Desactualizado: {path}')
        if warnings:
            print('Aviso:', warnings)
        sys.exit(1 if stale else 0)
    for path in stale:
        path.write_text(targets[path], encoding='utf-8', newline='\n')
    dump(md_rows, md_report, cn_municipalities, cn_report, warnings)


if __name__ == '__main__':
    main()
