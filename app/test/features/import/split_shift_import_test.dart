import 'package:cuadrante/features/calendar_export/domain/export_events.dart';
import 'package:cuadrante/features/calendar_export/domain/ics_events.dart';
import 'package:cuadrante/features/calendar_export/domain/ics_writer.dart';
import 'package:cuadrante/features/import/data/device_events_reader.dart';
import 'package:cuadrante/features/import/domain/event_grouping.dart';
import 'package:cuadrante/features/import/domain/ics_expansion.dart';
import 'package:cuadrante/features/import/domain/ics_parser.dart';
import 'package:cuadrante/features/import/domain/import_models.dart';
import 'package:cuadrante/features/import/domain/import_plan.dart';
import 'package:cuadrante/features/import/domain/mapping_suggestions.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/calendar_export/domain/device_calendar_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'import_support.dart';

/// Turnly writes a split shift as two events with the same title: importing
/// them back must give the split type again, once per day.
const _partido = ShiftType(
  id: 'partido',
  code: 'P',
  name: 'Partido',
  colorValue: 0xFF336699,
  category: ShiftCategory.work,
  startMinute: 9 * 60,
  endMinute: 13 * 60,
  segment2StartMinute: 17 * 60,
  segment2DurationMinutes: 4 * 60,
);

const _from = CivilDate(2026, 10, 19);
const _to = CivilDate(2026, 10, 23);
const _range = ImportRange(_from, _to);
const _types = [...baseTypes, _partido];

final Schedule _empty = Schedule(shiftTypes: _types);

final Schedule _source = Schedule(
  shiftTypes: _types,
  entries: {
    for (final day in daysFrom(_from, 5))
      day: DayEntry(date: day, shiftTypeIds: const ['partido']),
  },
);

/// Imports [occurrences] with the suggestions of the mapping step.
void _expectSplitTypeBack(List<EventOccurrence> occurrences) {
  expect(occurrences, hasLength(10));
  final group = groupEvents(occurrences).single;
  expect((group.startMinute, group.endMinute), (9 * 60, 13 * 60));
  expect(
    (group.segment2StartMinute, group.segment2EndMinute),
    (17 * 60, 21 * 60),
  );
  expect(group.count, 5);
  final suggestion = suggestMapping(group, _types)!;
  expect(suggestion.type.id, 'partido');
  expect(changesHours(group, suggestion.type), isFalse);

  final plan = buildImportPlan(
    schedule: _empty,
    occurrences: occurrences,
    mappings: {group.key: MapToType(suggestion.type.id)},
    policy: ConflictPolicy.replace,
  );
  expect(plan.newTypes, isEmpty);
  expect(plan.ignoredEvents, 0);
  for (final day in daysFrom(_from, 5)) {
    expect(plan.result.resolve(day).shiftIds, ['partido']);
  }
}

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('a round trip through an .ics of Turnly', () {
    final text = const IcsWriter().write(
      events: buildIcsEvents(
        _source,
        calendarId: 'main',
        from: _from,
        to: _to,
        location: tz.getLocation('Europe/Madrid'),
      ),
      stamp: DateTime.utc(2026, 10, 1),
    );
    _expectSplitTypeBack(expandIcs(parseIcs(text), _range).occurrences);
  });

  test('a round trip through the phone calendar', () {
    final exported = buildExportEvents(
      _source,
      calendarId: 'main',
      from: _from,
      to: _to,
    );
    final events = [
      for (final (i, e) in exported.indexed)
        rawEventFromDevice(
          DeviceEvent(
            instanceId: '$i',
            calendarId: 'phone',
            title: e.title,
            start: e.start,
            end: e.end,
            allDay: e.allDay,
          ),
        ),
    ];
    _expectSplitTypeBack(expandEvents(events, _range).occurrences);
  });

  test('a day with only one of the two stretches is another group', () {
    final events = [
      for (final day in daysFrom(_from, 4)) ...[
        timed('Partido', day, 9, 13),
        timed('Partido', day, 17, 21),
      ],
      timed('Partido', _to, 9, 13),
    ];
    final groups = groupEvents(events);
    expect(groups.map((g) => g.count), [4, 1]);
    final usual = groups.first;
    final morningOnly = groups.last;
    expect(suggestMapping(usual, _types)!.type.id, 'partido');
    expect(morningOnly.isVariant, isTrue);
    expect(morningOnly.segment2StartMinute, isNull);
    expect(suggestMapping(morningOnly, _types), isNull);
    expect(changesHours(morningOnly, _partido), isTrue);

    final draft = draftFromGroup(morningOnly, existing: _types);
    expect(draft.name, 'Partido 09:00–13:00');
    final plan = buildImportPlan(
      schedule: _empty,
      occurrences: events,
      mappings: {
        usual.key: const MapToType('partido'),
        morningOnly.key: CreateType('new-1', draft),
      },
      policy: ConflictPolicy.replace,
    );
    expect(plan.result.resolve(_from).shiftIds, ['partido']);
    expect(plan.result.resolve(_to).shiftIds, ['new-1']);
  });

  test('other split hours get a split type of their own', () {
    final groups = groupEvents([
      for (final day in daysFrom(_from, 3)) ...[
        timed('Partido', day, 9, 13),
        timed('Partido', day, 17, 21),
      ],
      timed('Partido', _to, 10, 14),
      timed('Partido', _to, 16, 20),
    ]);
    final draft = draftFromGroup(groups.last, existing: _types);
    expect(draft.name, 'Partido 10–14/16–20');
    final type = draft.toShiftType('new-1');
    expect(changesHours(groups.last, type), isFalse);
  });

  test('three stretches in a day fit no shift type', () {
    final group = groupEvents([
      timed('Partido', _from, 9, 13),
      timed('Partido', _from, 14, 16),
      timed('Partido', _from, 17, 21),
    ]).single;
    expect(group.moreSegments, isTrue);
    expect(changesHours(group, _partido), isTrue);
    expect(
      changesHours(
        group,
        draftFromGroup(group, existing: _types).toShiftType('x'),
      ),
      isTrue,
    );
  });
}
