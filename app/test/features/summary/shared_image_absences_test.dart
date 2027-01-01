import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/summary/presentation/month_image.dart';
import 'package:cuadrante/features/year/application/year_summary.dart';
import 'package:cuadrante/features/year/presentation/year_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Astra audit of 30-dec-2026, «Compartir G1»: the shared pictures of the
// month and of the year showed the sick leaves with their name, code and
// colour.

const _leaveColor = 0xFFD6409F;

const _morning = ShiftType(
  id: 'm',
  code: 'M',
  name: 'Mañana',
  colorValue: 0xFFF5A524,
  category: ShiftCategory.work,
  startMinute: 360,
  endMinute: 840,
);

const _leave = ShiftType(
  id: 'b',
  code: 'BJ',
  name: 'Baja medica XQZ',
  colorValue: _leaveColor,
  category: ShiftCategory.absence,
);

const _alone = CivilDate(2026, 10, 5);
const _mixed = CivilDate(2026, 10, 6);

final _schedule = Schedule(
  shiftTypes: const [_morning, _leave],
  entries: {
    _alone: const DayEntry(date: _alone, shiftTypeIds: ['b']),
    _mixed: const DayEntry(date: _mixed, shiftTypeIds: ['m', 'b']),
  },
);

/// An absence until the 5th, a rest day afterwards.
final _former = Schedule(
  shiftTypes: const [
    ShiftType(
      id: 'z',
      code: 'Z',
      name: 'Permiso XQZ',
      colorValue: _leaveColor,
      category: ShiftCategory.rest,
    ),
  ],
  shiftTypeVersions: const {
    'z': [
      ShiftTypeVersion(
        until: _alone,
        terms: ShiftTerms(category: ShiftCategory.absence),
      ),
    ],
  },
  entries: {
    _alone: const DayEntry(date: _alone, shiftTypeIds: ['z']),
    _mixed: const DayEntry(date: _mixed, shiftTypeIds: ['z']),
  },
);

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _pump(WidgetTester tester, Widget tree) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Align(alignment: Alignment.topLeft, child: tree));
}

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  testWidgets('the picture of the month carries no absence', (tester) async {
    await _pump(
      tester,
      monthImageTree(
        month: _alone,
        schedule: _schedule,
        holidays: const {},
        weekStart: 1,
      ),
    );
    expect(find.text('BJ'), findsNothing);
    expect(find.textContaining('XQZ'), findsNothing);
    expect(_key('year-legend-b'), findsNothing);
    // The work shift of the mixed day stays, and so does its count.
    expect(
      find.descendant(
        of: _key('share-day-2026-10-06'),
        matching: find.text('M'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _key('year-legend-m'), matching: find.text('1 día')),
      findsOneWidget,
    );
  });

  test('the legend takes each type as its days had it', () {
    final days = _former.resolveRange(_alone, _alone);
    final summary = summarizeDays(_former, days);
    expect(summary.types['z']!.category, ShiftCategory.absence);
    expect(_former.shiftTypeById('z')!.category, ShiftCategory.rest);
  });

  testWidgets('a former absence is only counted for its later days', (
    tester,
  ) async {
    await _pump(
      tester,
      monthImageTree(
        month: _alone,
        schedule: _former,
        holidays: const {},
        weekStart: 1,
      ),
    );
    expect(
      find.descendant(
        of: _key('share-day-2026-10-05'),
        matching: find.text('Z'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(of: _key('year-legend-z'), matching: find.text('1 día')),
      findsOneWidget,
    );
  });

  testWidgets('the picture of the year carries no absence', (tester) async {
    await _pump(
      tester,
      yearImageTree(
        year: 2026,
        schedule: _schedule,
        holidays: const {},
        today: const CivilDate(2026, 10, 19),
        weekStart: 1,
      ),
    );
    expect(find.text('BJ'), findsNothing);
    expect(find.textContaining('XQZ'), findsNothing);
    expect(_key('year-legend-b'), findsNothing);
    expect(_key('year-code-2026-10-05-b'), findsNothing);
    expect(_key('year-code-2026-10-06-b'), findsNothing);
    // An absence alone leaves the square of a day without shift.
    expect(
      tester.widget(_key('year-day-2026-10-05')),
      isA<ColoredBox>(),
    );
    expect(_key('year-code-2026-10-06-m'), findsOneWidget);
    expect(_key('year-legend-m'), findsOneWidget);
  });
}
