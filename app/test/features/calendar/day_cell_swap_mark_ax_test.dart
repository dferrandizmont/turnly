import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/swap_marks.dart';
import 'package:cuadrante/features/calendars/domain/calendar.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

/// F1 of the 1.3.0 QA: on an iPhone at the largest accessibility text size
/// (AX3, about x3.1) the day number takes the whole width of its cell and the
/// swap glyph was left out, so a day a swap left empty looked like a day with
/// no data. The glyph now always stays: beside the number where it fits and,
/// where it does not, on a row of its own under the number.
///
/// The demo data around 19-Oct-2026 has Mañana on the 26th and a day left
/// empty on the 22nd.
void main() {
  setUpAll(initializeLocale);

  const withShift = CivilDate(2026, 10, 26);
  const emptyDay = CivilDate(2026, 10, 22);

  for (final size in const [Size(393, 852), Size(430, 932), Size(320, 640)]) {
    for (final scale in const [1.0, 1.3, 2.0, 3.1]) {
      testWidgets(
        'the swap glyph stays in the cell, clear of the number and the code: '
        '${size.width.round()}x${size.height.round()}, x$scale',
        (tester) async {
          expect(await tester.runAsync(loadRoboto), isTrue);
          addTearDown(() => AppTypography.debugFamily = null);
          await pumpCalendar(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              swapMarksProvider(mainCalendarId).overrideWith(
                (ref) async => {withShift: 'Marta', emptyDay: 'Luis'},
              ),
            ],
          );
          for (final date in [withShift, emptyDay]) {
            await revealCell(tester, date);
            final mark = find.byKey(ValueKey('swap-mark-${date.toIso()}'));
            expect(
              mark,
              findsOneWidget,
              reason: '${date.toIso()}: the glyph is in the cell',
            );
            final glyph = tester.getRect(mark);
            final box = tester.getRect(cell(date));
            expect(glyph.width, greaterThan(5), reason: 'readable');
            expect(glyph.left, greaterThanOrEqualTo(box.left - 0.5));
            expect(glyph.right, lessThanOrEqualTo(box.right + 0.5));
            expect(glyph.top, greaterThanOrEqualTo(box.top - 0.5));
            expect(glyph.bottom, lessThanOrEqualTo(box.bottom + 0.5));
            // Never over a text of the cell: the day number, the code, the
            // time.
            for (final text
                in find
                    .descendant(of: cell(date), matching: find.byType(Text))
                    .evaluate()) {
              final rect = tester.getRect(find.byWidget(text.widget));
              expect(
                rect.overlaps(glyph.deflate(0.5)),
                isFalse,
                reason: '${date.toIso()}: the glyph $glyph covers $rect',
              );
            }
            // The code and the number are still there, whole.
            final number = find.descendant(
              of: cell(date),
              matching: find.text('${date.day}'),
            );
            expect(number, findsOneWidget);
            expect(
              tester.getRect(number).right,
              lessThanOrEqualTo(box.right + 0.5),
            );
            if (date == withShift) {
              final code = find.descendant(
                of: cell(date),
                matching: find.text('M'),
              );
              expect(code, findsOneWidget);
              final rect = tester.getRect(code);
              expect(rect.left, greaterThanOrEqualTo(box.left - 0.5));
              expect(rect.right, lessThanOrEqualTo(box.right + 0.5));
              expect(rect.bottom, lessThanOrEqualTo(box.bottom + 0.5));
            }
          }
          expect(tester.takeException(), isNull, reason: 'no overflow');
        },
      );
    }
  }

  testWidgets('at AX3 the code of a day with a swap is as big as the others', (
    tester,
  ) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    await pumpCalendar(
      tester,
      textScale: 3.1,
      overrides: [
        swapMarksProvider(mainCalendarId)
            .overrideWith((ref) async => {withShift: 'Marta'}),
      ],
    );
    await revealCell(tester, withShift);
    final code = find.descendant(of: cell(withShift), matching: find.text('M'));
    final swapped = tester.widget<Text>(code).style!.fontSize!;
    // The same shift on the days around it, with no swap.
    final sizes = [
      for (final element in find.text('M').evaluate())
        if (find
            .descendant(
              of: cell(withShift),
              matching: find.byWidget(element.widget),
            )
            .evaluate()
            .isEmpty)
          (element.widget as Text).style!.fontSize!,
    ];
    expect(sizes, isNotEmpty, reason: 'other days with the same shift');
    // The row of the glyph does not shrink the code of the day.
    expect(swapped, greaterThanOrEqualTo(sizes.first * 0.95));
  });
}
