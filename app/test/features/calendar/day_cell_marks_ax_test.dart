import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/icons/app_icons.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/schedule/data/schedule_repository.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

/// F7 of the 1.3.0 QA: on an iPhone at the largest accessibility text size
/// (AX3, about x3.1) the day number takes the whole width of its cell, and on
/// a day with the clip of a note (and the dot of a holiday or the plus of
/// extras) but no swap, the marks sat on top of the number. They now go on a
/// row under the number, as the swap glyph does since F1.
///
/// 12 October is a national holiday: it gets a note (the clip) and the plus of
/// overtime. The 13th gets a note and an early leave.
void main() {
  setUpAll(() async {
    await initializeLocale();
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });
  tearDownAll(() => AppTypography.debugFamily = null);

  const holiday = CivilDate(2026, 10, 12);
  const plain = CivilDate(2026, 10, 13);

  Future<void> prepare(ScheduleRepository repository) => repository.apply(
    'main',
    ScheduleChange(
      patch: EntriesPatch({
        holiday: EntryChange(
          null,
          const DayEntry(
            date: holiday,
            shiftTypeIds: ['morning'],
            note: 'Nota',
            overtimeMinutes: 45,
          ),
        ),
        plain: EntryChange(
          null,
          const DayEntry(
            date: plain,
            shiftTypeIds: ['afternoon'],
            note: 'Nota',
            earlyLeaveMinutes: 15,
          ),
        ),
      }),
    ),
  );

  for (final width in const [320.0, 360.0, 393.0, 430.0]) {
    for (final scale in const [1.0, 2.0, 3.1]) {
      testWidgets(
        'the marks of a note stay clear of the number and the code at '
        '$width dp, text x$scale',
        (tester) async {
          await pumpCalendar(
            tester,
            size: Size(width, 900),
            textScale: scale,
            prepare: prepare,
          );
          for (final date in [holiday, plain]) {
            await revealCell(tester, date);
            final box = tester.getRect(cell(date));
            final marks = [
              for (final finder in [
                find.byKey(ValueKey('extras-mark-${date.toIso()}')),
                find.byKey(ValueKey('holiday-dot-${date.toIso()}')),
                find.descendant(
                  of: cell(date),
                  matching: find.byIcon(AppIcons.note),
                ),
              ])
                for (final element in finder.evaluate())
                  tester.getRect(find.byWidget(element.widget)),
            ];
            expect(marks.length, greaterThanOrEqualTo(2), reason: '$date');
            for (final mark in marks) {
              expect(mark.left, greaterThanOrEqualTo(box.left - 0.5));
              expect(mark.right, lessThanOrEqualTo(box.right + 0.5));
              expect(mark.top, greaterThanOrEqualTo(box.top - 0.5));
              expect(mark.bottom, lessThanOrEqualTo(box.bottom + 0.5));
              // Never over a text of the cell: the day number, the code, the
              // time. With large text only: at the usual sizes the row of
              // marks shrinks beside the number, as it always has.
              if (scale < 1.6) continue;
              for (final text
                  in find
                      .descendant(of: cell(date), matching: find.byType(Text))
                      .evaluate()) {
                final rect = tester.getRect(find.byWidget(text.widget));
                expect(
                  rect.overlaps(mark.deflate(0.5)),
                  isFalse,
                  reason: '$date: the mark $mark covers $rect',
                );
              }
            }
          }
          expect(tester.takeException(), isNull, reason: 'no overflow');
        },
      );
    }
  }
}
