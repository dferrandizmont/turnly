import 'package:cuadrante/core/bootstrap/bootstrap.dart' show initializeLocale;
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/calendar_export/application/export_controller.dart';
import 'package:cuadrante/features/calendar_export/data/calendar_sync_repository.dart';
import 'package:cuadrante/features/calendar_export/domain/calendar_sync_settings.dart';
import 'package:cuadrante/features/calendar_export/domain/export_events.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_device_calendar.dart';
import '../import/import_ui_support.dart';
import 'calendar_sync_screen_test.dart' show stateOf, storedSync;

// Astra audit of 30-dec-2026, «Compartir G2»: the options of the export
// screen of one calendar changed (or took) those of «Mantener al día» of
// another one, and its sick leaves could leave the phone.

/// Puts the calendar [id] on screen (not under `runAsync`: it waits for the
/// writes queued in the test's own zone).
Future<void> _switchTo(
  WidgetTester tester,
  AppUnderTest app,
  String id,
) async {
  final done = app.container
      .read(scheduleControllerProvider.notifier)
      .switchCalendar(id);
  await tester.pumpAndSettle();
  await done;
}

/// «Mantener al día» is on for `main` and the calendar on screen is another.
Future<(AppUnderTest, FakeDeviceCalendar, String)> _openOnSecond(
  WidgetTester tester, {
  required bool syncIncludesAbsences,
}) async {
  final phone = FakeDeviceCalendar();
  final target = phone.addCalendar('Turnly');
  late String second;
  final app = await AppUnderTest.pump(
    tester,
    size: importTestSize,
    overrides: importOverrides(phone: phone, picker: FakePicker()),
    prepare: (database) async {
      second = await addSecondCalendar(database);
      await CalendarSyncRepository(database).save(
        CalendarSyncSettings(
          enabled: true,
          deviceCalendarId: target,
          deviceCalendarName: 'Turnly',
          appCalendarId: 'main',
          includeAbsences: syncIncludesAbsences,
        ),
      );
    },
  );
  await tester.pumpAndSettle();
  await _switchTo(tester, app, second);
  await app.openSettings();
  await tester.ensureVisible(byKey('settings-export-calendar'));
  await tester.pumpAndSettle();
  await tester.tap(byKey('settings-export-calendar'));
  await tester.pumpAndSettle();
  return (app, phone, target);
}

bool _hasVacation(FakeDeviceCalendar phone, String calendar) =>
    phone.eventsOf(calendar).any((e) => e.title.startsWith('Vacaciones'));

void main() {
  setUpAll(initializeLocale);

  testWidgets('the switches of another calendar do not touch the one kept up '
      'to date', (tester) async {
    final (app, phone, target) = await _openOnSecond(
      tester,
      syncIncludesAbsences: false,
    );
    expect(phone.eventsOf(target), isNotEmpty);
    expect(_hasVacation(phone, target), isFalse);

    await tapKey(tester, 'export-include-absences-switch');
    await tapKey(tester, 'export-include-rest-switch');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final stored = await storedSync(app);
    expect(stored.includeAbsences, isFalse);
    expect(stored.includeRest, isFalse);
    expect(stored.appCalendarId, 'main');
    expect(_hasVacation(phone, target), isFalse);
    // What the person chose stays on screen, for this calendar.
    expect(stateOf(app).includeAbsences, isTrue);
  });

  testWidgets('the consent given for one calendar does not carry to another', (
    tester,
  ) async {
    final (app, _, _) = await _openOnSecond(
      tester,
      syncIncludesAbsences: true,
    );
    expect(stateOf(app).includeAbsences, isFalse);
    expect(
      tester.widget<Switch>(byKey('export-include-absences-switch')).value,
      isFalse,
    );
    expect((await storedSync(app)).includeAbsences, isTrue);
  });

  testWidgets('the screen names the calendar that is really kept up to date', (
    tester,
  ) async {
    await _openOnSecond(tester, syncIncludesAbsences: false);
    expect(
      tester.widget<Text>(byKey('export-sync-source')).data,
      contains('«Mi cuadrante»'),
    );
  });

  testWidgets('«Exportar» does not write into the calendar kept up to date by '
      'another one unless it is chosen', (tester) async {
    final (app, phone, target) = await _openOnSecond(
      tester,
      syncIncludesAbsences: false,
    );
    // Its lock is not for this calendar, and its target is not preselected.
    expect(byKey('export-sync-locked'), findsNothing);
    expect(stateOf(app).targetId, isNot(target));

    // Something to export (the second calendar only has a vacation day).
    app.container.read(scheduleControllerProvider.notifier).setDayShifts(
      harnessToday.addDays(1),
      const ['morning'],
    );
    await app.container.read(exportControllerProvider.notifier).refresh();
    await tester.pumpAndSettle();
    await tapKey(tester, 'export-start');
    final second = app.schedule.calendarId;
    Set<String?> owners(String id) => {
      for (final e in phone.eventsOf(id))
        ExportTag.parse(e.description)?.calendarId,
    };
    expect(owners(target), {'main'});
    final written = stateOf(app).targetId!;
    expect(written, isNot(target));
    expect(owners(written), {second});

    // It is still a destination the person may pick.
    await tapKey(tester, 'export-calendar-$target');
    expect(stateOf(app).targetId, target);
    expect((await storedSync(app)).deviceCalendarId, target);
  });

  testWidgets('a change of calendar with the screen open resets the switches', (
    tester,
  ) async {
    final phone = FakeDeviceCalendar();
    late String second;
    final app = await AppUnderTest.pump(
      tester,
      size: importTestSize,
      overrides: importOverrides(phone: phone, picker: FakePicker()),
      prepare: (database) async => second = await addSecondCalendar(database),
    );
    await app.openSettings();
    await tester.ensureVisible(byKey('settings-export-calendar'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('settings-export-calendar'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'export-include-absences-switch');
    expect(stateOf(app).includeAbsences, isTrue);

    await _switchTo(tester, app, second);
    expect(stateOf(app).includeAbsences, isFalse);
  });
}
