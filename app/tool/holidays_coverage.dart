// Writes HOLIDAYS.md (repository root): which public holidays the app bundles,
// per country, region and year, and from which official source. It reads only
// the bundle that ships in the app (assets/holidays/).
//
//   dart run tool/holidays_coverage.dart            # writes ../HOLIDAYS.md
//   dart run tool/holidays_coverage.dart --check    # fails if it is stale
//
// The output is deterministic (same bundle, same bytes, LF line endings) and
// carries no date or time: the manifest's `bundleVersion` says which bundle it
// describes. test/features/holidays/holidays_coverage_test.dart fails when the
// committed file is stale.
import 'dart:convert';
import 'dart:io';

import 'package:cuadrante/features/holidays/data/holiday_bundle_format.dart'
    show islandHolidayPrefix;
import 'package:cuadrante/features/holidays/domain/holiday_country.dart';
import 'package:cuadrante/features/holidays/domain/spanish_regions.dart';

/// Renders the coverage page of the bundle in [bundleDir] (`assets/holidays`).
String renderHolidaysCoverage(Directory bundleDir) {
  Map<String, dynamic> readJson(String relative) =>
      jsonDecode(File('${bundleDir.path}/$relative').readAsStringSync())
          as Map<String, dynamic>;

  final manifest = readJson('manifest.json');
  final files = [
    for (final f in manifest['files'] as List) f as Map<String, dynamic>,
  ];
  final denominators =
      (readJson('municipalities.json')['regions'] as Map<String, dynamic>).map(
        (code, m) => MapEntry(code, (m as Map).length),
      );

  final regions = [...spanishRegions]..sort((a, b) => a.name.compareTo(b.name));
  final spainYears = {
    for (final f in files)
      if (f['scope'] == 'es') f['year'] as int,
  }.toList()..sort((a, b) => b.compareTo(a));

  final out = StringBuffer()
    ..writeln('# Bundled public holidays')
    ..writeln()
    ..writeln(
      'Turnly bundles public holidays inside the app, so they work offline. '
      'For Spain they come only from official bulletins (BOE, regional '
      'gazettes and provincial BOPs); other countries are national only.',
    )
    ..writeln(
      'The format and how the files are built are in '
      '[docs/festivos.md](docs/festivos.md).',
    )
    ..writeln()
    ..writeln(
      'This file is generated, do not edit it by hand. Regenerate it with '
      '`dart run tool/holidays_coverage.dart` from `app/`.',
    )
    ..writeln()
    ..writeln('Bundle version: `${manifest['bundleVersion']}`.')
    ..writeln()
    ..writeln('## Spain')
    ..writeln()
    ..writeln(
      'Local holidays count the municipalities with at least one day of their '
      'own. The Canary island holidays reach all 88 municipalities of the '
      'Canaries and are not counted as local.',
    );

  for (final year in spainYears) {
    final es = files.firstWhere((f) => f['scope'] == 'es' && f['year'] == year);
    final esData = readJson(es['path'] as String);
    final national = (esData['national'] as List).length;
    final regional = esData['regional'] as Map<String, dynamic>;
    final municipal = {
      for (final f in files)
        if (f['scope'] == 'municipal' && f['year'] == year)
          f['region'] as String: f,
    };

    out
      ..writeln()
      ..writeln('### $year')
      ..writeln()
      ..writeln('National: $national days. Source: ${_link(es['source'])}')
      ..writeln()
      ..writeln('| Community | Regional days | Local holidays | Source |')
      ..writeln('| --- | ---: | --- | --- |');

    final missing = <String>[];
    for (final r in regions) {
      final days = (regional[r.code] as List?)?.length ?? 0;
      final file = municipal[r.code];
      var local = 'missing';
      var sources = '';
      if (file != null) {
        final data = readJson(file['path'] as String);
        // Canary island holidays go to every municipality of the island: a
        // municipality only counts when it has a local day of its own.
        final covered = (data['municipalities'] as Map).values
            .where(
              (days) => (days as List).any(
                (d) => !((d as Map)['name'] as String? ?? '').startsWith(
                  islandHolidayPrefix,
                ),
              ),
            )
            .length;
        final total = denominators[r.code] ?? covered;
        final pct = total == 0 ? 0.0 : covered * 100 / total;
        local = '$covered of $total municipalities (${_percent(pct)} %)';
        sources = _sources(file['source']);
        if (covered < total) missing.add('${r.name}: $covered of $total');
      } else {
        missing.add('${r.name}: no local file');
      }
      out.writeln('| ${r.name} | $days | $local | $sources |');
    }

    out
      ..writeln()
      ..writeln('Missing local holidays:');
    if (missing.isEmpty) {
      out.writeln('- none');
    } else {
      for (final m in missing) {
        out.writeln('- $m');
      }
    }
  }

  // Other countries: national only, from python-holidays.
  final byCountry = <String, List<Map<String, dynamic>>>{};
  for (final f in files) {
    if (f['scope'] == 'country') {
      byCountry.putIfAbsent(f['country'] as String, () => []).add(f);
    }
  }
  final countries = byCountry.keys.toList()
    ..sort((a, b) => _countryName(a).compareTo(_countryName(b)));
  out
    ..writeln()
    ..writeln('## Other countries')
    ..writeln()
    ..writeln('National holidays only.')
    ..writeln()
    ..writeln('| Country | Years | Source |')
    ..writeln('| --- | --- | --- |');
  for (final code in countries) {
    final entries = byCountry[code]!;
    final years =
        (entries.map((f) => f['year'] as int).toSet().toList()..sort()).join(
          ', ',
        );
    final seen = <String>{};
    final links = <String>[];
    for (final f in entries) {
      final source = f['source'] as Map<String, dynamic>;
      final ref = (source['ref'] as String).split(', country_holidays(').first;
      final link = _linkOf(source['url'] as String, ref);
      if (seen.add(link)) links.add(link);
    }
    out.writeln(
      '| ${_countryName(code)} ($code) | $years | ${links.join('<br>')} |',
    );
  }

  return '${out.toString().trimRight()}\n';
}

String _countryName(String code) => countryByCode(code)?.nameIn('en') ?? code;

String _percent(double value) {
  // One decimal, rounded half up, without Intl so the output never depends on
  // the locale of the machine.
  final tenths = (value * 10).round();
  return '${tenths ~/ 10}.${tenths % 10}';
}

String _escape(String text) => text
    .replaceAll(r'\', r'\\')
    .replaceAll('|', r'\|')
    .replaceAll('[', r'\[')
    .replaceAll(']', r'\]')
    .replaceAll('\n', ' ');

String _linkOf(String url, String ref) =>
    '[${_escape(ref)}](${url.replaceAll(' ', '%20').replaceAll(')', '%29')})';

String _link(Object? source) {
  final s = source! as Map<String, dynamic>;
  return _linkOf(s['url'] as String, s['ref'] as String);
}

/// The main source plus its `also` sources, one per line of the cell.
String _sources(Object? source) {
  final s = source! as Map<String, dynamic>;
  return [
    _link(s),
    for (final extra in (s['also'] as List? ?? const [])) _link(extra),
  ].join('<br>');
}

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final text = renderHolidaysCoverage(Directory('assets/holidays'));
  final target = File('../HOLIDAYS.md');
  if (check) {
    final current = target.existsSync() ? target.readAsStringSync() : null;
    if (current?.replaceAll('\r\n', '\n') != text) {
      stderr.writeln(
        'HOLIDAYS.md is out of date. Run: '
        'dart run tool/holidays_coverage.dart (from app/)',
      );
      exit(1);
    }
    stdout.writeln('HOLIDAYS.md is up to date.');
    return;
  }
  target.writeAsStringSync(text);
  stdout.writeln('Wrote ${target.path}.');
}
