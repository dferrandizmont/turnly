import 'package:cuadrante/features/holidays/data/holiday_bundle_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bundle_support.dart';

/// Local holidays of 2027 of Catalonia (DOGC núm. 9816, Ordre EMT/252/2026),
/// read from the shipped assets.
void main() {
  Future<Map<String, List<String>>> localDays() async {
    final days = <String, List<String>>{};
    for (final e in await shippedEntries()) {
      final code = e.municipalityCode;
      if (code != null && e.date.year == 2027 && isBundledLocalOf(e, code)) {
        days.putIfAbsent(code, () => []).add(e.date.toIso());
      }
    }
    return {
      for (final entry in days.entries) entry.key: [...entry.value]..sort(),
    };
  }

  test('Barcelona, Girona and Terrassa', () async {
    final days = await localDays();
    expect(days['08019'], ['2027-05-17', '2027-09-24']); // Barcelona
    expect(days['17079'], ['2027-07-26', '2027-10-29']); // Girona
    // 25 March is Holy Thursday: kept as published.
    expect(days['08279'], ['2027-03-25', '2027-07-05']); // Terrassa
  });

  test('Aiguamúrcia keeps its own days, not those of Santes Creus', () async {
    final days = await localDays();
    expect(days['43001'], ['2027-08-16', '2027-12-13']);
  });

  test('inverted articles resolve to the right municipality', () async {
    final days = await localDays();
    expect(days['43108'], [
      '2027-01-07',
      '2027-03-25',
    ]); // El Pla de Santa Maria
    expect(days['08101'], ['2027-05-17', '2027-09-24']); // L'Hospitalet
  });

  test('official names longer than the bulletin one still match', () async {
    final days = await localDays();
    expect(days['17034'], [
      '2027-07-12',
      '2027-11-11',
    ]); // Calonge i Sant Antoni
    expect(days['25057'], ['2027-09-08', '2027-10-08']); // Es Bòrdes
  });

  test('no proposal, per-núcleo days and núcleos have no entry', () async {
    final days = await localDays();
    for (final code in [
      '08296', // Vallromanes: Proposta no formulada
      '08298', // Vic: Proposta no formulada
      '08273', // Subirats: days only per núcleo
      '08058', // Castellet i la Gornal: days only per núcleo
      '17029', // Boadella i les Escaules: only listed as núcleos of Biure
    ]) {
      expect(days.containsKey(code), isFalse, reason: code);
    }
  });

  test('862 of the 947 municipalities of Catalonia have both days', () async {
    final days = await localDays();
    final catalan = days.entries.where(
      (e) => RegExp('^(08|17|25|43)').hasMatch(e.key),
    );
    expect(catalan, hasLength(862));
    for (final entry in catalan) {
      expect(entry.value, hasLength(2), reason: entry.key);
    }
  });
}
