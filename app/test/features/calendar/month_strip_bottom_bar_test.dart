import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/month_strip.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

// QA iOS 1.3.0, F8: in Catalan and Basque the strip under the month took two
// lines and, at rest, the edge of the month (with the fixed row and the bar
// of destinations under it) cut the second one: the layout reserved the strip
// right but chose its tallest form where only part of it was in view. When
// the month has to scroll to reach the strip, the strip now takes the tallest
// form whose lines are not cut by that edge; scrolling always brings the whole
// of it above the bar.

Finder _strip() => find.byKey(const ValueKey('month-strip'));

Finder _line(int index) => find.byKey(ValueKey('month-strip-line-$index'));

/// A month with the three facts: shifts, hours and a next day off that, in
/// Catalan and Basque, does not share a line with the other two on a phone.
final _data = monthStripProvider(const CivilDate(2026, 10, 1))
    .overrideWithValue(
      const MonthStripData(
        shifts: 20,
        workedMinutes: 9600,
        off: MonthStripOff(date: CivilDate(2026, 10, 24), daysAway: 2),
      ),
    );

void main() {
  setUpAll(initializeLocale);

  // A 360 and a 390 dp phone with no insets, and two iPhones with the
  // status bar and the home indicator taking theirs.
  const phones = <(String, Size, EdgeInsets)>[
    ('390x844', Size(390, 844), EdgeInsets.zero),
    ('360x800', Size(360, 800), EdgeInsets.zero),
    ('440x956 insets', Size(440, 956), EdgeInsets.only(top: 59, bottom: 34)),
    ('402x874 insets', Size(402, 874), EdgeInsets.only(top: 59, bottom: 34)),
  ];

  for (final code in ['es', 'ca', 'eu']) {
    for (final (name, size, insets) in phones) {
      for (final scale in [1.0, 1.5]) {
        testWidgets(
          '$code $name text x$scale: no line of the strip is cut by the edge '
          'of the month, and it is whole above the bar when scrolled to',
          (tester) async {
            expect(await tester.runAsync(loadRoboto), isTrue);
            addTearDown(() => AppTypography.debugFamily = null);
            await pumpCalendar(
              tester,
              size: size,
              insets: insets,
              textScale: scale,
              locale: Locale(code),
              openCard: false,
              overrides: [_data],
            );
            expect(tester.takeException(), isNull);

            final viewport = tester.getRect(
              find.byKey(const ValueKey('month-scroll')),
            );
            final bar = tester.getRect(
              find.byKey(const ValueKey('month-nav-bar')),
            );
            expect(_strip(), findsOneWidget);
            expect(_line(0), findsOneWidget);

            // At rest: the edge of the month does not fall inside a line.
            for (var i = 0; _line(i).evaluate().isNotEmpty; i++) {
              final rect = tester.getRect(_line(i));
              final cut =
                  rect.top < viewport.bottom - 0.5 &&
                  rect.bottom > viewport.bottom + 0.5;
              expect(
                cut,
                isFalse,
                reason:
                    'line $i of the strip ($rect) is cut by the edge of the '
                    'month (${viewport.bottom}) at rest',
              );
            }

            // Scrolled to the end: the strip and every line are whole, in
            // the viewport and above the bar.
            final scrollable = tester.state<ScrollableState>(
              find
                  .descendant(
                    of: find.byKey(const ValueKey('month-scroll')),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            );
            scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
            await tester.pumpAndSettle();
            final rects = <Rect>[
              tester.getRect(_strip()),
              for (var i = 0; _line(i).evaluate().isNotEmpty; i++)
                tester.getRect(_line(i)),
            ];
            for (final rect in rects) {
              expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + 0.01));
              expect(rect.bottom, lessThanOrEqualTo(bar.top + 0.01));
              expect(rect.top, greaterThanOrEqualTo(viewport.top - 0.01));
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
