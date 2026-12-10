import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/format/app_date_format.dart';
import 'package:cuadrante/core/l10n/l10n.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/month_presentation.dart';
import 'package:cuadrante/features/calendar/application/off_outlook.dart';
import 'package:cuadrante/features/calendar/presentation/month_screen.dart';
import 'package:cuadrante/features/calendar/presentation/off_outlook_text.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import '../../support/text_lines.dart';
import 'harness.dart';

/// Minor visual findings of the 0.12.1 QA (`qa/0.12.1/report-run2.md`,
/// `report.md`): N18 («Seleccionar días» as a bare icon at large text), N21
/// (a slow swipe on the grid did not change month) and N35 (the weekend of
/// the «Hoy» card wrapped with «29» alone on a line).
void main() {
  setUpAll(initializeLocale);

  Finder key(String value) => find.byKey(ValueKey(value));

  const oct12 = CivilDate(2026, 10, 12);

  group('N18: «Seleccionar días» keeps its name at large text', () {
    for (final scale in [1.0, 1.3, 1.5, 2.0]) {
      testWidgets('390 x 844, text x$scale', (tester) async {
        expect(await tester.runAsync(loadRoboto), isTrue);
        addTearDown(() => AppTypography.debugFamily = null);
        await pumpCalendar(tester, textScale: scale, openCard: false);
        expect(tester.takeException(), isNull);

        final select = key('month-select-days');
        expect(select, findsOneWidget);
        expect(
          find.descendant(of: select, matching: find.text('Seleccionar días')),
          findsOneWidget,
          reason: 'the label is not replaced by the icon alone',
        );
        // Still apart from the floating button.
        expect(
          tester.getRect(select).right,
          lessThanOrEqualTo(
            tester.getRect(find.byType(FloatingActionButton)).left,
          ),
        );
      });
    }
  });

  group('N21: swiping the grid changes month', () {
    testWidgets('a slow drag that goes far enough changes month', (
      tester,
    ) async {
      await pumpCalendar(tester);
      expect(find.text('Octubre'), findsOneWidget);
      // Two seconds for 150 dp: no fling speed at the end.
      await tester.timedDrag(
        cell(oct12),
        const Offset(-150, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Noviembre'), findsOneWidget);

      await tester.timedDrag(
        cell(const CivilDate(2026, 11, 12)),
        const Offset(150, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Octubre'), findsOneWidget);
    });

    testWidgets('a mostly vertical slow drag does not, whichever way it '
        'goes', (tester) async {
      await pumpCalendar(tester);
      for (final offset in const [
        Offset(-80, 200),
        Offset(-80, -200),
        Offset(80, 200),
        Offset(-100, 70),
      ]) {
        await tester.timedDrag(cell(oct12), offset, const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(
          find.text('Octubre'),
          findsOneWidget,
          reason: 'a drag of $offset is a scroll, not a month change',
        );
      }
      // The same distance sideways, nearly flat, does change it.
      await tester.timedDrag(
        cell(oct12),
        const Offset(-100, 40),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Noviembre'), findsOneWidget);
    });

    testWidgets('a short slow drag does not', (tester) async {
      await pumpCalendar(tester);
      await tester.timedDrag(
        cell(oct12),
        const Offset(-30, 0),
        const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.text('Octubre'), findsOneWidget);
    });
  });

  group('N35: the free weekend stays on one line', () {
    const weekend = FreeWeekend(
      saturday: CivilDate(2026, 11, 28),
      sunday: CivilDate(2026, 11, 29),
    );
    const acrossMonths = FreeWeekend(
      saturday: CivilDate(2026, 10, 31),
      sunday: CivilDate(2026, 11, 1),
    );

    OffOutlook outlookOf(FreeWeekend free) => OffOutlook(
      today: const CivilDate(2026, 11, 23),
      todayKind: DayKind.work,
      nextOff: NextOff(
        date: free.saturday,
        kind: DayKind.rest,
        daysAway: 5,
        inferred: false,
      ),
      freeWeekend: free,
      workedStreak: 0,
    );

    /// The lines of [text] drawn at [width] with [style].
    Future<List<String>> linesAt(
      WidgetTester tester,
      String text,
      double width,
      TextStyle style,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: Text(text, style: style),
            ),
          ),
        ),
      );
      return paragraphLines(
        tester.renderObject<RenderParagraph>(find.byType(RichText).first),
      );
    }

    testWidgets('the plain text breaks after the dash, the joined one does '
        'not (the original finding)', (tester) async {
      expect(await tester.runAsync(loadRoboto), isTrue);
      addTearDown(() => AppTypography.debugFamily = null);
      await pumpCalendar(tester, textScale: 1.0);
      final context = tester.element(find.byType(MonthScreen));
      final l10n = context.l10n;
      final format = AppDateFormat.of(context);
      final plain = freeWeekendText(l10n, format, outlookOf(weekend))!;
      final joined = freeWeekendText(
        l10n,
        format,
        outlookOf(weekend),
        joined: true,
      )!;
      expect(plain, 'Fin de semana libre: 28–29 nov');
      // A width where «Fin de semana libre: 28–» fits and «…28–29» does not:
      // the break of the QA (N35).
      final style = context.type.meta;
      double measure(String text) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        final width = painter.width;
        painter.dispose();
        return width;
      }

      final width =
          (measure('Fin de semana libre: 28–') +
              measure('Fin de semana libre: 28–29')) /
          2;
      final broken = await linesAt(tester, plain, width, style);
      expect(
        broken.any((line) => line.startsWith('29')),
        isTrue,
        reason: 'the test reproduces the break: ${broken.join(' | ')}',
      );
      final whole = await linesAt(tester, joined, width, style);
      expect(
        whole.any((line) => line.startsWith('29')),
        isFalse,
        reason: whole.join(' | '),
      );
      // The whole range, 28–29 nov, shares one line.
      final rangeLine = whole.singleWhere((line) => line.contains('28'));
      expect(rangeLine, contains('29'), reason: whole.join(' | '));
      expect(rangeLine, contains('nov'), reason: whole.join(' | '));
    });

    for (final (free, scale) in [
      (weekend, 1.0),
      (acrossMonths, 1.3),
      (acrossMonths, 2.0),
    ]) {
      testWidgets('on the card, ${free.saturday.toIso()}, text x$scale: the '
          'whole range on one line', (tester) async {
        expect(await tester.runAsync(loadRoboto), isTrue);
        addTearDown(() => AppTypography.debugFamily = null);
        await pumpCalendar(
          tester,
          textScale: scale,
          size: const Size(320, 800),
          clock: () => DateTime(2026, 11, 23, 12),
          overrides: [offOutlookProvider.overrideWithValue(outlookOf(free))],
        );
        final extra = find.descendant(
          of: key('today-off-extra'),
          matching: find.byType(RichText),
        );
        expect(extra, findsOneWidget);
        final lines = paragraphLines(
          tester.renderObject<RenderParagraph>(extra),
        );
        final last = free.sunday.day.toString();
        // The whole range on one line, as the card writes it (no-break
        // spaces and the word joiner read as plain here).
        String plain(String line) =>
            line.replaceAll(' ', ' ').replaceAll('⁠', '');
        final range = free == weekend ? '28–29 nov' : '31 oct – 1 nov';
        expect(
          lines.where((line) => plain(line).contains(range)),
          hasLength(1),
          reason: 'the range «$range» on one line: ${lines.join(' | ')}',
        );
        expect(
          lines.any((line) => RegExp('^$last(\\s|\$)').hasMatch(line)),
          isFalse,
          reason: lines.join(' | '),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the spoken label has the plain range, open or folded', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpCalendar(
        tester,
        clock: () => DateTime(2026, 11, 23, 12),
        overrides: [offOutlookProvider.overrideWithValue(outlookOf(weekend))],
      );
      // A label with no-break spaces or a word joiner would not match.
      final plain = find.bySemanticsLabel(
        RegExp('Fin de semana libre: 28–29 nov'),
      );
      expect(plain, findsOneWidget);
      containerOf(tester).read(todayCardCollapsedProvider.notifier).set(true);
      await tester.pumpAndSettle();
      expect(plain, findsOneWidget);
      handle.dispose();
    });
  });
}
