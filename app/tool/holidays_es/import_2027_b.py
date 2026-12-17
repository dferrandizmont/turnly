"""Importa los festivos municipales de 2027 de los boletines locales descargados.

Sin opciones revisa la extracción sin escribir. --write actualiza los JSON;
--audit detalla las filas descartadas y la cobertura por provincia.
"""
import argparse
import calendar
import datetime
import json
import re
import unicodedata
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
INDEX = json.loads(
    (HERE.parents[1] / 'assets/holidays/municipalities.json').read_text(encoding='utf-8')
)['regions']
YEAR = 2027
REGIONS = {
    'ES-CL': ('34', '37', '40', '42', '49', '05', '47', '09', '24'),
    'ES-CM': ('02', '13', '16', '19', '45'),
    'ES-PV': ('20', '48', '01'),
    'ES-NC': ('31',),
}
MONTHS = dict(zip(
    'enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre'.split(),
    range(1, 13),
))
SHORT = {month[:3]: number for month, number in MONTHS.items()}
MONTH = '|'.join(MONTHS)
DAY = rf'\d{{1,2}}\s*(?:de\s+)?(?:{MONTH})\b'
SHARED_MONTH = rf'\d{{1,2}}\s+y\s+{DAY}'
WRITTEN_DATE = re.compile(rf'(?<!\w)(?:{SHARED_MONTH}|{DAY})', re.I)
NUMERIC_DATE = re.compile(r'\b\d{1,2}([./])\d{1,2}\1\d{4}\b')

# Denominaciones, abreviaturas y erratas verificadas contra el índice de su provincia.
EXCEPTIONS = {
    '01': {'Cripán': '01019'},
    '02': {'Chinchilla de Montearagón': '02029', 'Fuenteálamo': '02033'},
    '05': {'Navalmoral de la Sierra': '05158'},
    '13': {'Alcoba de los Montes': '13006'},
    '16': {'Paracuellos de la Vega': '16150'},
    '20': {'Leaburu-Txarama': '20050', 'Soraluze': '20065', 'Placencia de las Armas': '20065'},
    '31': {
        'Atez': '31040',
        'Esparza (Salazar)': '31095',
        'Noáin (Valle de Elorz)': '31088',
        'Oitz': '31187',
        'Urrotz': '31244',
    },
    '34': {'Bustillo del Páramo': '34039', 'Lomas de Campos': '34096'},
    '37': {
        'Bóveda de Rio Almar': '37057',
        'Castillejo Martin Viejo': '37096',
        'Cristóbal de la Sierra': '37112',
        'Masueco de la Ribera': '37184',
        'Ventosa de Río Almar': '37348',
    },
    '40': {
        'Aldealengua de Sta. Maria': '40008',
        'Fuente de Sta. Cruz': '40082',
        'Fuente el Olmo de Fdña.': '40083',
        'Fuentesauco de Fdña.': '40089',
        'Honrrubia de la Cuesta': '40099',
        'Martín Muñoz Posadas': '40121',
        'Montejo Vega Serrezuela': '40130',
        'Riaguas de S. Bartolomé': '40168',
        'S. Cristóbal de Cuéllar': '40177',
        'S. Cristóbal de la Vega': '40178',
        'S. Cristóbal de Segovia': '40906',
        'Santa M.ª la Real de Nieva': '40185',
        'Santiuste S. Juan Bautista': '40189',
    },
    '42': {'Burgo de Osma (El)': '42043'},
    '48': {'Abanto y Ciérvana': '48002', 'Trucíos': '48087', 'Valle de Karrantza': '48022'},
    '49': {
        'Abezanes': '49002',
        'Almeida': '49008',
        'Bretó de la Ribera': '49025',
        'Cañizo de Campos': '49035',
        'Ferreruela de Tábara': '49068',
        'Granucillo de Vidriales': '49092',
        'Roales del Pan': '49178',
    },
}
# Coincidencias con el índice que el propio anexo presenta únicamente como núcleos.
ONLY_LOCALITIES = {
    '05': {'Grandes y San Martín', 'San Juan de Gredos', 'Santiago del Tormes'},
    '34': {'Valde-Ucieza'},
    '49': {'Robleda-Cervantes'},
    '20': {'Bidania-Goiatz', 'Ezkio-Itsaso', 'Pasaia'},
    '01': {'Ayala'},
}


def norm(name):
    name = re.sub(r'\s*(?:,\s*(?:el|la|los|las)|,?\s*\((?:el|la|los|las|l’|l\x27)\))\s*$', '',
                  name, flags=re.I).strip()
    name = re.sub(r'^(el|la|los|las)\s+', '', name, flags=re.I)
    name = unicodedata.normalize('NFKD', name.casefold())
    return ''.join(char for char in name if char.isascii() and char.isalnum())


def subdivision_names(name):
    """Permite usar cualquiera de las denominaciones de un nombre bilingüe."""
    yield name
    yield from map(str.strip, name.split('/'))


def source(stem, mode='raw'):
    return (HERE / '_fuentes_2027' / f'{stem}.{mode}.txt').read_text(encoding='utf-8')


def section(text, start, end=None):
    text = text.split(start, 1)[1]
    return text.split(end, 1)[0] if end else text


def written_dates(text):
    days = []
    for match in WRITTEN_DATE.finditer(text):
        value = match[0].lower()
        month = MONTHS[re.search(MONTH, value)[0]]
        days.extend(datetime.date(YEAR, month, int(day)) for day in re.findall(r'\d+', value))
    return days


def numeric_dates(text):
    return [
        datetime.datetime.strptime(match[0], f'%d{match[1]}%m{match[1]}%Y').date()
        for match in NUMERIC_DATE.finditer(text)
    ]


def rows_with_dates(text, pattern=WRITTEN_DATE, *, uppercase=False):
    for line in text.splitlines():
        match = pattern.search(line)
        if not match:
            continue
        name = line[:match.start()].strip(' \t:*')
        if name and not name.startswith(('-', 'B.O.P. ', 'En Albacete a', 'Miércoles,')) and (
            not uppercase or name.isupper()
        ):
            yield name, line[match.start():].strip()


def special_note(text):
    """Conserva las indicaciones expresas del boletín sobre las fechas."""
    normalized = unicodedata.normalize('NFKD', text.lower())
    if re.search(r'\b(no comunicad[oa]|sin comunicar)\b', normalized):
        return 'El boletín solo comunica un festivo.'
    if re.search(r'\b(opcional|sustitu\w*|traslad\w*|correcci\w*|rectific\w*)\b', normalized):
        return text.strip(' .')


class Import:
    def __init__(self):
        self.documents = {}
        self.indexes = {}
        self.rows = defaultdict(dict)
        self.rejected = defaultdict(dict)
        self.unmatched = defaultdict(set)
        self.exceptions_used = defaultdict(set)
        self.conflicts = []
        self.odd = []
        for region, prefixes in REGIONS.items():
            path = HERE / '2027' / f'{region}.json'
            self.documents[region] = json.loads(path.read_text(encoding='utf-8'))
            for prefix in prefixes:
                names = defaultdict(set)
                for code, name in INDEX[region].items():
                    if code.startswith(prefix):
                        for alias in subdivision_names(name):
                            names[norm(alias)].add(code)
                self.indexes[prefix] = names

    def lookup(self, prefix, name):
        exception = next(
            (code for alias, code in EXCEPTIONS.get(prefix, {}).items() if norm(alias) == norm(name)),
            None,
        )
        if exception:
            self.exceptions_used[prefix].add((name, exception))
            return exception
        codes = set().union(*(self.indexes[prefix][norm(alias)] for alias in subdivision_names(name)))
        if len(codes) == 1:
            return codes.pop()

    def reject(self, prefix, name, reason):
        self.rejected[prefix][name] = reason

    def add(self, prefix, name, days, source_id, note=None):
        code = self.lookup(prefix, name)
        if not code:
            self.unmatched[prefix].add(name)
            return
        if not days:
            self.reject(prefix, name, note or 'sin festivo comunicado')
            return
        iso = sorted({day.isoformat() for day in days if day.year == YEAR})
        if any(day.year != YEAR for day in days):
            self.odd.append((prefix, name, [day.isoformat() for day in days], 'fecha fuera de 2027'))
        if not iso:
            self.reject(prefix, name, 'solo se publican fechas de otro año')
            return
        if len(iso) != 2 or note:
            self.odd.append((prefix, name, iso, note or 'número de fechas distinto de dos'))
        row = (iso, source_id, note)
        previous = self.rows[prefix].get(code)
        if previous is not None and previous != row:
            raise ValueError(f'Filas incompatibles en {prefix}: {name}, {previous}, {row}')
        self.rows[prefix][code] = row

    def add_text(self, prefix, name, text, source_id, parse=written_dates):
        try:
            days = parse(text)
        except ValueError as error:
            self.reject(prefix, name, f'{text}: {error}')
            return
        self.add(prefix, name, days, source_id, special_note(text) if days else None)

    def apply(self, write):
        for region, prefixes in REGIONS.items():
            doc = self.documents[region]
            existing = doc['municipalities']
            for prefix in prefixes:
                for code, (days, source_id, note) in self.rows[prefix].items():
                    if code in existing:
                        if sorted(existing[code]['days']) != days:
                            self.conflicts.append((region, code, existing[code]['days'], days))
                        continue
                    assert source_id in doc['sources']
                    row = {'name': INDEX[region][code], 'days': days, 'source': source_id}
                    if note:
                        row['note'] = note
                    existing[code] = row
            if write:
                write_document(HERE / '2027' / f'{region}.json', doc)


def write_document(path, doc):
    def compact(value):
        return json.dumps(value, ensure_ascii=False, separators=(',', ':'))

    def entries(items):
        return ',\n'.join(f'{compact(key)}:{compact(value)}' for key, value in items)

    lines = [
        '{', f'"region":{compact(doc["region"])},', f'"year":{YEAR},', '"kind":"labour",',
        '"sources":{', entries(doc['sources'].items()), '},',
        '"municipalities":{', entries(sorted(doc['municipalities'].items())), '}', '}', '',
    ]
    output = '\n'.join(lines)
    if path.read_text(encoding='utf-8') != output:
        path.write_text(output, encoding='utf-8', newline='\n')


def castilla_la_mancha(data):
    for stem, prefix, source_id, start in (
        ('ab', '02', 's1', 'Población Días festivos'),
        ('gu', '19', 's4', 'Relación de Fiestas Locales de Guadalajara'),
        ('to', '45', 's5', 'AYUNTAMIENTO FIESTAS LOCALES 2027'),
    ):
        text = section(source(f'ES-CM-{stem}'), start)
        # «Y el» en Villavaliente, y «y» sin repetir mes en fechas del mismo mes.
        text = re.sub(r' y el (?=\d)', ' y ', text, flags=re.I)
        for name, dates in rows_with_dates(text, uppercase=stem == 'to'):
            data.add_text(prefix, name, dates, source_id)

    for line in source('ES-CM-cr').splitlines():
        match = re.fullmatch(r'(.+?)\s+(\d{1,2})/([a-z]{3})\s+(\d{1,2})/([a-z]{3})', line.strip(), re.I)
        if match:
            days = [
                datetime.date(YEAR, SHORT[month.lower()], int(day))
                for day, month in [(match[2], match[3]), (match[4], match[5])]
            ]
            data.add('13', match[1], days, 's2')

    # Si hay una cabecera municipal separada, solo importa la repetición de ese
    # nombre en la columna pedanía. Los nombres de cabecera pueden cruzar página.
    text = section(source('ES-CM-cu'), 'POBLACION PEDANÍA FESTIVO 1 FESTIVO 2', 'Pág. 53')
    current = None
    own_row = False
    for line in text.splitlines():
        name = line.strip()
        if not name or name.startswith(('POBLACION ', 'B O L E T', 'Núm. ')):
            continue
        match = NUMERIC_DATE.search(line)
        if not match:
            if current and not own_row:
                data.reject('16', current, 'solo figuran pedanías')
            current, own_row = name, False
            continue
        name = line[:match.start()].strip()
        if current and norm(name) == norm(current):
            own_row = True
        elif '(eatim)' in name.lower() or (current and not data.lookup('16', name)):
            continue
        elif current and not own_row:
            data.reject('16', current, 'solo figuran pedanías')
        if not current or norm(name) != norm(current):
            current = None
        data.add_text('16', name, line[match.start():], 's3', numeric_dates)
    if current and not own_row:
        data.reject('16', current, 'solo figuran pedanías')


def castilla_y_leon(data):
    palencia = section(source('ES-CL-s1'), 'MUNICIPIO 1ª FIESTA 2ª FIESTA', '\n1814\n')
    for line in palencia.splitlines():
        match = re.search(rf'{DAY}|no comunicado', line)
        if not match:
            continue
        name = line[:match.start()].strip()
        if name.isupper():
            data.add_text('34', name, line[match.start():], 's1')

    salamanca = section(source('ES-CL-s2'), '\nANEXO\n')
    for name, dates in rows_with_dates(salamanca):
        data.add_text('37', name, dates, 's2')

    segovia = section(
        source('ES-CL-s3'), 'FIESTAS LOCALES DE LA PROVINCIA DE SEGOVIA PARA EL AÑO 2027',
        'Pág. 14',
    )
    for name, dates in rows_with_dates(segovia, NUMERIC_DATE):
        data.add_text('40', name, dates, 's3', numeric_dates)
    for line in segovia.splitlines():
        if line.startswith('-') and '2026' in line:
            data.odd.append(('40', line, [], 'núcleo con fechas de 2026'))

    soria = section(source('ES-CL-s4'), '\nANEXO\n', '\nSoria, 7 de julio')
    for line in soria.splitlines():
        name, sep, dates = line.partition(': ')
        if sep and name.isupper() and WRITTEN_DATE.search(dates):
            data.add_text('42', name, dates, 's4')

    zamora = section(source('ES-CL-s5'), 'Y PROVINCIA PARA EL AÑO 2027')
    # El raw conserva la asociación entre el rótulo y sus fechas, incluida la
    # segunda fecha en la siguiente línea. El layout desplaza rótulos.
    name, dates = None, []
    for line in zamora.splitlines():
        if line.startswith(('localidad día', 'n.º 87 -')):
            continue
        match = WRITTEN_DATE.search(line)
        if not match:
            continue
        label = line[:match.start()].strip()
        if label:
            if name and not name.startswith('-'):
                data.add('49', name, dates, 's5')
            name, dates = label, []
        dates.extend(written_dates(match[0]))
    if name and not name.startswith('-'):
        data.add('49', name, dates, 's5')

    avila = section(source('ES-CL-s6'), 'LOCALIDAD FIESTAS')
    # La extracción compacta las fechas de Cabizuela y parte tres rótulos.
    avila = avila.replace('27dejulioy24deagosto', '27 de julio y 24 de agosto')
    for label in ('MADRIGAL DE LAS ALTAS\nTORRES', 'SAN MARTÍN DE LA VEGA DEL\nALBERCHE',
                  'SANTO DOMINGO DE LAS\nPOSADAS'):
        avila = avila.replace(label, label.replace('\n', ' '))
    # Hay rótulos en una línea y dos fechas en la siguiente, y también filas
    # completas. Se enlaza una continuación solo con un rótulo reconocible.
    name = None
    for line in avila.splitlines():
        line = line.strip()
        if not line:
            continue
        if line.startswith(('(GRANDES)', '(SAN MARTÍN)', 'N.º ', 'LOCALIDAD ')) or '(ANEJO)' in line.upper():
            name = None
            continue
        if re.fullmatch(r'8 de julio de 2026|\d+', line):
            continue
        match = WRITTEN_DATE.search(line)
        if match:
            label = line[:match.start()].strip()
            if label:
                name = label
            if name and not name.startswith('-'):
                data.add_text('05', name, line[match.start():], 's6')
            name = None
        elif line.startswith('-') or line.endswith('-'):
            name = None
        elif data.lookup('05', line):
            name = line

    valladolid = section(source('ES-CL-s7'), 'Ayuntamiento 1ª Fiesta 2ª Fiesta', 'ID DOCUMENTO:')
    for name, dates in rows_with_dates(valladolid):
        data.add_text('47', name, dates, 's7')

    # La página del anexo de Burgos es una imagen sin filas en las dos
    # extracciones disponibles. Si se aporta el texto del anexo, se lee aquí.
    for mode, heading in (('raw', 'A n E x O'), ('layout', 'AnExO')):
        burgos = section(source('ES-CL-s8', mode), heading)
        for name, dates in rows_with_dates(burgos):
            data.add_text('09', name, dates, 's8')
        if data.rows['09']:
            break
    if not data.rows['09']:
        print('Burgos (s8): anexo sin filas en raw ni layout.')


def pais_vasco(data):
    # La resolución de Gipuzkoa trae la misma tabla en ambos idiomas.
    gipuzkoa = section(source('ES-PV-s1'), '— Para cada municipio del Territorio Histórico de Gipuzkoa:')
    basque_months = dict(zip(
        'urtarrilak otsailak martxoak apirilak maiatzak ekainak uztailak abuztuak irailak urriak azaroak abenduak'.split(),
        range(1, 13),
    ))
    basque_months['maiatxak'] = basque_months['maiatzak']
    basque_date = re.compile(rf"\b({'|'.join(basque_months)})\s*(\d{{1,2}})a?\b", re.I)
    gipuzkoa = re.sub(r'LEABURU-\s*TXARAMA\s*', 'LEABURU-TXARAMA ', gipuzkoa)
    gipuzkoa = re.sub(r'PLACENCIA DE\s+LAS ARMAS\s+', 'PLACENCIA DE LAS ARMAS ', gipuzkoa)
    spanish = defaultdict(set)
    for name, dates in rows_with_dates(gipuzkoa, uppercase=True):
        if code := data.lookup('20', name):
            spanish[code].add(written_dates(dates)[0])
    common = datetime.date(YEAR, 7, 31)
    for name, text in rows_with_dates(gipuzkoa, basque_date, uppercase=True):
        match = basque_date.match(text)
        day = datetime.date(YEAR, basque_months[match[1].lower()], int(match[2]))
        code = data.lookup('20', name)
        if spanish[code] - {day}:
            other = ', '.join(value.isoformat() for value in sorted(spanish[code] - {day}))
            note = f'El texto en euskera indica {day.isoformat()} y el castellano {other}.'
            data.add('20', name, [common], 's1', note)
        else:
            data.add('20', name, [day, common], 's1')

    bizkaia = section(
        source('ES-PV-s2'), 'Para cada Municipio del Territorio Histórico de Bizkaia:',
        'En Bilbao, a 12 de septiembre de 2026.',
    )
    for block in bizkaia.split('•')[1:]:
        name, dates = block.split('–', 1)
        name = re.sub(r'[\s\x07]+', ' ', name).strip()
        # La fecha de algunos municipios pasa a la página siguiente.
        name = name.split(' cve: BOB-', 1)[0]
        data.add('48', name, [common, written_dates(dates)[0]], 's2')

    alava = section(source('ES-PV-s3'), 'DÍAS DE FIESTA DE CARÁCTER LOCAL', 'Vitoria-Gasteiz, 5 de octubre')
    alava = re.sub(r'(\d)(?=de )', r'\1 ', alava)
    common = datetime.date(YEAR, 4, 28)
    in_ayala = False
    for line in alava.splitlines():
        if line.startswith('viernes,'):
            continue
        if line == 'Ayala':
            in_ayala = True
        elif line.startswith('Baños de Ebro '):
            in_ayala = False
        if in_ayala:
            continue
        if line.startswith('Labastida noviembre'):
            data.add('01', 'Labastida', [common], 's3',
                     'En noviembre, 2.º día de Acción de Gracias, sin fecha exacta en el boletín.')
            continue
        match = WRITTEN_DATE.search(line)
        if match:
            name = line[:match.start()].strip()
            data.add('01', name, [common, written_dates(match[0])[0]], 's3')


EASTER = datetime.date(YEAR, 3, 28)
RELATIVE_DAYS = {
    'viernes de carnaval': -51,
    'lunes de carnaval': -48,
    'martes de carnaval': -47,
    'lunes de pascua': 1,
    'festividad de la ascension': 39,
    'lunes de pentecostes': 50,
    'segundo dia de pentecostes': 50,
}
ORDINALS = {'primer': 0, 'segundo': 1, 'tercer': 2, 'cuarto': 3, 'ultimo': -1, '2.o': 1}
WEEKDAYS = dict(zip('lunes martes miercoles jueves viernes sabado domingo'.split(), range(7)))


def navarra_day(rule):
    if re.fullmatch(DAY, rule, re.I):
        return written_dates(rule)[0], None
    normalized = ''.join(
        char for char in unicodedata.normalize('NFKD', rule.lower())
        if not unicodedata.combining(char)
    )
    if normalized in RELATIVE_DAYS:
        return EASTER + datetime.timedelta(days=RELATIVE_DAYS[normalized]), rule
    if normalized == 'lunes siguiente al primer domingo de mayo':
        first = datetime.date(YEAR, 5, 1)
        return first + datetime.timedelta(days=(6 - first.weekday()) % 7 + 1), rule
    if normalized == 'viernes anterior al tercer domingo de septiembre':
        first = datetime.date(YEAR, 9, 1)
        return first + datetime.timedelta(days=(6 - first.weekday()) % 7 + 12), rule
    match = re.fullmatch(r'(\S+) (\S+) de (\S+)', normalized)
    if match and match[1] in ORDINALS and match[2] in WEEKDAYS and match[3] in MONTHS:
        month = MONTHS[match[3]]
        days = [
            datetime.date(YEAR, month, day)
            for day in range(1, calendar.monthrange(YEAR, month)[1] + 1)
            if datetime.date(YEAR, month, day).weekday() == WEEKDAYS[match[2]]
        ]
        return days[ORDINALS[match[1]]], rule
    return None, rule


def navarra(data):
    text = section(source('ES-NC-s1', 'html'), 'FESTIVIDAD 2027', 'Código del anuncio:')
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    common = datetime.date(YEAR, 12, 3)
    for name, rule in zip(lines[::2], lines[1::2], strict=True):
        # Hiriberri/Villanueva es un concejo de Arakil. El municipio homónimo
        # figura por separado con el nombre completo «de Aezkoa».
        if name == 'HIRIBERRI/VILLANUEVA':
            continue
        if not data.lookup('31', name):
            data.unmatched['31'].add(name)
            continue
        day, note = navarra_day(rule)
        if day:
            data.add('31', name, [day, common], 's1', note)
        else:
            data.reject('31', name, f'fecha sin resolver: {rule}')


def print_audit(data, detail):
    for region, prefixes in REGIONS.items():
        doc = data.documents[region]['municipalities']
        print(f'{region}: {len(doc)}/{len(INDEX[region])}')
        for prefix in prefixes:
            missing = [(code, name) for code, name in INDEX[region].items()
                       if code.startswith(prefix) and code not in doc]
            covered = sum(code.startswith(prefix) for code in doc)
            print(f'  {prefix}: {covered}/{covered + len(missing)}; filas extraídas: {len(data.rows[prefix])}')
            if detail:
                if prefix not in ('09', '24', '47'):
                    print('    Faltan:', '; '.join(f'{code} {name}' for code, name in missing))
                print('    Sin casar:', '; '.join(sorted(data.unmatched[prefix])))
                print('    Rechazadas:', data.rejected[prefix])
                print('    Excepciones:', sorted(data.exceptions_used[prefix]))
    print('Discrepancias:', data.conflicts)
    if detail:
        for odd in data.odd:
            print('Fila especial:', *odd)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--write', action='store_true')
    parser.add_argument('--audit', action='store_true')
    args = parser.parse_args()
    data = Import()
    for prefix, names in ONLY_LOCALITIES.items():
        for name in sorted(names):
            data.reject(prefix, name, 'solo figuran núcleos')
    castilla_la_mancha(data)
    castilla_y_leon(data)
    pais_vasco(data)
    navarra(data)
    data.apply(args.write)
    print_audit(data, args.audit)


if __name__ == '__main__':
    main()
