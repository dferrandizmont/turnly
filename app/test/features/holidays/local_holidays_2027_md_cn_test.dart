import 'package:cuadrante/features/holidays/data/holiday_bundle_format.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bundle_support.dart';

/// Local holidays of 2027 of the Community of Madrid (BOCM núm. 299) and the
/// Canary Islands (BOC núm. 168 and its three amendments), read from the
/// shipped assets.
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

  test('Madrid: the capital, Boadilla del Monte and El Boalo', () async {
    final days = await localDays();
    expect(days['28079'], ['2027-05-15', '2027-11-09']); // Madrid
    expect(days['28022'], ['2027-05-17', '2027-10-04']); // Boadilla del Monte
    // El Boalo has its own row; Cerceda and Mataelpino are only núcleos.
    expect(days['28023'], ['2027-01-20', '2027-05-15']);
  });

  test(
    'Madrid: municipalities not communicated or split have no days',
    () async {
      final days = await localDays();
      for (final code in [
        '28035', // Carabaña
        '28038', // Cercedilla
        '28051', // Chapinería
        '28004', // El Álamo
        '28063', // Gargantilla del Lozoya y Pinilla de Buitrago
        '28111', // Pezuela de las Torres
        '28151', // Torrelaguna
        '28162', // Valdeolmos-Alalpardo: different days per núcleo
      ]) {
        expect(days.containsKey(code), isFalse, reason: code);
      }
      expect(days.keys.where((code) => code.startsWith('28')), hasLength(171));
    },
  );

  test(
    'Canarias: the carnival amendments move Tuesday to 23 February',
    () async {
      final days = await localDays();
      expect(days['38006'], ['2027-02-23', '2027-10-04']); // Arona
      expect(days['38005'], ['2027-02-23', '2027-09-08']); // Arico
      expect(days['38043'], ['2027-02-23', '2027-11-25']); // Tacoronte
      expect(days['38023'], ['2027-02-23', '2027-09-14']); // La Laguna
    },
  );

  test('Canarias: Tinajo and La Guancha follow their own orders', () async {
    final days = await localDays();
    expect(days['35029'], ['2027-02-09', '2027-06-24']); // Tinajo
    expect(days['38018'], ['2027-01-18', '2027-02-09']); // La Guancha
  });

  test(
    'Canarias: all 88 municipalities, hand-checked ones untouched',
    () async {
      final days = await localDays();
      expect(
        days.keys.where((c) => c.startsWith(RegExp('35|38'))),
        hasLength(88),
      );
      expect(days['38001'], ['2027-01-20', '2027-10-11']); // Adeje, untouched
      expect(days['35016'], ['2027-02-09', '2027-06-24']); // Las Palmas
      expect(days['38038'], ['2027-02-23', '2027-05-03']); // Santa Cruz
    },
  );
}
