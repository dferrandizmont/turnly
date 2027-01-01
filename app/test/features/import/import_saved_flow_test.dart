import 'dart:async';

import 'package:cuadrante/core/bootstrap/bootstrap.dart' show initializeLocale;
import 'package:cuadrante/core/database/database_provider.dart';
import 'package:cuadrante/core/widgets/choice_pill.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/import/application/import_wizard.dart';
import 'package:cuadrante/features/import/domain/import_plan.dart';
import 'package:cuadrante/features/schedule/application/schedule_providers.dart';
import 'package:cuadrante/features/schedule/data/schedule_repository.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fake_device_calendar.dart';
import 'import_ui_support.dart';

const _ics = '''BEGIN:VCALENDAR\r
BEGIN:VEVENT\r
UID:a\r
DTSTART:20261109T060000\r
DTEND:20261109T140000\r
SUMMARY:Mañana\r
END:VEVENT\r
END:VCALENDAR\r
''';

const _nov9 = CivilDate(2026, 11, 9);

/// Holds the write of the days until [gate] completes (or fails with it).
class _GatedRepository extends ScheduleRepository {
  _GatedRepository(super.db) : super(now: () => harnessNow);

  Completer<void>? gate;

  @override
  Future<void> apply(String calendarId, ScheduleChange change) async {
    await gate?.future;
    await super.apply(calendarId, change);
  }
}

void main() {
  setUpAll(initializeLocale);

  /// The import of one day, on its last step, with the writes held.
  Future<({AppUnderTest app, _GatedRepository repository})> preview(
    WidgetTester tester,
  ) async {
    late _GatedRepository repository;
    final app = await openImport(
      tester,
      phone: FakeDeviceCalendar(),
      picker: FakePicker()..next = fileOf('turnos.ics', _ics),
      overrides: [
        scheduleRepositoryProvider.overrideWith(
          (ref) =>
              repository = _GatedRepository(ref.watch(appDatabaseProvider)),
        ),
      ],
    );
    await tapKey(tester, 'import-source-ics');
    await tapKey(tester, 'import-next');
    await tapKey(tester, 'import-next');
    app.container.read(scheduleRepositoryProvider);
    repository.gate = Completer<void>();
    return (app: app, repository: repository);
  }

  Future<String> stored(AppUnderTest app) => app.real(() async {
    final repository = ScheduleRepository(app.database, now: () => harnessNow);
    final snapshot = await repository.load(app.schedule.calendarId);
    return snapshot.schedule.resolve(_nov9).shiftIds.join('+');
  });

  testWidgets('success is only said once the import is stored', (tester) async {
    final (:app, :repository) = await preview(tester);
    final before = await stored(app);

    await tester.tap(byKey('import-apply'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.textContaining('Se ha importado'), findsNothing);
    expect(stepOf(tester), 'Paso 4 de 4');
    // The preview still says what is being written.
    expect(find.text('Importar 1 día'), findsOneWidget);
    expect(await stored(app), before);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    await flush(app);
    expect(find.textContaining('Se ha importado 1 día'), findsOneWidget);
    expect(byKey('import-step-of'), findsNothing);
    expect(await stored(app), 'morning');
  });

  testWidgets('an import dropped by a rewrite of the data is not done', (
    tester,
  ) async {
    final (:app, :repository) = await preview(tester);
    repository.gate = null;
    final before = await stored(app);
    // A restore in progress: what is queued while it runs is thrown away.
    final restore = Completer<void>();
    unawaited(
      app.container
          .read(scheduleControllerProvider.notifier)
          .runExclusive(() => restore.future),
    );

    await tester.tap(byKey('import-apply'));
    await tester.pump();
    restore.complete();
    await tester.pumpAndSettle();
    await flush(app);

    expect(find.textContaining('Se ha importado'), findsNothing);
    expect(
      find.text('No se ha podido importar. Prueba otra vez.'),
      findsOneWidget,
    );
    expect(await stored(app), before);
  });

  testWidgets('the choice for conflicts is fixed while it is written', (
    tester,
  ) async {
    final (:app, :repository) = await preview(tester);
    ImportWizardState wizard() => app.container.read(importWizardProvider);
    // 9 Nov already has a shift.
    expect(byKey('import-conflict-keep'), findsOneWidget);

    await tester.tap(byKey('import-apply'));
    await tester.pump(const Duration(milliseconds: 200));
    for (final key in ['import-conflict-replace', 'import-conflict-keep']) {
      expect(tester.widget<ChoicePill>(byKey(key)).onTap, isNull);
    }
    app.container
        .read(importWizardProvider.notifier)
        .setPolicy(ConflictPolicy.keep);
    expect(wizard().policy, ConflictPolicy.replace);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    await flush(app);
    expect(await stored(app), 'morning');
  });

  testWidgets('a write that fails keeps the wizard and says so', (
    tester,
  ) async {
    final (:app, :repository) = await preview(tester);
    final before = await stored(app);

    await tester.tap(byKey('import-apply'));
    await tester.pump();
    repository.gate!.completeError(StateError('disk full'));
    await tester.pumpAndSettle();
    await flush(app);

    expect(find.textContaining('Se ha importado'), findsNothing);
    expect(
      find.text('No se ha podido importar. Prueba otra vez.'),
      findsOneWidget,
    );
    expect(stepOf(tester), 'Paso 4 de 4');
    expect(await stored(app), before);
    expect(app.schedule.schedule.resolve(_nov9).shiftIds.join('+'), before);
  });
}
