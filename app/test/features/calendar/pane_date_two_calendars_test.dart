import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendars/data/calendars_repository.dart';
import 'package:cuadrante/features/calendars/domain/calendar.dart';
import 'package:cuadrante/features/calendar/application/open_day.dart';
import 'package:cuadrante/features/calendar/presentation/calendar_switcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/real_font.dart';
import '../../support/text_lines.dart';

/// F2 of the iOS 1.3.0 QA: in the side pane of a landscape phone, with two
/// calendars and normal text, the date wrapped («Jue 26 / nov») and the
/// calendar selector was cut to «Mi …». The date keeps one line and the
/// selector shows its whole name, below the date when both do not fit in one
/// row; AX3 keeps its two clean rows.
void main() {
  setUpAll(initializeLocale);

  Finder key(String k) => find.byKey(ValueKey(k));

  for (final size in const [Size(667, 375), Size(844, 390), Size(956, 440)]) {
    for (final scale in const [1.0, 1.3, 3.1]) {
      testWidgets(
        'the date and the name of the calendar are whole in a '
        '${size.width.round()}x${size.height.round()} landscape, text x$scale',
        (tester) async {
          expect(await tester.runAsync(loadRoboto), isTrue);
          addTearDown(() => AppTypography.debugFamily = null);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await AppUnderTest.pump(
            tester,
            size: size,
            prepare: (db) async => addSecondCalendar(db, name: 'Mi pareja'),
          );
          expect(tester.takeException(), isNull);

          final date = key('month-date');
          final pill = key('calendar-switcher');
          expect(pill, findsOneWidget);

          // The selector shows its name whole, not cut with an ellipsis.
          final name = tester.renderObject<RenderParagraph>(
            find
                .descendant(of: pill, matching: find.byType(RichText))
                .evaluate()
                .map((e) => find.byWidget(e.widget))
                .firstWhere(
                  (f) => tester
                      .renderObject<RenderParagraph>(f)
                      .text
                      .toPlainText()
                      .isNotEmpty,
                ),
          );
          expect(name.didExceedMaxLines, isFalse, reason: 'name cut');
          final label = name.text.toPlainText();
          expect(label, isNot(contains('…')));

          final dateBox = tester.getRect(date);
          final pillBox = tester.getRect(pill);
          final buttons = tester.getRect(find.byTooltip('Abrir ajustes'));
          if (scale <= 1.3) {
            // The date on one line.
            final lines = paragraphLines(tester.renderObject(date));
            expect(lines, hasLength(1), reason: lines.join(' | '));
          }
          // Beside the date, or on a row under it, inside the pane.
          if (pillBox.top >= dateBox.bottom - 0.5) {
            expect(pillBox.left, greaterThanOrEqualTo(dateBox.left - 0.5));
          } else {
            expect(pillBox.left, greaterThanOrEqualTo(dateBox.right - 0.5));
            expect(pillBox.right, lessThanOrEqualTo(buttons.left + 0.5));
          }
          expect(pillBox.right, lessThanOrEqualTo(size.width + 0.5));
        },
      );
    }
  }

  // The calendar on screen has a name wider than the 160 dp the selector
  // usually gets: it is whole where the pane has room, and the selector goes
  // under the date (up to the width of the pane) where it has not.
  for (final size in const [
    Size(667, 375),
    Size(844, 390),
    Size(956, 440),
    Size(1024, 700),
    Size(1180, 760),
    Size(1280, 800),
  ]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets(
        'a long name of the active calendar is whole in a '
        '${size.width.round()}x${size.height.round()} landscape, text x$scale',
        (tester) async {
          expect(await tester.runAsync(loadRoboto), isTrue);
          addTearDown(() => AppTypography.debugFamily = null);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          const name = 'Turnos de la familia Mont';
          await AppUnderTest.pump(
            tester,
            size: size,
            prepare: (db) async {
              await addSecondCalendar(db);
              await CalendarsRepository(db).rename(mainCalendarId, name);
            },
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final pill = key('calendar-switcher');
          final text = tester.renderObject<RenderParagraph>(
            find.descendant(of: pill, matching: find.text(name)),
          );
          expect(text.didExceedMaxLines, isFalse, reason: 'name cut');
          final pillBox = tester.getRect(pill);
          expect(
            pillBox.width,
            greaterThan(CalendarSwitcher.maxWidth),
            reason: 'wider than the usual cap',
          );
          expect(pillBox.right, lessThanOrEqualTo(size.width + 0.5));
          final buttons = tester.getRect(find.byTooltip('Abrir ajustes'));
          final dateBox = tester.getRect(key('month-date'));
          if (pillBox.top < dateBox.bottom - 0.5) {
            expect(pillBox.right, lessThanOrEqualTo(buttons.left + 0.5));
          }
        },
      );
    }
  }

  // The same with another day (not today) open in the pane: the row holds
  // «Hoy», the selector and the buttons, and the selector decides on the
  // whole width of its name there too.
  for (final size in const [
    Size(667, 375),
    Size(844, 390),
    Size(956, 440),
    Size(1024, 700),
    Size(1180, 760),
    Size(1280, 800),
  ]) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets(
        'a long name of the active calendar is whole with a day open in a '
        '${size.width.round()}x${size.height.round()} landscape, text '
        'x$scale',
        (tester) async {
          expect(await tester.runAsync(loadRoboto), isTrue);
          addTearDown(() => AppTypography.debugFamily = null);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          const name = 'Turnos de la familia Mont';
          final app = await AppUnderTest.pump(
            tester,
            size: size,
            prepare: (db) async {
              await addSecondCalendar(db);
              await CalendarsRepository(db).rename(mainCalendarId, name);
            },
          );
          final day = harnessToday.addDays(2);
          await tester.ensureVisible(dayCell(day));
          await tester.pumpAndSettle();
          await tester.tap(dayCell(day));
          await tester.pumpAndSettle();
          expect(app.container.read(openDayProvider), day);
          expect(tester.takeException(), isNull);

          final pill = key('calendar-switcher');
          final text = tester.renderObject<RenderParagraph>(
            find.descendant(of: pill, matching: find.text(name)),
          );
          expect(text.didExceedMaxLines, isFalse, reason: 'name cut');
          final pillBox = tester.getRect(pill);
          expect(
            pillBox.width,
            greaterThan(CalendarSwitcher.maxWidth),
            reason: 'wider than the usual cap',
          );
          final today = tester.getRect(key('pane-today-button'));
          final buttons = tester.getRect(find.byTooltip('Abrir ajustes'));
          expect(pillBox.right, lessThanOrEqualTo(size.width + 0.5));
          if (pillBox.top < today.bottom - 0.5) {
            // In the row of «Hoy»: between it and the buttons.
            expect(pillBox.left, greaterThanOrEqualTo(today.right - 0.5));
            expect(pillBox.right, lessThanOrEqualTo(buttons.left + 0.5));
          }
        },
      );
    }
  }
}
