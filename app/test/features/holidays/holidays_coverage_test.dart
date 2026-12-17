import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/holidays_coverage.dart';
import '../../support/test_storage.dart' show makeTempDir;

const _regenerate = 'Run: dart run tool/holidays_coverage.dart (from app/)';

Map<String, Object?> _source(String name, {List<Object?>? also}) => {
  'url': 'https://example.org/$name',
  'ref': 'Ref $name',
  'published': '2026-01-01',
  'also': ?also,
};

/// A tiny bundle: Spain 2027 with national days, two regions with regional
/// days, one region with partial local coverage (with an `also` source), one
/// fully covered, the other 17 with no local file, and a country.
Directory _fixture() {
  final dir = makeTempDir('coverage');
  void write(String path, Object json) {
    File('${dir.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(json));
  }

  write('manifest.json', {
    'schema': 1,
    'bundleVersion': '2027-01-01.deadbeef',
    'files': [
      {
        'path': '2027/es.json',
        'year': 2027,
        'scope': 'es',
        'source': _source('boe'),
      },
      {
        'path': '2027/municipal/ES-RI.json',
        'year': 2027,
        'scope': 'municipal',
        'region': 'ES-RI',
        'source': _source('bor', also: [_source('extra')]),
      },
      {
        'path': '2027/municipal/ES-CE.json',
        'year': 2027,
        'scope': 'municipal',
        'region': 'ES-CE',
        'source': _source('bocce'),
      },
      {
        'path': '2027/mx.json',
        'year': 2027,
        'scope': 'country',
        'country': 'MX',
        'source': {
          'url': 'https://github.com/vacanza/holidays',
          'ref':
              "python-holidays 0.107 (MIT), country_holidays('MX', years=2027)",
          'published': '2026-11-06',
        },
      },
      {'path': 'municipalities.json', 'year': null, 'scope': 'municipalities'},
    ],
  });
  write('municipalities.json', {
    'schema': 1,
    'regions': {
      'ES-RI': {'26001': 'Ábalos', '26002': 'Agoncillo', '26003': 'Alcanadre'},
      'ES-CE': {'51001': 'Ceuta'},
      'ES-AN': {'04001': 'Abla'},
    },
  });
  write('2027/es.json', {
    'schema': 1,
    'year': 2027,
    'national': [
      {'date': '2027-01-01', 'name': 'Año Nuevo'},
      {'date': '2027-05-01', 'name': 'Fiesta del Trabajo'},
    ],
    'regional': {
      'ES-RI': [
        {'date': '2027-06-09', 'name': 'Día de La Rioja', 'origin': 'regional'},
      ],
    },
  });
  write('2027/municipal/ES-RI.json', {
    'schema': 1,
    'year': 2027,
    'region': 'ES-RI',
    'municipalities': {
      '26001': [
        {'date': '2027-08-03'},
      ],
      '26002': [
        {'date': '2027-09-08'},
      ],
    },
  });
  write('2027/municipal/ES-CE.json', {
    'schema': 1,
    'year': 2027,
    'region': 'ES-CE',
    'municipalities': {
      '51001': [
        {'date': '2027-08-05'},
      ],
    },
  });
  return dir;
}

void main() {
  test('the committed HOLIDAYS.md matches the bundle', () {
    final committed = File('../HOLIDAYS.md');
    expect(
      committed.existsSync(),
      isTrue,
      reason: 'HOLIDAYS.md is missing. $_regenerate',
    );
    expect(
      committed.readAsStringSync().replaceAll('\r\n', '\n'),
      renderHolidaysCoverage(Directory('assets/holidays')),
      reason: 'HOLIDAYS.md is out of date. $_regenerate',
    );
  });

  group('renderHolidaysCoverage', () {
    late String page;
    setUp(() => page = renderHolidaysCoverage(_fixture()));

    test('names the bundle and has no date or CRLF', () {
      expect(page, contains('`2027-01-01.deadbeef`'));
      expect(page, isNot(contains('\r')));
      expect(page.endsWith('\n'), isTrue);
      expect(page, contains('### 2027'));
      expect(page, contains('National: 2 days. Source: [Ref boe]'));
    });

    test(
      'a region with partial local coverage shows its share and sources',
      () {
        final row = page
            .split('\n')
            .firstWhere((l) => l.startsWith('| La Rioja'));
        expect(row, contains('| 1 |'));
        expect(row, contains('2 of 3 municipalities (66.7 %)'));
        expect(row, contains('[Ref bor](https://example.org/bor)'));
        // The `also` source.
        expect(row, contains('<br>[Ref extra](https://example.org/extra)'));
        expect(page, contains('- La Rioja: 2 of 3'));
      },
    );

    test('a complete region is not listed as missing', () {
      expect(page, contains('1 of 1 municipalities (100.0 %)'));
      expect(page, isNot(contains('- Ceuta')));
    });

    test('a region with no local file is listed as missing', () {
      final row = page
          .split('\n')
          .firstWhere((l) => l.startsWith('| Andalucía'));
      expect(row, contains('| missing |'));
      expect(page, contains('- Andalucía: no local file'));
    });

    test('other countries are national only, with the library version', () {
      expect(page, contains('| Mexico (MX) | 2027 |'));
      expect(
        page,
        contains(
          '[python-holidays 0.107 (MIT)](https://github.com/vacanza/holidays)',
        ),
      );
    });

    test('is deterministic', () {
      final dir = _fixture();
      expect(renderHolidaysCoverage(dir), renderHolidaysCoverage(dir));
    });
  });
}
