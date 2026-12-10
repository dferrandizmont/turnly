import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/open_day.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

/// QA 0.12.1, C1b: in the side pane of a landscape phone at x2.0 the detail of
/// the day spent a row of its own on «Deshacer» and the close button, so the
/// first shift was cut by the floating «Pintar». They now sit in the date row
/// of the pane.
void main() {
  setUpAll(initializeLocale);

  Finder key(String k) => find.byKey(ValueKey(k));
  const oct21 = CivilDate(2026, 10, 21);

  Future<void> openOct21(WidgetTester tester, double scale) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    await pumpCalendar(tester, size: const Size(844, 390), textScale: scale);
    await revealCell(tester, oct21);
    await tester.tap(cell(oct21));
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(openDayProvider), oct21);
    expect(tester.takeException(), isNull);
  }

  testWidgets('undo and close are in the date row, not in the detail', (
    tester,
  ) async {
    await openOct21(tester, 2.0);
    expect(key('day-undo'), findsOneWidget);
    expect(key('day-pane-close'), findsOneWidget);
    // Neither lives inside the scrolling detail any more.
    final detail = key('day-pane-scroll');
    expect(
      find.descendant(of: detail, matching: key('day-undo')),
      findsNothing,
    );
    expect(
      find.descendant(of: detail, matching: key('day-pane-close')),
      findsNothing,
    );
    // Both in the row of the date, above the row of «Hoy» and the buttons.
    final undo = tester.getRect(key('day-undo'));
    final close = tester.getRect(key('day-pane-close'));
    expect(undo.center.dy, closeTo(close.center.dy, 1));
    expect(close.left, greaterThan(tester.getRect(key('pane-divider')).right));
    expect(
      tester.getRect(key('pane-today-button')).top,
      greaterThanOrEqualTo(undo.bottom - 1),
    );
    // Both are targets of 48 dp at least.
    for (final id in ['day-undo', 'day-pane-close']) {
      final rect = tester.getRect(key(id));
      expect(rect.width, greaterThanOrEqualTo(47.5), reason: id);
      expect(rect.height, greaterThanOrEqualTo(47.5), reason: id);
    }
  });

  testWidgets('both are labelled for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await openOct21(tester, 1.0);
    final l10n = lookupAppLocalizations(const Locale('es'));
    // «Deshacer» speaks once there is something to undo.
    containerOf(tester)
        .read(scheduleControllerProvider.notifier)
        .clearDay(oct21);
    await tester.pumpAndSettle();
    // The tooltip is the spoken label of an icon button.
    expect(find.byTooltip(l10n.dayDetailUndo), findsOneWidget);
    expect(find.byTooltip(l10n.dayPaneClose), findsOneWidget);
    expect(l10n.dayDetailUndo, isNot(l10n.dayPaneClose));
    handle.dispose();
  });

  testWidgets('the first shift is whole above the floating button at x2.0', (
    tester,
  ) async {
    await openOct21(tester, 2.0);
    final shift = tester.getRect(key('day-shift-0'));
    final fab = tester.getRect(find.byType(FloatingActionButton));
    expect(shift.top, greaterThanOrEqualTo(0));
    expect(
      shift.bottom,
      lessThanOrEqualTo(fab.top + 0.5),
      reason: 'the first shift ($shift) is above the button ($fab)',
    );
  });

  testWidgets('undo works from the date row and close goes back to Hoy', (
    tester,
  ) async {
    await openOct21(tester, 1.0);
    IconButton undo() => tester.widget<IconButton>(key('day-undo'));
    expect(undo().onPressed, isNull, reason: 'nothing to undo yet');

    // Change the day: «Deshacer» comes on and takes the change back.
    containerOf(tester)
        .read(scheduleControllerProvider.notifier)
        .clearDay(oct21);
    await tester.pumpAndSettle();
    expect(undo().onPressed, isNotNull);
    await tester.tap(key('day-undo'));
    await tester.pumpAndSettle();
    expect(undo().onPressed, isNull);
    expect(tester.takeException(), isNull);

    await tester.tap(key('day-pane-close'));
    await tester.pumpAndSettle();
    expect(containerOf(tester).read(openDayProvider), isNull);
    expect(key('pane-today'), findsOneWidget);
    expect(key('day-pane-close'), findsNothing);
    expect(key('day-undo'), findsNothing);
  });

  testWidgets('another day hands its own undo over', (tester) async {
    await openOct21(tester, 1.0);
    containerOf(tester)
        .read(scheduleControllerProvider.notifier)
        .clearDay(oct21);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(key('day-undo')).onPressed, isNotNull);
    // Day 22 has no step of its own: the button of 21 does not follow it.
    await tester.tap(cell(const CivilDate(2026, 10, 22)));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(key('day-undo')).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
