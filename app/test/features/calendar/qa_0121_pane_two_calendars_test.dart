import 'dart:ui' show SemanticsAction;

import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/open_day.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/real_font.dart';

/// QA 0.12.1, C1b (Astra, round 2): the side pane of a 667 dp landscape phone
/// is 300 dp wide. With two calendars the row of «Hoy», the calendar selector
/// and the three buttons must still fit (the selector gets what «Hoy» and the
/// buttons leave), and «Deshacer» and the close button must be usable with a
/// screen reader and the keyboard.
void main() {
  setUpAll(initializeLocale);

  Finder key(String k) => find.byKey(ValueKey(k));

  // The 21st: Mañana + Tarde, a day whose edit is a step of its own.
  final day = harnessToday.addDays(2);

  Future<AppUnderTest> open(
    WidgetTester tester, {
    double scale = 1.0,
    String name = 'Los turnos de toda la familia',
  }) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    final app = await AppUnderTest.pump(
      tester,
      size: const Size(667, 375),
      prepare: (db) async => addSecondCalendar(db, name: name),
    );
    await tester.ensureVisible(dayCell(day));
    await tester.pumpAndSettle();
    await tester.tap(dayCell(day));
    await tester.pumpAndSettle();
    expect(app.container.read(openDayProvider), day);
    return app;
  }

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('the row of Hoy fits with two calendars at x$scale', (
      tester,
    ) async {
      await open(tester, scale: scale);
      expect(tester.takeException(), isNull);
      final pill = key('calendar-switcher');
      final today = tester.getRect(key('pane-today-button'));
      final divider = tester.getRect(key('pane-divider'));
      final buttons = [
        tester.getRect(find.byTooltip('Abrir ajustes')),
        tester.getRect(find.byKey(const ValueKey('share-month'))),
      ];
      expect(today.left, greaterThanOrEqualTo(divider.right));
      expect(today.width, greaterThanOrEqualTo(63.5));
      if (pill.evaluate().isNotEmpty) {
        final selector = tester.getRect(pill);
        if (selector.top >= today.bottom - 0.5) {
          // On a line of its own, inside the pane.
          expect(selector.left, greaterThanOrEqualTo(divider.right));
          expect(selector.right, lessThanOrEqualTo(667.5));
        } else {
          expect(selector.left, greaterThanOrEqualTo(today.right - 0.5));
          for (final button in buttons) {
            expect(selector.right, lessThanOrEqualTo(button.left + 0.5));
          }
        }
      }
      for (final button in buttons) {
        expect(button.left, greaterThanOrEqualTo(today.right - 0.5));
        expect(button.right, lessThanOrEqualTo(667.5));
      }
    });
  }

  testWidgets('undo and close have a name and a tap action', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await open(tester);
    final l10n = lookupAppLocalizations(const Locale('es'));
    // Something to undo, so «Deshacer» is enabled.
    app.container.read(scheduleControllerProvider.notifier).clearDay(day);
    await tester.pumpAndSettle();
    for (final (id, label) in [
      ('day-undo', l10n.dayDetailUndo),
      ('day-pane-close', l10n.dayPaneClose),
    ]) {
      final data = tester.getSemantics(key(id)).getSemanticsData();
      // The name is the label or the tooltip of the button, and it can be
      // tapped.
      expect('${data.label} ${data.tooltip}', contains(label), reason: id);
      expect(data.hasAction(SemanticsAction.tap), isTrue, reason: id);
    }
    handle.dispose();
  });

  testWidgets('undo and close work from the keyboard', (tester) async {
    final app = await open(tester);
    List<String> ids() => app.schedule.schedule.resolve(day).shiftIds;
    final before = ids();
    app.container.read(scheduleControllerProvider.notifier).clearDay(day);
    await tester.pumpAndSettle();
    expect(ids(), isNot(before));
    Future<void> activate(String id) async {
      // The focus node of the button is the one around its glyph.
      final element = tester.element(
        find.descendant(of: key(id), matching: find.byType(Icon)).first,
      );
      Focus.of(element).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    await activate('day-undo');
    expect(ids(), before, reason: 'undone from the keyboard');
    await activate('day-pane-close');
    expect(app.container.read(openDayProvider), isNull);
    expect(tester.takeException(), isNull);
  });
}
