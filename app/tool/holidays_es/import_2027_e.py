"""Importa los festivos locales de 2027 de León, Burgos y Valladolid (BOP originales) en 2027/ES-CL.json.

Sin opciones escribe 2027/ES-CL.json. --check no escribe y sale con error si no está al día;
--audit detalla filas dejadas fuera, alias y cobertura; --extract-va regenera
2027/transcripts/VA-bop129.tsv desde el PDF (necesita PyMuPDF y _fuentes_2027/).

Las fuentes viven en 2027/transcripts/*.tsv (columnas page, name_as_printed, day1, day2, note):
- LE-bop144.tsv y BU-bop145.tsv son transcripciones a mano de los anexos, que en el PDF no tienen
  texto legible (fuente propia): se leyeron renderizando cada página.
- VA-bop129.tsv sale mecánicamente del texto del PDF (--extract-va).
Solo biblioteca estándar (PyMuPDF solo para --extract-va). Las resoluciones complementarias que ya
estaban en ES-CL.json (s7 Valladolid, s8 Burgos) mandan sobre las originales.
"""
import argparse
import datetime
import json
import re
import sys
import unicodedata
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
INDEX = json.loads(
    (HERE.parents[1] / 'assets/holidays/municipalities.json').read_text(encoding='utf-8')
)['regions']['ES-CL']
REGION = 'ES-CL'
YEAR = 2027
TRANSCRIPTS = HERE / '2027' / 'transcripts'
TARGET = HERE / '2027' / 'ES-CL.json'
ONE_DAY = 'El boletín solo comunica un festivo.'

SOURCES = {
    's9': {
        'url': 'https://bop.dipuleon.es/export/sites/bop/.galleries/Documentos-Anuncios-en-PDF/firmado-1785473203697-final-5ba4d1de.pdf',
        'ref': 'BOP de León núm. 144, 31.7.2026, anuncio BOP-LE-2026-144033 — Resolución de 20 de julio de 2026 de la '
               'Oficina Territorial de Trabajo de León, por la que se fijan las fiestas locales de los municipios de la '
               'provincia de León para el año 2027',
        'published': '2026-07-31',
        'retrieved': '2026-12-17',
    },
    's10': {
        'url': 'http://bopbur.diputaciondeburgos.es/sites/default/files/private/publicado/bopbur-2026-145/bopbur-2026-145-anuncio-202603251.pdf',
        'ref': 'BOP de Burgos núm. 145, 4.8.2026, CVE BOPBUR-2026-03251 — Resolución de 21 de julio de 2026 de la '
               'Oficina Territorial de Trabajo de Burgos sobre calendario de fiestas locales, retribuidas y no '
               'recuperables, para el año 2027 (la amplía la resolución complementaria del BOP núm. 202, 23.10.2026)',
        'published': '2026-08-04',
        'retrieved': '2026-12-17',
    },
    's11': {
        'url': 'https://bop.sede.diputaciondevalladolid.es/boletines/2026/julio/09/BOPVA-A-2026-02051.pdf',
        'ref': 'BOP de Valladolid núm. 2026/129, 9.7.2026, BOPVA-A-2026-02051 — Resolución de 6 de julio de 2026 de la '
               'Oficina Territorial de Trabajo de Valladolid para la determinación de las fiestas locales, a efectos '
               'laborales, en los municipios de la provincia de Valladolid para el año 2027 (la amplía la '
               'resolución complementaria del BOP 2026/204, 23.10.2026)',
        'published': '2026-07-09',
        'retrieved': '2026-12-17',
    },
}

# Alias explícitos, verificados contra el índice del INE (nombre antiguo o errata evidente del boletín).
# Cada uso se imprime en --audit y se cuenta en el informe.
ALIASES = {
    '24': {
        'Carrizo de la Ribera': ('24039', 'nombre anterior de Carrizo'),
        'Matanza de los Oteros': ('24099', 'nombre anterior de Matanza'),
        'Vecilla de Curueño (La)': ('24193', 'nombre anterior de La Vecilla'),
    },
    '09': {
        'Arcos de la Llana': ('09023', 'capital del municipio Arcos'),
        'Peral del Arlanza': ('09262', 'Peral de Arlanza, errata'),
        'Cillaperalta': ('09102', 'Cillaperlata, errata: la fila anterior dice CILLAPERLATA'),
        'Iglesas': ('09180', 'Iglesias, errata: la fila anterior dice IGLESIAS'),
    },
    '47': {
        'Bahabón de Valcorba': ('47012', 'Bahabón: nombre abreviado en el índice del INE'),
        'Castrejon': ('47037', 'Castrejón de Trabancos: único Castrejón del índice'),
        'Castroponce de Valderauey': ('47046', 'Castroponce: errata de Valderaduey'),
        'Corcos del Valle': ('47055', 'Corcos: nombre abreviado en el índice del INE'),
        'Muriel de Zapardiel': ('47100', 'Muriel: nombre abreviado en el índice del INE'),
        'San Llorente del Valle': ('47143', 'San Llorente: nombre abreviado en el índice del INE'),
        'San Salvador de Hornija': ('47151', 'San Salvador: nombre abreviado en el índice del INE'),
        'Villaco de Esgueva': ('47200', 'Villaco: nombre abreviado en el índice del INE'),
        'Villafuerte de Esgueva': ('47206', 'Villafuerte: nombre abreviado en el índice del INE'),
    },
}
# Nombres del boletín que no son un municipio del índice del INE (localidades o entidades menores):
# se dejan fuera y se informan. Cualquier otro nombre sin casar hace fallar la carga.
NOT_MUNICIPALITIES = {
    '47': {name: 'no figura en el índice del INE (localidad o entidad menor)' for name in (
        'ALDEALBAR', 'FONCASTÍN', 'GORDALIZA DE LA LOMA', 'LA SANTA ESPINA', 'SAN BERNARDO',
        'SANTIAGO DEL ARROYO', 'TORRECILLA DEL VALLE', 'VILLAMARCIEL', 'VILLAVIEJA DEL CERRO',
    )},
}
PROVINCES = {'24': 'León', '09': 'Burgos', '47': 'Valladolid'}


def norm(name):
    name = re.sub(r'\s*(?:,\s*(?:el|la|los|las)|,?\s*\((?:el|la|los|las|l’|l\x27)\))\s*$', '',
                  name, flags=re.I).strip()
    name = re.sub(r'^(el|la|los|las)\s+', '', name, flags=re.I)
    name = unicodedata.normalize('NFKD', name.casefold())
    return ''.join(char for char in name if char.isascii() and char.isalnum())


def read_tsv(name):
    lines = (TRANSCRIPTS / name).read_text(encoding='utf-8').split('\n')
    header = lines[0].split('\t')
    assert header == ['page', 'name_as_printed', 'day1', 'day2', 'note'], header
    rows = []
    for line in lines[1:]:
        if not line:
            continue
        cells = line.split('\t')
        assert len(cells) == 5, line
        rows.append(dict(zip(header, cells)))
    return rows


class Importer:
    def __init__(self):
        self.doc = json.loads(TARGET.read_text(encoding='utf-8'))
        # Lo que escribió este script se regenera; lo demás (incluidas las complementarias s7 y s8) manda.
        self.doc['municipalities'] = {
            code: row for code, row in self.doc['municipalities'].items() if row['source'] not in SOURCES
        }
        self.names = {}
        for prefix in PROVINCES:
            names = defaultdict(set)
            for code, name in INDEX.items():
                if code.startswith(prefix):
                    for alias in (name, *map(str.strip, name.split('/'))):
                        names[norm(alias)].add(code)
            self.names[prefix] = names
        self.rows = defaultdict(dict)       # prefix -> code -> (days, source, note)
        self.left_out = defaultdict(list)   # prefix -> [(name, motivo)]
        self.unmatched = defaultdict(list)
        self.aliases_used = defaultdict(set)
        self.existing_kept = defaultdict(list)
        self.conflicts = []
        self.sundays = []

    def lookup(self, prefix, name):
        for alias, (code, why) in ALIASES[prefix].items():
            if norm(alias) == norm(name):
                self.aliases_used[prefix].add((name, code, INDEX[code], why))
                return code
        codes = self.names[prefix][norm(name)]
        if len(codes) == 1:
            return next(iter(codes))

    def leave_out(self, prefix, name, reason):
        self.left_out[prefix].append((name, reason))

    def add(self, prefix, name, days, source_id, note=None):
        code = self.lookup(prefix, name)
        if not code:
            self.unmatched[prefix].append(name)
            return
        iso = sorted({day.isoformat() for day in days})
        for day in days:
            if day.weekday() == 6:
                self.sundays.append((prefix, name, day.isoformat()))
        if code in self.rows[prefix]:
            raise ValueError(f'Municipio repetido en {prefix}: {name} ({code})')
        self.rows[prefix][code] = (iso, source_id, note)

    # León -----------------------------------------------------------------
    def leon(self):
        groups = []
        for row in read_tsv('LE-bop144.tsv'):
            note = row['note']
            if note.startswith('pedanía') or note in ('todo el municipio', 'resto de localidades'):
                groups[-1]['subs'].append(row)
            else:
                groups.append({'head': row, 'subs': []})
        for group in groups:
            head, subs = group['head'], group['subs']
            name = head['name_as_printed']
            days = [datetime.date.fromisoformat(head[key]) for key in ('day1', 'day2') if head[key]]
            general = [row for row in subs if row['note'] in ('todo el municipio', 'resto de localidades')]
            if not self.lookup('24', name):
                self.unmatched['24'].append(name)
                continue
            if general:
                self.leave_out('24', name, 'núcleos: la fila propia y «para todo el municipio» son días distintos'
                               if days else 'núcleos sin fila propia con fechas')
            elif head['note'].startswith('regla') or not days:
                self.leave_out('24', name, 'fecha dada como regla, sin día concreto')
            elif len(days) == 2:
                self.add('24', name, days, 's9')
            elif subs:
                self.leave_out('24', name, 'núcleos: la fila propia da un solo día y cada núcleo el suyo')
            else:
                self.add('24', name, days, 's9', ONE_DAY)

    # Burgos ---------------------------------------------------------------
    def burgos(self):
        by_code = defaultdict(list)
        for row in read_tsv('BU-bop145.tsv'):
            name = row['name_as_printed']
            if 'núcleo' in row['note']:
                reason = row['note'].split(';')[-1] + ': no es municipio'
                if (name.replace(' )', ')'), reason) not in self.left_out['09']:
                    self.leave_out('09', name.replace(' )', ')'), reason)
                continue
            code = self.lookup('09', name)
            if not code:
                self.unmatched['09'].append(name)
                continue
            by_code[code].append(row)
        for code, rows in by_code.items():
            name = INDEX[code]
            if any('otro año' in row['note'] for row in rows):
                self.leave_out('09', rows[0]['name_as_printed'], 'una fecha es de 2026 (11/06/2026) y la otra de 2027')
                continue
            days = sorted({datetime.date.fromisoformat(row['day1']) for row in rows})
            if len(days) > 2:
                self.leave_out('09', name, 'más de dos fechas')
            elif len(days) == 2:
                self.add_code('09', code, days, 's10')
            else:
                self.add_code('09', code, days, 's10', ONE_DAY)

    def add_code(self, prefix, code, days, source_id, note=None):
        iso = sorted(day.isoformat() for day in days)
        self.sundays.extend((prefix, INDEX[code], day.isoformat()) for day in days if day.weekday() == 6)
        self.rows[prefix][code] = (iso, source_id, note)

    # Valladolid -----------------------------------------------------------
    def valladolid(self):
        for row in read_tsv('VA-bop129.tsv'):
            name = row['name_as_printed']
            days = [datetime.date.fromisoformat(row[key]) for key in ('day1', 'day2') if row[key]]
            code = self.lookup('47', name)
            if not code:
                if name in NOT_MUNICIPALITIES['47']:
                    self.leave_out('47', name, NOT_MUNICIPALITIES['47'][name])
                else:
                    self.unmatched['47'].append(name)
                continue
            if code in self.doc['municipalities']:
                self.existing_kept['47'].append((name, code))
                continue
            if not days:
                self.leave_out('47', name, 'no comunicada')
            elif len(days) == 1:
                self.add_code('47', code, days, 's11', ONE_DAY)
            else:
                self.add_code('47', code, days, 's11')

    # Escritura ------------------------------------------------------------
    def apply(self):
        doc = self.doc
        for key, value in SOURCES.items():
            doc['sources'][key] = value
        existing = doc['municipalities']
        for prefix in PROVINCES:
            for code, (days, source_id, note) in self.rows[prefix].items():
                if code in existing:
                    if sorted(existing[code]['days']) != days:
                        self.conflicts.append((code, existing[code]['days'], days))
                    continue
                row = {'name': INDEX[code], 'days': days, 'source': source_id}
                if note:
                    row['note'] = note
                existing[code] = row
        return render(doc)


def render(doc):
    def compact(value):
        return json.dumps(value, ensure_ascii=False, separators=(',', ':'))

    def entries(items):
        return ',\n'.join(f'{compact(key)}:{compact(value)}' for key, value in items)

    lines = [
        '{', f'"region":{compact(doc["region"])},', f'"year":{YEAR},', '"kind":"labour",',
        '"sources":{', entries(doc['sources'].items()), '},',
        '"municipalities":{', entries(sorted(doc['municipalities'].items())), '}', '}', '',
    ]
    return '\n'.join(lines)


def extract_valladolid():
    import fitz  # PyMuPDF: solo para esta opción

    pdf = fitz.open(HERE / '_fuentes_2027' / 'VA-bop129-02051.pdf')
    lines = []
    for page in list(pdf)[1:]:           # la primera página es la resolución, sin anexo
        text = page.get_text()
        page_number = int(re.match(r'Pág (\d+)', text)[1]) - 3
        body = text.split('2ª Fiesta', 1)[1] if '2ª Fiesta' in text else text
        for token in (token.strip() for token in body.split('\n')):
            if token and not token.startswith((
                'Pág ', 'Número ', 'BOLETÍN ', 'Jueves, ', 'https://', 'D.L.', 'ID DOCUMENTO', 'Verificación',
            )):
                lines.append((page_number, token))
    date = re.compile(r'(?:\d{1,2} de [a-zé]+|No comunicada)$')
    months = dict(zip(
        'enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre'.split(),
        range(1, 13),
    ))
    rows, index = [], 0
    while index < len(lines):
        page, name = lines[index]
        index += 1
        while not date.match(lines[index][1]):   # nombre partido en dos líneas
            name += ' ' + lines[index][1]
            index += 1
        first, second = lines[index][1], lines[index + 1][1]
        index += 2
        cells, notes = [], []
        for position, text in enumerate((first, second), 1):
            if text == 'No comunicada':
                cells.append('')
                notes.append(f'{position}ª fiesta no comunicada')
            else:
                day, month = re.match(r'(\d+) de (\w+)', text).groups()
                cells.append(f'{YEAR}-{months[month]:02d}-{int(day):02d}')
        rows.append('\t'.join([str(page), name, cells[0], cells[1], ';'.join(notes)]))
    out = '\n'.join(['page\tname_as_printed\tday1\tday2\tnote', *rows]) + '\n'
    (TRANSCRIPTS / 'VA-bop129.tsv').write_text(out, encoding='utf-8', newline='\n')
    print(f'VA-bop129.tsv: {len(rows)} filas')


def audit(data):
    for prefix, province in PROVINCES.items():
        total = sum(code.startswith(prefix) for code in INDEX)
        have = sum(code.startswith(prefix) for code in data.doc['municipalities'])
        new = len(data.rows[prefix])
        print(f'{province} ({prefix}): {have}/{total} con días; filas nuevas de esta carga: {new}')
        print('  Alias usados:', sorted(data.aliases_used[prefix]))
        print('  Sin casar:', data.unmatched[prefix])
        print('  Dejadas fuera:')
        for name, reason in data.left_out[prefix]:
            print(f'    {name}: {reason}')
        print('  Se conservan (complementaria ya en ES-CL):', data.existing_kept[prefix])
        missing = [(code, name) for code, name in INDEX.items()
                   if code.startswith(prefix) and code not in data.doc['municipalities']]
        print(f'  Sin días ({len(missing)}):', '; '.join(f'{code} {name}' for code, name in missing))
    print('Discrepancias con lo ya existente:', data.conflicts)
    print('Días en domingo:', data.sundays)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--audit', action='store_true')
    parser.add_argument('--extract-va', action='store_true')
    args = parser.parse_args()
    if args.extract_va:
        extract_valladolid()
        return
    data = Importer()
    data.leon()
    data.burgos()
    data.valladolid()
    output = data.apply()
    if args.audit:
        audit(data)
    if args.check:
        if TARGET.read_text(encoding='utf-8') != output:
            sys.exit('2027/ES-CL.json no está al día: ejecuta import_2027_e.py')
        print('ES-CL.json al día.')
    else:
        if TARGET.read_text(encoding='utf-8') != output:
            TARGET.write_text(output, encoding='utf-8', newline='\n')
    if data.conflicts or data.unmatched['24'] or data.unmatched['09'] or data.unmatched['47']:
        sys.exit('Hay nombres sin casar o discrepancias con lo ya existente; revisa con --audit.')


if __name__ == '__main__':
    main()
