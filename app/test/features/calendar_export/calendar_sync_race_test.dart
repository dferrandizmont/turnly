import 'dart:async';

import 'package:cuadrante/core/bootstrap/bootstrap.dart' show initializeLocale;
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/calendar_export/domain/device_calendar_api.dart';
import 'package:cuadrante/features/calendar_export/domain/export_events.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_device_calendar.dart';
import '../import/import_ui_support.dart';
import 'calendar_sync_screen_test.dart' show openExport, storedSync;

/// A phone calendar that takes as long as the test wants to list its events,
/// so a pass of «Mantener al día» is caught half way.
class SlowDeviceCalendar extends FakeDeviceCalendar {
  Completer<void>? hold;

  @override
  Future<List<DeviceEvent>> events(
    DateTime start,
    DateTime end, {
    List<String>? calendarIds,
  }) async {
    await hold?.future;
    return super.events(start, end, calendarIds: calendarIds);
  }
}

const _day = CivilDate(2026, 10, 21);

void main() {
  setUpAll(initializeLocale);

  for (final option in const ['absences', 'switch']) {
    testWidgets('a pass in flight does not undo the choice: $option off', (
      tester,
    ) async {
      final phone = SlowDeviceCalendar();
      final app = await openExport(tester, phone);
      await tapKey(tester, 'export-include-absences-switch');
      await tapKey(tester, 'export-keep-updated-switch');
      final id = phone.allCalendars.single.id;
      final notifier = app.container.read(scheduleControllerProvider.notifier);
      bool vacationOn(CivilDate day) => phone
          .eventsOf(id)
          .any(
            (e) =>
                e.title.startsWith('Vacaciones') &&
                ExportTag.parse(e.description)?.date == day,
          );
      expect(vacationOn(_day), isFalse);

      // A change starts a pass, which waits for the phone calendar.
      phone.hold = Completer<void>();
      notifier.setDayShifts(_day, const ['vacation']);
      await tester.pump(const Duration(seconds: 4));

      await tapKey(
        tester,
        option == 'absences'
            ? 'export-include-absences-switch'
            : 'export-keep-updated-switch',
      );
      final chosen = await storedSync(app);
      expect(
        option == 'absences' ? chosen.includeAbsences : chosen.enabled,
        isFalse,
      );

      phone.hold!.complete();
      phone.hold = null;
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      final stored = await storedSync(app);
      expect(stored.includeAbsences, option == 'switch');
      expect(stored.enabled, option == 'absences');
      expect(vacationOn(_day), isFalse, reason: 'the absence stayed home');

      // Nor does a later change bring it back.
      notifier.setDayShifts(_day.addDays(1), const ['vacation']);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(vacationOn(_day.addDays(1)), isFalse);
    });
  }
}
