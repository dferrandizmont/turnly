import 'package:cuadrante/features/import/domain/event_grouping.dart';
import 'package:cuadrante/features/import/domain/mapping_suggestions.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/shift_types/domain/shift_type_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import 'import_support.dart';

const _d = CivilDate(2026, 10, 19);

/// «Mañana» is 07:00-15:00 now; up to 31 October it was 06:00-14:00.
final Schedule _edited = Schedule(
  shiftTypes: const [
    ShiftType(
      id: 'morning',
      code: 'M',
      name: 'Mañana',
      colorValue: 0xFFF5A524,
      category: ShiftCategory.work,
      startMinute: 7 * 60,
      endMinute: 15 * 60,
    ),
  ],
  shiftTypeVersions: {
    'morning': [
      ShiftTypeVersion(
        until: const CivilDate(2026, 10, 31),
        terms: ShiftTerms.of(morning),
      ),
    ],
  },
);

const _split = ShiftType(
  id: 'split',
  code: 'P',
  name: 'Partido',
  colorValue: 0xFF336699,
  category: ShiftCategory.work,
  startMinute: 6 * 60,
  endMinute: 14 * 60,
  segment2StartMinute: 17 * 60,
  segment2DurationMinutes: 4 * 60,
);

void main() {
  group('a type whose hours changed «only from today»', () {
    /// «Mañana» mostly 09:00-17:00, with 07:00-15:00 on [days].
    EventGroup variant(List<CivilDate> days) => groupEvents([
      for (final d in daysFrom(const CivilDate(2026, 12, 1), 9))
        timed('Mañana', d, 9, 17),
      for (final d in days) timed('Mañana', d, 7, 15),
    ]).last;

    test('is suggested only when every day has those hours', () {
      final after = variant(const [CivilDate(2026, 11, 5)]);
      expect(
        suggestMapping(after, _edited.shiftTypes, schedule: _edited)!.type.id,
        'morning',
      );
      final across = variant(const [_d, CivilDate(2026, 11, 5)]);
      expect(
        suggestMapping(across, _edited.shiftTypes, schedule: _edited),
        isNull,
      );
      final onDays = typesOnDays(across, _edited.shiftTypes.single, _edited);
      expect(onDays.map((t) => changesHours(across, t)), [true, false]);
    });

    test('is not suggested by hours alone either', () {
      EventGroup turno(CivilDate from) => groupEvents([
        for (final d in daysFrom(from, 5)) timed('Turno', d, 7, 15),
      ]).single;
      expect(
        suggestMapping(
          turno(const CivilDate(2026, 11, 2)),
          _edited.shiftTypes,
          schedule: _edited,
        )!.reason,
        SuggestionReason.times,
      );
      expect(
        suggestMapping(turno(_d), _edited.shiftTypes, schedule: _edited),
        isNull,
      );
    });
  });

  test('by hours alone, a split type only takes split days and back', () {
    final plain = groupEvents([
      for (final d in daysFrom(_d, 5)) timed('Turno', d, 6, 14),
    ]).single;
    expect(suggestMapping(plain, const [_split]), isNull);
    expect(suggestMapping(plain, const [_split, morning])!.type.id, 'morning');
    final split = groupEvents([
      for (final d in daysFrom(_d, 5)) ...[
        timed('Turno', d, 6, 14),
        timed('Turno', d, 17, 21),
      ],
    ]).single;
    expect(suggestMapping(split, const [morning]), isNull);
    expect(suggestMapping(split, const [morning, _split])!.type.id, 'split');
  });

  test('the codes of new types are never one already used', () {
    final groups = groupEvents([
      for (final d in daysFrom(_d, 5)) timed('M', d, 6, 14),
      timed('M', _d.addDays(5), 9, 17),
      timed('M', _d.addDays(6), 10, 18),
      timed('M', _d.addDays(7), 11, 19),
    ]);
    final drafts = <ShiftTypeDraft>[];
    for (final group in groups.where((g) => g.isVariant)) {
      drafts.add(draftFromGroup(group, existing: baseTypes, alsoTaken: drafts));
    }
    final codes = [for (final d in drafts) d.code.toLowerCase()];
    expect(codes, hasLength(3));
    expect(codes.toSet(), hasLength(3));
    final taken = {for (final t in baseTypes) t.code.toLowerCase()};
    expect(codes.where(taken.contains), isEmpty);
    for (final draft in drafts) {
      expect(draft.validate(others: baseTypes), isEmpty);
    }
  });

  group('importing again finds the type made for other hours', () {
    for (final title in ['M', 'Urgencias de pediatría planta 3']) {
      test('«$title»', () {
        final usual = ShiftType(
          id: 'usual',
          code: 'U',
          name: title.length > maxShiftNameLength ? 'Urgencias' : title,
          colorValue: 0xFF336699,
          category: ShiftCategory.work,
          startMinute: 7 * 60,
          endMinute: 15 * 60,
        );
        List<EventGroup> read() => groupEvents([
          for (final d in daysFrom(_d, 5)) timed(title, d, 7, 15),
          timed(title, _d.addDays(7), 9, 17),
        ]);
        final draft = draftFromGroup(read().last, existing: [usual]);
        expect(draft.name.length, lessThanOrEqualTo(maxShiftNameLength));
        final made = draft.toShiftType('made');

        final again = read();
        expect(suggestMapping(again.last, [usual, made])!.type.id, 'made');
        expect(suggestMapping(again.first, [usual, made])!.type.id, 'usual');
        // Alone in a narrower range, those hours still go to their type.
        final alone = groupEvents([timed(title, _d.addDays(7), 9, 17)]).single;
        expect(suggestMapping(alone, [usual, made])!.type.id, 'made');

        // Not once the type has other hours.
        final changed = ShiftType(
          id: made.id,
          code: made.code,
          name: made.name,
          colorValue: made.colorValue,
          category: made.category,
          startMinute: 10 * 60,
          endMinute: 18 * 60,
        );
        expect(suggestMapping(again.last, [usual, changed]), isNull);
      });
    }
  });

  test('a free code is found when every letter with a number is used', () {
    final taken = [
      morning,
      for (final letter in 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split(''))
        for (var n = 2; n <= 99; n++)
          ShiftType(
            id: '$letter$n',
            code: '$letter$n',
            name: '$letter$n',
            colorValue: 0xFF336699,
            category: ShiftCategory.work,
          ),
    ];
    final group = groupEvents([timed('M', _d, 9, 17)]).single;
    final draft = draftFromGroup(group, existing: taken);
    expect(draft.code, isNotEmpty);
    expect(draft.code.length, lessThanOrEqualTo(maxShiftCodeLength));
    expect({
      for (final t in taken) t.code.toLowerCase(),
    }, isNot(contains(draft.code.toLowerCase())));
  });

  test('a day with two events is one example date', () {
    final group = groupEvents([
      for (final d in daysFrom(_d, 3)) ...[
        timed('Partido', d, 9, 13),
        timed('Partido', d, 17, 21),
      ],
    ]).single;
    expect(group.sampleDates, daysFrom(_d, 3));
    expect(group.hours, [(9 * 60, 13 * 60), (17 * 60, 21 * 60)]);
    expect(group.timedDates, daysFrom(_d, 3));
  });
}
