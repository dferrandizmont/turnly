import 'package:cuadrante/features/import/domain/event_grouping.dart';
import 'package:cuadrante/features/import/domain/mapping_suggestions.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'import_support.dart';

const _d = CivilDate(2027, 1, 4);

/// QA 1.4.2 F6: reimporting Turnly's own export («Name · Code») took a
/// shorter type with other hours («Mañana» 06–14 for «Mañana QA» 07–15).
void main() {
  const mananaQa = ShiftType(
    id: 'manana-qa',
    code: 'MAÑ',
    name: 'Mañana QA',
    colorValue: 0xFFF5A524,
    category: ShiftCategory.work,
    startMinute: 7 * 60,
    endMinute: 15 * 60,
  );

  EventGroup group(String title, {int start = 7, int end = 15}) {
    final items = [
      for (final d in daysFrom(_d, 5)) timed(title, d, start, end),
    ];
    return groupEvents(items).single;
  }

  test('an exported «Name · Code» title takes the type with that name', () {
    final s = suggestMapping(group('Mañana QA · MAÑ'), [
      ...baseTypes,
      mananaQa,
    ])!;
    expect(s.type.id, 'manana-qa');
    expect(s.reason, SuggestionReason.name);
    expect(s.score, 100);
  });

  test('the name part wins even when the code was changed since', () {
    final s = suggestMapping(group('Mañana QA · MQ'), [
      ...baseTypes,
      mananaQa,
    ])!;
    expect(s.type.id, 'manana-qa');
  });

  test('a title that only contains a name with other hours is not taken', () {
    // «Mañana» is 06:00–14:00 in baseTypes; the events are 07:00–15:00.
    final s = suggestMapping(group('Mañana QA · MAÑ'), baseTypes);
    expect(s?.type.id, isNot('morning'));
    final plain = suggestMapping(group('Turno mañana'), baseTypes);
    expect(plain?.type.id, isNot('morning'));
  });

  test('a similar title with the same hours is still suggested', () {
    final s = suggestMapping(
      group('Turno mañana', start: 6, end: 14),
      baseTypes,
    )!;
    expect(s.type.id, 'morning');
    expect(s.reason, SuggestionReason.similar);
  });
}
