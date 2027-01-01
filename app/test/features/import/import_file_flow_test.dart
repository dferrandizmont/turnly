import 'dart:async';
import 'dart:typed_data';

import 'package:cuadrante/core/bootstrap/bootstrap.dart' show initializeLocale;
import 'package:cuadrante/core/format/text_wrap.dart';
import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/calendar_export/domain/ics_events.dart';
import 'package:cuadrante/features/calendar_export/domain/ics_writer.dart';
import 'package:cuadrante/features/import/application/import_wizard.dart';
import 'package:cuadrante/features/import/data/import_file_picker.dart';
import 'package:cuadrante/features/import/domain/import_models.dart';
import 'package:cuadrante/features/import/domain/import_plan.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../support/app_harness.dart';
import '../../support/fake_device_calendar.dart';
import 'import_ui_support.dart';

/// Weekly «Mañana» on Mondays and Tuesdays (six times from 9 Nov), «Libre»
/// all day on 14-16 Nov and one «Noche» at 21:00Z (22:00 in Madrid).
const _ics = '''BEGIN:VCALENDAR\r
VERSION:2.0\r
PRODID:-//prueba//ES\r
BEGIN:VEVENT\r
UID:semanal\r
DTSTART;TZID=Europe/Madrid:20261109T060000\r
DTEND;TZID=Europe/Madrid:20261109T140000\r
RRULE:FREQ=WEEKLY;BYDAY=MO,TU;COUNT=6\r
SUMMARY:Mañana\r
BEGIN:VALARM\r
ACTION:DISPLAY\r
SUMMARY:No soy un turno\r
TRIGGER:-PT1H\r
END:VALARM\r
END:VEVENT\r
BEGIN:VEVENT\r
UID:libre\r
DTSTART;VALUE=DATE:20261114\r
DTEND;VALUE=DATE:20261117\r
SUMMARY:Libre\r
END:VEVENT\r
BEGIN:VEVENT\r
UID:noche\r
DTSTART:20261120T210000Z\r
DTEND:20261121T050000Z\r
SUMMARY:Noche\r
END:VEVENT\r
BEGIN:VTODO\r
UID:tarea\r
DTSTART;VALUE=DATE:20261101\r
SUMMARY:Una tarea\r
END:VTODO\r
END:VCALENDAR\r
''';

/// «Mañana» 07:00-15:00 on Mondays, Wednesdays and Fridays from 4 Jan, with
/// the 13th moved to 09:00-17:00.
const _movedIcs = '''BEGIN:VCALENDAR\r
VERSION:2.0\r
PRODID:-//prueba//ES\r
BEGIN:VEVENT\r
UID:serie\r
DTSTART;TZID=Europe/Madrid:20270104T070000\r
DTEND;TZID=Europe/Madrid:20270104T150000\r
RRULE:FREQ=WEEKLY;BYDAY=MO,WE,FR;COUNT=10\r
SUMMARY:Mañana\r
END:VEVENT\r
BEGIN:VEVENT\r
UID:serie\r
RECURRENCE-ID;TZID=Europe/Madrid:20270113T070000\r
DTSTART;TZID=Europe/Madrid:20270113T090000\r
DTEND;TZID=Europe/Madrid:20270113T170000\r
SUMMARY:Mañana\r
END:VEVENT\r
END:VCALENDAR\r
''';

/// «Turno» 09:00-17:00 on 4 Jan and 06:00-14:00 from the 5th to the 9th.
const _turnoIcs = '''BEGIN:VCALENDAR\r
VERSION:2.0\r
PRODID:-//prueba//ES\r
BEGIN:VEVENT\r
UID:otro\r
DTSTART;TZID=Europe/Madrid:20270104T090000\r
DTEND;TZID=Europe/Madrid:20270104T170000\r
SUMMARY:Turno\r
END:VEVENT\r
BEGIN:VEVENT\r
UID:habitual\r
DTSTART;TZID=Europe/Madrid:20270105T060000\r
DTEND;TZID=Europe/Madrid:20270105T140000\r
RRULE:FREQ=DAILY;COUNT=5\r
SUMMARY:Turno\r
END:VEVENT\r
END:VCALENDAR\r
''';

const _csv = '''Fecha;Turno;Inicio;Fin
09/11/2026;Mañana;06:00;14:00
10/11/2026;Mañana;06:00;14:00
11/11/2026;Tarde;14:00;22:00
mal;Tarde;14:00;22:00
12/11/2026;;;
14/11/2026;Libre;;
''';

const _nov9 = CivilDate(2026, 11, 9);
const _nov14 = CivilDate(2026, 11, 14);
const _nov20 = CivilDate(2026, 11, 20);

String ids(AppUnderTest app, CivilDate d) =>
    app.schedule.schedule.resolve(d).shiftIds.join('+');

ImportWizardState wizardOf(AppUnderTest app) =>
    app.container.read(importWizardProvider);

void main() {
  setUpAll(initializeLocale);

  group('.ics', () {
    testWidgets('picks the file, expands the series and imports', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _ics);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );

      await tapKey(tester, 'import-source-ics');
      expect(picker.asked, [ImportFileKind.ics]);
      expect(stepOf(tester), 'Paso 2 de 4');
      expect(find.text('Archivo: turnos.ics'), findsOneWidget);
      expect(find.text('El archivo trae 3 eventos.'), findsOneWidget);
      // The range is the days the file mentions.
      expect(find.text('9 nov 2026'), findsOneWidget);
      expect(find.text('24 nov 2026'), findsOneWidget);

      await tapKey(tester, 'import-next');
      expect(stepOf(tester), 'Paso 3 de 4');
      // 6 Mañana + 3 Libre + 1 Noche (10 eventos) en 9 días: el 16 tiene un
      // «Libre» y un «Mañana»; el VALARM y el VTODO no son eventos.
      expect(find.textContaining('9 días en 3 títulos'), findsOneWidget);
      expect(byKey('import-suggested-manana'), findsOneWidget);
      expect(byKey('import-suggested-libre'), findsOneWidget);
      expect(byKey('import-suggested-noche'), findsOneWidget);
      expect(find.text('No soy un turno'), findsNothing);
      expect(find.text('Una tarea'), findsNothing);

      await tapKey(tester, 'import-next');
      expect(stepOf(tester), 'Paso 4 de 4');
      await tapKey(tester, 'import-apply');
      await flush(app);

      expect(ids(app, _nov9), 'morning');
      expect(ids(app, const CivilDate(2026, 11, 10)), 'morning');
      expect(ids(app, const CivilDate(2026, 11, 23)), 'morning');
      expect(ids(app, _nov14), 'rest');
      // A Monday that is also a «Libre» day: both, all-day first.
      expect(ids(app, const CivilDate(2026, 11, 16)), 'rest+morning');
      // Noche at 22:00 Madrid on the 20th, whatever the zone of the file.
      expect(ids(app, _nov20), 'night');
    });

    testWidgets('a day moved to other hours keeps them', (tester) async {
      const variant = 'manana\n540-1020';
      const moved = CivilDate(2027, 1, 13);
      final picker = FakePicker()..next = fileOf('turnos.ics', _movedIcs);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');
      expect(find.textContaining('10 días en 1 título'), findsOneWidget);
      expect(byKey('import-group-manana'), findsOneWidget);
      expect(byKey('import-group-$variant'), findsOneWidget);
      expect(byKey('import-variant-manana'), findsNothing);
      expect(byKey('import-variant-$variant'), findsOneWidget);
      expect(find.text('Mismo título, con otro horario'), findsOneWidget);
      expect(find.text('Nuevo: Mañana 09:00–17:00'), findsOneWidget);
      expect(byKey('import-suggested-$variant'), findsOneWidget);
      // The usual 07:00-15:00 goes to «Mañana», which is 06:00-14:00; the
      // new type has the hours of its days.
      expect(
        (tester.widget(byKey('import-hours-manana')) as Text).data,
        'Tu tipo «Mañana» es de ${keepTimeRangesTogether('06:00–14:00')}: '
        'estos días tendrán ese horario.',
      );
      expect(byKey('import-hours-$variant'), findsNothing);

      await tapKey(tester, 'import-next');
      await tapKey(tester, 'import-apply');
      await flush(app);

      expect(ids(app, const CivilDate(2027, 1, 11)), 'morning');
      final type = app.schedule.schedule.shiftTypeById(ids(app, moved))!;
      expect((type.startMinute, type.endMinute), (9 * 60, 17 * 60));
    });

    testWidgets('an .ics of Turnly with a split shift gives its type back', (
      tester,
    ) async {
      const partido = ShiftType(
        id: 'partido',
        code: 'P',
        name: 'Partido',
        colorValue: 0xFF336699,
        category: ShiftCategory.work,
        startMinute: 9 * 60,
        endMinute: 13 * 60,
        segment2StartMinute: 17 * 60,
        segment2DurationMinutes: 4 * 60,
      );
      const days = [_nov20, CivilDate(2026, 11, 21)];
      final picker = FakePicker();
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      app.container
          .read(scheduleControllerProvider.notifier)
          .saveShiftType(partido);
      await flush(app);
      picker.next = fileOf(
        'turnly.ics',
        const IcsWriter().write(
          events: buildIcsEvents(
            Schedule(
              shiftTypes: const [partido],
              entries: {
                for (final d in days)
                  d: DayEntry(date: d, shiftTypeIds: const ['partido']),
              },
            ),
            calendarId: 'main',
            from: days.first,
            to: days.last,
            location: tz.getLocation('Europe/Madrid'),
          ),
          stamp: DateTime.utc(2026, 11, 1),
        ),
      );
      final typesBefore = app.schedule.schedule.shiftTypes.length;
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');
      expect(find.textContaining('2 días en 1 título'), findsOneWidget);
      expect(byKey('import-group-partido p'), findsOneWidget);
      // Both stretches of the day are on the card.
      expect(
        find.textContaining(
          keepTimeRangesTogether('09:00–13:00 + 17:00–21:00'),
        ),
        findsOneWidget,
      );
      expect(byKey('import-suggested-partido p'), findsOneWidget);
      expect(byKey('import-hours-partido p'), findsNothing);

      await tapKey(tester, 'import-next');
      await tapKey(tester, 'import-apply');
      await flush(app);
      for (final d in days) {
        expect(ids(app, d), 'partido');
      }
      expect(app.schedule.schedule.shiftTypes, hasLength(typesBefore));
    });

    testWidgets('a type with the hours of the group gives no warning', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _ics);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');
      expect(byKey('import-group-manana'), findsOneWidget);
      expect(byKey('import-hours-manana'), findsNothing);
      // All-day: nothing to compare, even against a type with hours.
      final wizard = app.container.read(importWizardProvider.notifier);
      wizard.setMapping('libre', const MapToType('night'));
      await tester.pumpAndSettle();
      expect(byKey('import-hours-libre'), findsNothing);

      // A type without hours: it says they are lost.
      wizard.setMapping('manana', const MapToType('rest'));
      await tester.pumpAndSettle();
      expect(
        (tester.widget(byKey('import-hours-manana')) as Text).data,
        'Tu tipo «Libre» no tiene horario: estos días se guardarán sin hora.',
      );

      // Chosen by hand with other hours: it warns.
      wizard.setMapping('manana', const MapToType('night'));
      await tester.pumpAndSettle();
      expect(byKey('import-hours-manana'), findsOneWidget);
    });

    testWidgets('a range that changes the usual hours drops the old choice', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _movedIcs);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      final wizard = app.container.read(importWizardProvider.notifier);
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');
      wizard.setMapping('manana', const MapToType('afternoon'));
      await tester.pumpAndSettle();

      // The same range keeps it.
      wizard.back();
      await tester.pumpAndSettle();
      await tapKey(tester, 'import-next');
      expect(wizardOf(app).mappings['manana'], const MapToType('afternoon'));

      // Only the moved day: its hours are now the ones of the title.
      wizard.back();
      wizard.setRange(
        const ImportRange(CivilDate(2027, 1, 13), CivilDate(2027, 1, 13)),
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'import-next');
      expect(wizardOf(app).groups.single.startMinute, 9 * 60);
      expect(wizardOf(app).mappings['manana'], const MapToType('morning'));
    });

    testWidgets('a type with other hours on earlier days says so', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _movedIcs);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      // «Mañana» is 07:00-15:00 from 15 January on only.
      final old = app.schedule.schedule.shiftTypeById('morning')!;
      app.container
          .read(scheduleControllerProvider.notifier)
          .saveShiftType(
            ShiftType(
              id: old.id,
              code: old.code,
              name: old.name,
              colorValue: old.colorValue,
              category: old.category,
              startMinute: 7 * 60,
              endMinute: 15 * 60,
            ),
            onlyFrom: const CivilDate(2027, 1, 15),
          );
      await flush(app);
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');
      expect(
        (tester.widget(byKey('import-hours-manana')) as Text).data,
        'En algunos de estos días, tu tipo «Mañana» tiene otro horario: '
        'se usará el del tipo.',
      );
    });

    testWidgets('a choice is not reused for other hours of the title', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _movedIcs);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      final wizard = app.container.read(importWizardProvider.notifier);
      await tapKey(tester, 'import-source-ics');
      // Only 07:00-15:00 days, then only the 09:00-17:00 one.
      wizard.setRange(
        const ImportRange(CivilDate(2027, 1, 4), CivilDate(2027, 1, 11)),
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'import-next');
      wizard.setMapping('manana', const MapToType('afternoon'));
      wizard.back();
      wizard.setRange(
        const ImportRange(CivilDate(2027, 1, 13), CivilDate(2027, 1, 13)),
      );
      await tester.pumpAndSettle();
      await tapKey(tester, 'import-next');
      expect(wizardOf(app).mappings['manana'], const MapToType('morning'));
    });

    testWidgets('a new range works out every automatic choice again', (
      tester,
    ) async {
      const variant = 'turno\n540-1020';
      final picker = FakePicker()..next = fileOf('turnos.ics', _turnoIcs);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      final wizard = app.container.read(importWizardProvider.notifier);
      await tapKey(tester, 'import-source-ics');
      await tapKey(tester, 'import-next');

      Future<void> upTo(int day) async {
        wizard.back();
        wizard.setRange(
          ImportRange(const CivilDate(2027, 1, 4), CivilDate(2027, 1, day)),
        );
        await tester.pumpAndSettle();
        await tapKey(tester, 'import-next');
      }

      Map<String, GroupMapping> mappings() => wizardOf(app).mappings;

      // Five usual days: «Mañana» by their hours, and a new type for the other.
      expect(mappings()['turno'], const MapToType('morning'));
      expect(mappings()[variant], isA<CreateType>());

      // Three are too few to suggest by hours: no new type is left behind.
      await upTo(7);
      expect(mappings()['turno'], const IgnoreGroup());
      expect(mappings()[variant], const IgnoreGroup());

      // The automatic «Ignorar» does not stick either.
      await upTo(9);
      expect(mappings()['turno'], const MapToType('morning'));
      expect(mappings()[variant], isA<CreateType>());

      // What was chosen by hand does.
      wizard.setMapping(variant, const IgnoreGroup());
      await upTo(8);
      expect(mappings()['turno'], const MapToType('morning'));
      expect(mappings()[variant], const IgnoreGroup());
      await upTo(9);
      expect(mappings()[variant], const IgnoreGroup());
    });

    testWidgets('a narrower range leaves events out', (tester) async {
      final picker = FakePicker()..next = fileOf('turnos.ics', _ics);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-ics');
      app.container
          .read(importWizardProvider.notifier)
          .setRange(
            const ImportRange(CivilDate(2026, 11, 9), CivilDate(2026, 11, 12)),
          );
      await tester.pumpAndSettle();
      await tapKey(tester, 'import-next');
      expect(find.textContaining('2 días en 1 título'), findsOneWidget);
    });

    testWidgets(
      'a file that is not a calendar is a message and the choice stays',
      (tester) async {
        final picker = FakePicker()..next = fileOf('cosa.ics', 'hola,esto,no');
        await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
        await tapKey(tester, 'import-source-ics');
        expect(
          find.text('Ese archivo no parece un calendario .ics.'),
          findsOneWidget,
        );
        expect(byKey('import-source-ics'), findsOneWidget);
      },
    );

    testWidgets('a calendar with no events says so', (tester) async {
      final picker = FakePicker()
        ..next = fileOf(
          'vacio.ics',
          'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nEND:VCALENDAR\r\n',
        );
      await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
      await tapKey(tester, 'import-source-ics');
      expect(find.text('No hay eventos en esas fechas.'), findsOneWidget);
    });

    testWidgets('a file over 5 MB is refused with a message', (tester) async {
      final picker = FakePicker()
        ..next = const PickedImportFile.problem(ImportProblem.fileTooLarge);
      await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
      await tapKey(tester, 'import-source-ics');
      expect(
        find.text(
          'El archivo pesa más de 5 MB. Al exportarlo, elige menos fechas.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('bytes the picker could not read are a message', (
      tester,
    ) async {
      final picker = FakePicker()
        ..next = PickedImportFile.bytes(
          'raro.ics',
          Uint8List.fromList([0, 1, 2, 3, 0, 0]),
        );
      await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
      await tapKey(tester, 'import-source-ics');
      // H-T22-3: it says which files are accepted.
      expect(
        find.textContaining(
          'Aceptamos .csv, .ics y la copia .Shifter de LRHSoft.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('cancelling the picker changes nothing', (tester) async {
      final picker = FakePicker();
      await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
      await tapKey(tester, 'import-source-ics');
      expect(picker.asked, [ImportFileKind.ics]);
      expect(find.text('¿De dónde vienen tus turnos?'), findsOneWidget);
      expect(find.textContaining('no parece'), findsNothing);
    });
  });

  group('CSV', () {
    testWidgets('one title with several hours', (tester) async {
      const other = 'manana\n540-1020';
      const noEnd = 'manana\n600-';
      final picker = FakePicker()
        ..next = fileOf(
          'horas.csv',
          'Fecha;Turno;Inicio;Fin\n'
              '09/11/2026;Mañana;06:00;14:00\n'
              '10/11/2026;Mañana;06:00;14:00\n'
              '11/11/2026;Mañana;06:00;14:00\n'
              '12/11/2026;Mañana;09:00;17:00\n'
              '13/11/2026;Mañana;10:00;\n',
        );
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-csv');
      await tapKey(tester, 'import-next');
      expect(find.textContaining('5 días en 1 título'), findsOneWidget);
      expect(find.text('Nuevo: Mañana 09:00–17:00'), findsOneWidget);
      expect(byKey('import-variant-$noEnd'), findsOneWidget);
      // No end: nothing is made up, the person decides.
      expect(wizardOf(app).mappings[noEnd], const IgnoreGroup());
      expect(wizardOf(app).mappings[other], isA<CreateType>());

      await tapKey(tester, 'import-next');
      await tapKey(tester, 'import-apply');
      await flush(app);
      expect(ids(app, _nov9), 'morning');
      final type = app.schedule.schedule.shiftTypeById(
        ids(app, const CivilDate(2026, 11, 12)),
      )!;
      expect((type.startMinute, type.endMinute), (9 * 60, 17 * 60));
      // The day left out keeps what the rotation gives.
      expect(ids(app, const CivilDate(2026, 11, 13)), 'night');
    });

    testWidgets('columns are guessed, previewed and can be changed', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.csv', _csv);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-csv');
      expect(picker.asked, [ImportFileKind.csv]);
      expect(stepOf(tester), 'Paso 2 de 4');
      expect(find.text('¿Qué es cada columna?'), findsOneWidget);
      expect(byKey('import-csv-preview'), findsOneWidget);
      // The header row and the first data row.
      expect(find.text('Fecha'), findsWidgets);
      expect(find.text('09/11/2026'), findsOneWidget);
      final columns = wizardOf(app).columns!;
      expect(
        (columns.date, columns.title, columns.start, columns.end),
        (0, 1, 2, 3),
      );

      // Drop the end time: the shift is then known by its start only.
      await tapKey(tester, 'import-column-end');
      await tester.tap(find.text('Ninguna'));
      await tester.pumpAndSettle();
      expect(wizardOf(app).columns!.end, isNull);
      expect(find.text('Ninguna'), findsOneWidget);
    });

    testWidgets('titles to shifts, bad rows counted, then the import', (
      tester,
    ) async {
      final picker = FakePicker()..next = fileOf('turnos.csv', _csv);
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-csv');
      await tapKey(tester, 'import-next');
      expect(stepOf(tester), 'Paso 3 de 4');
      // 2 Mañana + 1 Tarde + 1 Libre; two rows have no valid date or title.
      expect(find.textContaining('4 días en 3 títulos'), findsOneWidget);
      expect(find.textContaining('2 filas se han saltado'), findsOneWidget);
      expect(find.textContaining('la línea 5'), findsOneWidget);
      expect(byKey('import-suggested-manana'), findsOneWidget);
      expect(byKey('import-suggested-tarde'), findsOneWidget);

      await tapKey(tester, 'import-next');
      await tapKey(tester, 'import-apply');
      await flush(app);
      expect(ids(app, _nov9), 'morning');
      expect(ids(app, const CivilDate(2026, 11, 11)), 'afternoon');
      expect(ids(app, _nov14), 'rest');
    });

    testWidgets('the columns step fits a narrow phone with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final picker = FakePicker()..next = fileOf('turnos.csv', _csv);
      final app = await AppUnderTest.pump(
        tester,
        size: const Size(320, 1800),
        overrides: importOverrides(phone: FakeDeviceCalendar(), picker: picker),
      );
      await app.openSettings();
      await tapKey(tester, 'settings-import');
      await tapKey(tester, 'import-source-csv');
      expect(tester.takeException(), isNull, reason: 'columns');
      await tapKey(tester, 'import-column-start');
      expect(tester.takeException(), isNull, reason: 'column sheet');
    });

    testWidgets('a CSV with no date column is a message', (tester) async {
      final picker = FakePicker()..next = fileOf('x.csv', 'a,b\nc,d\ne,f\n');
      await openImport(tester, phone: FakeDeviceCalendar(), picker: picker);
      await tapKey(tester, 'import-source-csv');
      expect(
        find.text('No hemos encontrado una columna de fechas en ese CSV.'),
        findsOneWidget,
      );
    });

    testWidgets('the header switch re-reads the first row', (tester) async {
      final picker = FakePicker()
        ..next = fileOf('x.csv', '09/11/2026,M\n10/11/2026,T\n');
      final app = await openImport(
        tester,
        phone: FakeDeviceCalendar(),
        picker: picker,
      );
      await tapKey(tester, 'import-source-csv');
      expect(wizardOf(app).csv!.hasHeader, isFalse);
      await tapKey(tester, 'import-csv-header-switch');
      expect(wizardOf(app).csv!.hasHeader, isTrue);
    });
  });

  group('a file handed to the app', () {
    testWidgets('the route opens the wizard already reading it', (
      tester,
    ) async {
      final app = await AppUnderTest.pump(
        tester,
        size: importTestSize,
        overrides: importOverrides(
          phone: FakeDeviceCalendar(),
          picker: FakePicker(),
        ),
      );
      // What the system share does: the route with the file as `extra`.
      final context = tester.element(find.byType(Scaffold).first);
      unawaited(
        GoRouter.of(context)
            .push(AppRoutes.settingsImport, extra: fileOf('turnos.ics', _ics)),
      );
      await tester.pumpAndSettle();
      expect(stepOf(tester), 'Paso 2 de 4');
      expect(find.text('Archivo: turnos.ics'), findsOneWidget);
      expect(wizardOf(app).source, ImportSourceKind.icsFile);
    });

    testWidgets('kind comes from the name, or from the first bytes', (
      tester,
    ) async {
      expect(fileOf('a.ICS', '').kind, ImportFileKind.ics);
      expect(fileOf('a.csv', '').kind, ImportFileKind.csv);
      expect(fileOf('a.txt', '').kind, ImportFileKind.csv);
      expect(fileOf('descarga', 'BEGIN:VCALENDAR\n').kind, ImportFileKind.ics);
      expect(fileOf('descarga', 'fecha,turno').kind, ImportFileKind.csv);
    });
  });
}
