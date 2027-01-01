import 'package:cuadrante/features/calendar_export/data/calendar_exporter.dart';
import 'package:cuadrante/features/calendar_export/data/export_origin.dart';
import 'package:cuadrante/features/calendar_export/data/reset_calendar_events.dart';
import 'package:cuadrante/features/calendar_export/domain/export_events.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_device_calendar.dart';
import '../import/import_support.dart';

const _day = CivilDate(2026, 10, 19);

Schedule _scheduleWith(String typeId) => Schedule(
  shiftTypes: baseTypes,
  entries: {
    _day: DayEntry(date: _day, shiftTypeIds: [typeId]),
  },
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('two installations sharing a phone calendar keep both shifts', () async {
    final phone = FakeDeviceCalendar();
    final id = phone.addCalendar('Familia');
    Future<void> export(String typeId) => CalendarExporter(phone).export(
      // Each installation created its calendar at its own moment.
      origin: exportOrigin('main', typeId == 'morning' ? 1000 : 2000),
      schedule: _scheduleWith(typeId),
      appCalendarId: 'main',
      target: ExistingCalendar(id),
      from: _day,
      to: _day,
      includeRest: false,
    );
    for (var pass = 0; pass < 2; pass++) {
      // Repeated exports neither delete the other's nor duplicate their own.
      await export('morning');
      await export('night');
    }
    expect(phone.eventsOf(id).map((e) => e.title).toSet(), {
      'Mañana · M',
      'Noche · N',
    });
    expect(phone.eventsOf(id), hasLength(2));
  });

  test('events of older versions are still replaced, not doubled', () async {
    final phone = FakeDeviceCalendar();
    final id = phone.addCalendar('Turnly');
    Future<void> export(String typeId, {String? origin}) =>
        CalendarExporter(phone).export(
          schedule: _scheduleWith(typeId),
          appCalendarId: 'main',
          target: ExistingCalendar(id),
          from: _day,
          to: _day,
          includeRest: false,
          origin: origin,
        );
    await export('morning');
    await export('night', origin: 'mine');
    expect(phone.eventsOf(id).single.title, 'Noche · N');
    expect(ExportTag.parse(phone.eventsOf(id).single.description)?.origin, 'mine');
  });

  test('an unsigned copy of our own is signed once', () async {
    final phone = FakeDeviceCalendar();
    final id = phone.addCalendar('Turnly');
    Future<ExportResult> export({String? origin}) =>
        CalendarExporter(phone).export(
          schedule: _scheduleWith('morning'),
          appCalendarId: 'main',
          target: ExistingCalendar(id),
          from: _day,
          to: _day,
          includeRest: false,
          origin: origin,
        );
    await export();
    final signed = await export(origin: 'mine');
    expect((signed.created, signed.removed), (1, 1));
    expect(
      ExportTag.parse(phone.eventsOf(id).single.description)?.origin,
      'mine',
    );
    final again = await export(origin: 'mine');
    expect((again.created, again.removed, again.unchanged), (0, 0, 1));
  });

  test('«Borrar todo» keeps the events of another installation', () async {
    const channel = MethodChannel('app.cuadrante/reset_calendar');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final theirs =
        '$exportMarkerLine\n'
        '${exportTag('main', _day, 'morning', 0)}\n'
        'turnly-origin:0123456789abcdef';
    final mine =
        '$exportMarkerLine\n'
        '${exportTag('main', _day, 'night', 0)}\n'
        '${exportOriginPrefix}mine';
    final deleted = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'list') {
        return [
          {'id': '1', 'description': theirs},
          {'id': '2', 'description': mine},
        ];
      }
      deleted.add(call.arguments);
      return null;
    });
    await const ResetCalendarEvents(ownOrigins: {'mine'}).deleteAppEvents();
    expect(deleted, [
      {'id': '2', 'description': mine},
    ]);
  });
}
