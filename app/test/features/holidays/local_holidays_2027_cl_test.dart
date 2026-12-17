import 'package:cuadrante/features/holidays/data/holiday_bundle_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bundle_support.dart';

/// Local holidays of 2027 of the provinces of León (BOP núm. 144), Burgos
/// (BOP núm. 145 and its complement, BOP núm. 202) and Valladolid (BOP núm.
/// 2026/129 and its complement, BOP 2026/204), read from the shipped assets.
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

  test('León: the capital and Ponferrada', () async {
    final days = await localDays();
    expect(days['24089'], ['2027-06-24', '2027-10-05']); // León
    expect(days['24115'], ['2027-09-08', '2027-09-09']); // Ponferrada
    // Printed under their old names in the annex.
    expect(days['24039'], ['2027-02-03', '2027-05-18']); // Carrizo
    expect(days['24193'], ['2027-01-28', '2027-05-31']); // La Vecilla
  });

  test('León: not communicated, or days per núcleo, have no days', () async {
    final days = await localDays();
    for (final code in [
      '24008', // Astorga: not in the annex
      '24056', // Cistierna: not in the annex
      '24001', // Acebedo: own row plus «para todo el municipio» plus núcleos
      '24130', // Riaño: same
      '24176', // Valdefuentes del Páramo: one day per núcleo
    ]) {
      expect(days.containsKey(code), isFalse, reason: code);
    }
    expect(days.keys.where((code) => code.startsWith('24')), hasLength(146));
  });

  test('Burgos: Abajas and Aranda de Duero from the original, the capital '
      'from the complement', () async {
    final days = await localDays();
    expect(days['09001'], ['2027-05-15', '2027-09-14']); // Abajas
    expect(days['09018'], ['2027-09-13', '2027-09-14']); // Aranda de Duero
    expect(days['09059'], ['2027-06-04', '2027-06-29']); // Burgos (BOP 202)
  });

  test('Burgos: obvious misprints are read as the municipality, '
      'núcleos are not municipalities', () async {
    final days = await localDays();
    expect(days['09102'], ['2027-09-14', '2027-09-24']); // Cillaperlata
    expect(days['09180'], ['2027-05-15', '2027-11-11']); // Iglesias
    expect(days['09023'], ['2027-06-04', '2027-06-29']); // Arcos de la Llana
    // Hontoria de Valdearados prints a 2026 date: left out.
    expect(days.containsKey('09164'), isFalse);
    // Valle de las Navas and Sasamón only list their villages.
    expect(days.containsKey('09904'), isFalse);
    expect(days['09363'], ['2027-05-15', '2027-09-08']); // Sasamón itself
    expect(days.keys.where((code) => code.startsWith('09')), hasLength(181));
  });

  test(
    'Valladolid: the complement wins over the original resolution',
    () async {
      final days = await localDays();
      expect(days['47186'], ['2027-05-13', '2027-09-08']); // Valladolid
      expect(days['47067'], ['2027-05-15', '2027-06-24']); // Fuente el Sol
    },
  );

  test('Valladolid: municipalities with similar names keep their own '
      'days', () async {
    final days = await localDays();
    expect(days['47068'], ['2027-02-01', '2027-12-27']); // Fuente-Olmedo
    expect(days['47001'], ['2027-05-06', '2027-08-28']); // Adalia
    // Printed shorter than the INE name.
    expect(days['47012'], ['2027-05-17', '2027-08-17']); // Bahabón
  });

  test(
    'Valladolid: «No comunicada» has no days, one day stays one day',
    () async {
      final days = await localDays();
      expect(days.containsKey('47021'), isFalse); // Bocigas
      expect(days.containsKey('47163'), isFalse); // Tiedra
      expect(days['47126'], ['2027-05-15']); // Puras: only the first one
      expect(days.keys.where((code) => code.startsWith('47')), hasLength(215));
    },
  );
}
