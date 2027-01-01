import 'dart:async';
import 'dart:io';

import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/spacing.dart' show Sp;
import 'package:cuadrante/core/widgets/app_card.dart';
import 'package:cuadrante/core/database/database_provider.dart';
import 'package:cuadrante/core/providers.dart';
import 'package:cuadrante/core/diagnostics/crash_reporting.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/backup/application/outside_backup_providers.dart';
import 'package:cuadrante/features/backup/data/outside_backup_repository.dart';
import 'package:cuadrante/features/backup/domain/outside_backup.dart'
    show OutsideBackupThreshold;
import 'package:cuadrante/features/settings/application/reset_everything.dart';
import 'package:cuadrante/features/calendar_export/application/ics_export.dart';
import 'package:cuadrante/features/backup/application/backup_models.dart';
import 'package:cuadrante/features/backup/application/folder_backup_engine.dart';
import 'package:cuadrante/features/backup/application/folder_backup_providers.dart';
import 'package:cuadrante/features/backup/data/folder_backup_state_store.dart';
import 'package:cuadrante/features/backup/domain/folder_backup.dart';
import 'package:cuadrante/features/backup/domain/backup_store.dart';
import 'package:cuadrante/features/backup/presentation/backup_format.dart';
import 'package:cuadrante/features/share_link/application/share_link_controller.dart';
import 'package:cuadrante/features/share_link/data/share_link_api.dart';
import 'package:cuadrante/features/share_link/domain/share_token.dart';
import 'package:cuadrante/l10n/app_localizations.dart';
import 'package:cuadrante/features/alarms/application/alarm_providers.dart';
import 'package:cuadrante/features/alarms/data/alarm_scheduler.dart';
import 'package:cuadrante/features/backup/domain/backup_codec.dart';
import 'package:cuadrante/features/backup/application/backup_providers.dart';
import 'package:cuadrante/features/backup/data/export_cache.dart';
import 'package:cuadrante/features/backup/presentation/backup_copy_list.dart';
import 'package:cuadrante/features/calendar/application/calendar_background_providers.dart';
import 'package:cuadrante/features/calendar/data/calendar_background_store.dart';
import 'package:cuadrante/features/calendar_export/application/device_calendar_providers.dart';
import 'package:cuadrante/features/calendar_export/application/calendar_sync_providers.dart';
import 'package:cuadrante/features/calendar_export/application/export_controller.dart';
import 'package:cuadrante/features/calendar_export/data/calendar_sync_repository.dart';
import 'package:cuadrante/features/calendar_export/data/export_origin.dart';
import 'package:cuadrante/features/calendar_export/domain/calendar_sync_settings.dart';
import 'package:cuadrante/features/calendar_export/domain/export_events.dart';
import 'package:cuadrante/features/calendars/application/calendars_providers.dart';
import 'package:cuadrante/features/schedule/domain/civil_date.dart';
import 'package:cuadrante/features/settings/application/reset_notice.dart';
import 'package:cuadrante/features/dnd/application/dnd_providers.dart';
import 'package:cuadrante/features/dnd/data/dnd_channel.dart';
import 'package:cuadrante/features/notes/application/notes_providers.dart';
import 'package:cuadrante/features/notes/data/attachment_store.dart';
import 'package:cuadrante/features/onboarding/presentation/onboarding_screen.dart';
import 'package:cuadrante/features/onboarding/application/onboarding_controller.dart';
import 'package:cuadrante/features/settings/application/reset_providers.dart';
import 'package:cuadrante/features/settings/presentation/reset_screen.dart';
import 'package:cuadrante/features/settings/presentation/settings_widgets.dart';
import 'package:cuadrante/features/widget/application/widget_providers.dart';
import 'package:cuadrante/features/widget/data/widget_publisher.dart';
import 'package:cuadrante/features/widget/domain/widget_sync_planner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/probes.dart';
import '../../support/fake_device_calendar.dart';
import '../backup/backup_ui_support.dart';
import '../backup/folder_backup_support.dart';

void main() {
  setUpAll(initializeLocale);
  Finder key(String value) => find.byKey(ValueKey(value));

  Future<AppUnderTest> open(
    WidgetTester tester,
    BackupUiHarness h, {
    List<Override> extra = const [],
    CalendarBackgroundStore? backgroundStore,
    Size size = const Size(390, 2200),
    Brightness brightness = Brightness.light,
    DateTime Function()? clock,
    FakeDeviceCalendar? phone,
  }) async {
    final app = await AppUnderTest.pump(
      tester,
      size: size,
      platformBrightness: brightness,
      clock: clock,
      overrides: [
        ...h.overrides,
        resetTemporaryDirectoryProvider.overrideWithValue(() async => h.root),
        icsExportDirectoryProvider.overrideWithValue(
          () async => Directory('${h.root.path}/ics-export'),
        ),
        exportCacheProvider.overrideWith(
          (ref) async => ExportCache(Directory('${h.root.path}/cache')),
        ),
        deviceCalendarApiProvider.overrideWithValue(
          phone ?? FakeDeviceCalendar(),
        ),
        attachmentStoreProvider.overrideWith(
          (ref) async =>
              AttachmentStore(Directory('${h.root.path}/attachments')),
        ),
        calendarBackgroundStoreProvider.overrideWith(
          (ref) async =>
              backgroundStore ??
              CalendarBackgroundStore(Directory('${h.root.path}/background')),
        ),
        ...extra,
      ],
    );
    await app.openSettings();
    await tester.ensureVisible(key('settings-reset'));
    await tester.pumpAndSettle();
    await tester.tap(key('settings-reset'));
    await pumpIo(
      tester,
      until: find.byWidgetPredicate(
        (w) =>
            w.key == const ValueKey('reset-share') ||
            w.key == const ValueKey('reset-error'),
      ),
    );
    return app;
  }

  /// The Android side of «Borrar todo», reading and deleting in [phone].
  void mockResetChannel(FakeDeviceCalendar phone) {
    const channel = MethodChannel('app.cuadrante/reset_calendar');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'list') {
        return [
          for (final e in phone.allEvents)
            {'id': e.instanceId, 'description': e.description},
        ];
      }
      await phone.deleteEvent((call.arguments as Map)['id'] as String);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  /// Runs [action] in the test's zone and pumps until it ends: the app chains
  /// its writes there, so awaiting them inside `runAsync` never returns.
  Future<T> settle<T>(WidgetTester tester, Future<T> Function() action) async {
    var done = false;
    late T result;
    unawaited(
      action().then((value) {
        result = value;
        done = true;
      }),
    );
    for (var i = 0; i < 50 && !done; i++) {
      await pumpIo(tester);
    }
    expect(done, isTrue);
    return result;
  }

  /// A one-off export of the calendar on screen, absences included.
  Future<void> exportByHand(WidgetTester tester, AppUnderTest app) async {
    final alive = app.container.listen(exportControllerProvider, (_, _) {});
    await pumpIo(tester);
    final export = app.container.read(exportControllerProvider.notifier);
    export.setIncludeAbsences(true);
    await pumpIo(tester);
    await settle(tester, export.start);
    expect(app.container.read(exportControllerProvider).result, isNotNull);
    alive.close();
    await pumpIo(tester);
  }

  Future<void> eraseEverything(WidgetTester tester) async {
    await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
    await tester.tap(key('confirm-ok'));
    await pumpIo(tester, until: find.byType(OnboardingScreen));
  }

  testWidgets('erases what was exported by hand from a calendar since deleted', (
    tester,
  ) async {
    final phone = FakeDeviceCalendar();
    mockResetChannel(phone);
    final h = BackupUiHarness(tester);
    final app = await open(tester, h, phone: phone);
    final calendars = app.container.read(calendarsRepositoryProvider);
    final schedule = app.container.read(scheduleControllerProvider.notifier);
    final second = await settle(
      tester,
      () => calendars.create(name: 'Otro', colorValue: 0xFF000000),
    );
    await settle(tester, () => schedule.switchCalendar(second.id));
    schedule.setDayShifts(harnessToday.addDays(2), const ['vacation']);
    await settle(tester, () => schedule.pendingWrites);
    await exportByHand(tester, app);
    expect(phone.allEvents.map((e) => e.title), ['Vacaciones · V']);

    await settle(tester, () => schedule.switchCalendar('main'));
    await settle(tester, () => calendars.archive(second.id));
    await settle(tester, () => calendars.deleteArchived(second.id));
    await pumpIo(tester);
    await eraseEverything(tester);
    expect(phone.allEvents, isEmpty);
    expect(key('reset-cleanup-warning'), findsNothing);
  });

  testWidgets('after another copy is restored, exports replace and erase the '
      'earlier events', (tester) async {
    final phone = FakeDeviceCalendar();
    mockResetChannel(phone);
    final h = BackupUiHarness(tester);
    final app = await open(tester, h, phone: phone);
    final schedule = app.container.read(scheduleControllerProvider.notifier);
    final day = harnessToday.addDays(2);
    List<String> on(CivilDate date) => [
      for (final e in phone.allEvents)
        if (ExportTag.parse(e.description)?.date == date) e.title,
    ];
    schedule.setDayShifts(day, const ['vacation']);
    await settle(tester, () => schedule.pendingWrites);
    await exportByHand(tester, app);
    expect(on(day), ['Vacaciones · V']);

    // A restored copy brings its own calendar, created at another moment.
    await app.real(
      () => app.database.customStatement(
        "UPDATE calendars SET created_at = 12345 WHERE id = 'main'",
      ),
    );
    schedule.setDayShifts(day, const ['night']);
    await settle(tester, () => schedule.pendingWrites);
    await exportByHand(tester, app);
    expect(on(day), ['Noche · N']);

    await eraseEverything(tester);
    expect(phone.allEvents, isEmpty);
  });

  for (final broken in const ['signatures', 'settings']) {
    testWidgets('unreadable export $broken: the calendar step warns', (
      tester,
    ) async {
      final phone = FakeDeviceCalendar();
      final id = phone.addCalendar('Turnly');
      phone.addSimpleEvent(
        id,
        'Mañana · M',
        DateTime(2026, 10, 19, 6),
        DateTime(2026, 10, 19, 14),
        description:
            '$exportMarkerLine\n'
            '${exportTag('main', harnessToday, 'morning', 0)}',
      );
      mockResetChannel(phone);
      final h = BackupUiHarness(tester);
      final app = await open(
        tester,
        h,
        phone: phone,
        extra: [
          if (broken == 'signatures')
            exportOriginsProvider.overrideWithValue(_BrokenOrigins())
          else
            calendarSyncRepositoryProvider.overrideWith(
              (ref) => _BrokenSyncRepository(ref.watch(appDatabaseProvider)),
            ),
        ],
      );
      await eraseEverything(tester);
      expect(
        app.container.read(resetCleanupNoticeProvider),
        contains(ResetCleanupStep.calendar),
      );
      expect(key('reset-cleanup-warning'), findsOneWidget);
      expect(phone.allEvents, hasLength(1), reason: 'nothing deleted blindly');
    });
  }

  testWidgets('reset is the last row in its own danger section', (
    tester,
  ) async {
    final app = await AppUnderTest.pump(tester, size: const Size(390, 3600));
    await app.openSettings();
    final rows = tester
        .widgetList<SettingsRow>(find.byType(SettingsRow))
        .toList();
    expect(rows.last.key, const ValueKey('settings-reset'));
    expect(rows.last.destructive, isTrue);
    final section = find.ancestor(
      of: key('settings-reset'),
      matching: find.byType(SettingsSection),
    );
    expect(section, findsOneWidget);
    expect(
      find.descendant(of: section, matching: find.byType(SettingsRow)),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(key('settings-reset')).dy,
      greaterThan(tester.getTopLeft(key('settings-about')).dy),
    );
  });

  testWidgets('lists all data, saves a copy and shares that saved backup', (
    tester,
  ) async {
    final h = BackupUiHarness(tester);
    await open(tester, h);
    expect(find.byType(ResetScreen), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('es'));
    final expected = [
      l10n.resetCalendars,
      l10n.resetNotes,
      l10n.resetAbsences,
      l10n.resetHolidays,
      l10n.resetSwaps,
      l10n.resetAlarms,
      l10n.resetWidget,
      l10n.resetDnd,
      l10n.resetCalendarEvents,
      l10n.resetShareLink,
      l10n.resetFolderBackup,
      l10n.resetPreferences,
    ];
    for (final item in expected) {
      expect(find.text(item), findsOneWidget);
      expect(
        find.descendant(of: key('reset-items'), matching: find.text(item)),
        findsOneWidget,
      );
    }
    // One icon per item, in the card, and no bullet lists left.
    expect(
      find.descendant(of: key('reset-items'), matching: find.byType(Icon)),
      findsNWidgets(expected.length),
    );
    expect(
      tester
          .widgetList<Text>(find.byType(Text))
          .where((t) => t.data?.startsWith('• ') ?? false),
      isEmpty,
    );
    expect(find.text(l10n.resetListTitle.toUpperCase()), findsOneWidget);
    // What stays is a note in a tinted card, not a heading.
    expect(find.text(l10n.resetKeepLanguage), findsOneWidget);
    expect(
      find.ancestor(
        of: key('reset-keep-note'),
        matching: find.byWidgetPredicate((w) => w is AppCard && w.tinted),
      ),
      findsOneWidget,
    );
    // The copy is dated in words, never by its file name.
    expect(key('reset-status'), findsOneWidget);
    expect(
      find.text('Antes de borrar guardamos una copia de hoy a las 12:00.'),
      findsOneWidget,
    );
    expect(find.textContaining('pre-reset-'), findsNothing);
    expect(find.textContaining('.turnly'), findsNothing);
    expect(h.files, hasLength(1));
    await tapIo(tester, key('reset-share'));
    expect(h.shared, hasLength(1));
    final data = const BackupCodec().decode(h.shared.single.bytes).data;
    expect(data.dayEntries, isNotEmpty);
    expect(h.shared.single.fileName, h.files.single);
  });

  test('the saved copy is dated in words for today, yesterday and older', () {
    final l10n = lookupAppLocalizations(const Locale('es'));
    final now = DateTime(2026, 11, 5, 9);
    String say(DateTime at) {
      final p = backupWhenParts(l10n, at, now);
      return l10n.resetBackupSavedAt(p.day, p.time, p.date);
    }

    expect(
      say(DateTime(2026, 11, 5, 8, 13)),
      'Antes de borrar guardamos una copia de hoy a las 08:13.',
    );
    expect(
      say(DateTime(2026, 11, 4, 23, 5)),
      'Antes de borrar guardamos una copia de ayer a las 23:05.',
    );
    expect(
      say(DateTime(2026, 11, 3, 14, 52)),
      'Antes de borrar guardamos una copia del 3 de noviembre a las 14:52.',
    );
    final old = backupWhenParts(l10n, DateTime(2026, 11, 3, 14, 52), now);
    expect(
      l10n.resetConfirmBody(old.day, old.time, old.date),
      'No se puede deshacer, pero tienes la copia del 3 de noviembre a las 14:52.',
    );
    final yesterday = backupWhenParts(l10n, DateTime(2026, 11, 4, 23, 5), now);
    expect(
      l10n.resetConfirmBody(yesterday.day, yesterday.time, yesterday.date),
      'No se puede deshacer, pero tienes la copia de ayer a las 23:05.',
    );
  });

  for (final (name, size, scale, brightness) in [
    ('phone x1.3 light', const Size(360, 3000), 1.3, Brightness.light),
    ('phone x2 dark', const Size(320, 4200), 2.0, Brightness.dark),
    ('tablet x1.3 light', const Size(900, 1600), 1.3, Brightness.light),
  ]) {
    testWidgets('lays out without overflow: $name', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      final h = BackupUiHarness(tester);
      await open(tester, h, size: size, brightness: brightness);
      final l10n = lookupAppLocalizations(const Locale('es'));
      expect(tester.takeException(), isNull);
      for (final item in [
        l10n.resetCalendars,
        l10n.resetCalendarEvents,
        l10n.resetFolderBackup,
        l10n.resetPreferences,
      ]) {
        expect(find.text(item), findsOneWidget);
      }
      expect(find.text(l10n.resetKeepLanguage), findsOneWidget);
      expect(find.text(l10n.resetShare), findsOneWidget);
      expect(find.text(l10n.resetDelete), findsOneWidget);
      expect(
        tester.getSize(key('reset-items')).width,
        lessThanOrEqualTo(Sp.maxContentWidth),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'confirmation can be cancelled; confirming reaches first use with copy intact',
    (tester) async {
      final h = BackupUiHarness(tester);
      final scheduler = FakeAlarmScheduler();
      final widget = FakeWidgetPublisher();
      final dnd = FakeDndChannel();
      final app = await open(
        tester,
        h,
        extra: [
          alarmSchedulerProvider.overrideWithValue(scheduler),
          widgetPublisherProvider.overrideWithValue(widget),
          dndChannelProvider.overrideWithValue(dnd),
        ],
      );
      final dndCancellations = dnd.cancelCalls;
      final preparedCopy = h.filesStartingWith('pre-reset-').single;
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      expect(find.text('¿Borrar todo?'), findsOneWidget);
      expect(
        find.text(
          'No se puede deshacer, pero tienes la copia de hoy a las 12:00.',
        ),
        findsOneWidget,
      );
      await tester.tap(key('confirm-cancel'));
      await pumpIo(tester);
      expect(h.filesStartingWith('pre-reset-'), [preparedCopy]);
      expect(app.schedule.schedule.entries, isNotEmpty);
      expect(scheduler.cancelAllCalls, 0);
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(ResetScreen), findsNothing);
      expect(app.schedule.schedule.entries, isEmpty);
      expect(app.schedule.schedule.runs, isEmpty);
      expect(scheduler.cancelAllCalls, 1);
      expect(dnd.cancelCalls, greaterThan(dndCancellations));
      expect(widget.stored, isNull);
      final reloads = widget.reloadCount;
      unawaited(
        app.container
            .read(widgetSyncProvider)
            .request(WidgetSyncTrigger.appResumed),
      );
      await pumpIo(
        tester,
        until: find.byWidgetPredicate(
          (w) => w is OnboardingScreen && widget.reloadCount > reloads,
        ),
      );
      expect(
        widget.stored,
        isNull,
        reason: 'resume during first use keeps the widget empty',
      );
      expect(h.filesStartingWith('pre-reset-'), [preparedCopy]);
      // Past debounce and spacing: first use must keep the empty database
      // out of the automatic store, even after a fresh runner is created.
      await tester.pump(const Duration(minutes: 16));
      await pumpIo(tester);
      expect(h.filesStartingWith('turnly-'), isEmpty);
      app.container.invalidate(autoBackupRunnerProvider);
      app.container.read(autoBackupRunnerProvider);
      await pumpIo(tester);
      await tester.pump(const Duration(minutes: 16));
      await pumpIo(tester);
      expect(h.filesStartingWith('turnly-'), isEmpty);
      await tester.tap(key('onboarding-restore'));
      await pumpIo(tester, until: key('backup-status'));
      await pumpIo(tester, until: find.byType(BackupCopyList));
      final copies = app.container.read(backupCopiesProvider).requireValue;
      expect(copies, isNotEmpty);
      expect(copies.every((c) => h.files.contains(c.id)), isTrue);
      expect(find.byKey(const ValueKey('backup-copies-empty')), findsNothing);
      expect(find.textContaining('Antes de empezar de cero'), findsWidgets);
      await app.back();
      final onboarding = app.container.read(
        onboardingControllerProvider.notifier,
      );
      onboarding.choosePaint();
      unawaited(onboarding.finish());
      await pumpIo(
        tester,
        until: find.byWidgetPredicate(
          (w) =>
              w is OnboardingScreen &&
              app.container.read(onboardingControllerProvider).stage ==
                  OnboardingStage.ready,
        ),
      );
      expect(
        app.container.read(onboardingControllerProvider).saveFailed,
        isFalse,
      );
      expect(app.container.read(autoBackupReadyProvider).value, isTrue);
      expect(app.container.read(autoBackupRunnerProvider).enabled, isTrue);
      await tester.pump(const Duration(seconds: 11));
      await pumpIo(
        tester,
        until: find.byWidgetPredicate(
          (w) =>
              w is OnboardingScreen &&
              h.filesStartingWith('turnly-').isNotEmpty &&
              !app.container.read(autoBackupRunnerProvider).status.running,
        ),
      );
      expect(h.filesStartingWith('turnly-'), hasLength(1));
      await app.container.read(autoBackupRunnerProvider).pause();
    },
  );

  testWidgets('«Borrar todo» also forgets the notice about the copy outside', (
    tester,
  ) async {
    final h = BackupUiHarness(tester);
    final app = await open(tester, h);
    final settings = app.container.read(outsideBackupSettingsProvider.notifier);
    await app.real(() async {
      await settings.recordExport(DateTime(2026, 10, 1, 22));
      await settings.setThreshold(OutsideBackupThreshold.days60);
    });
    expect(
      app.container.read(outsideBackupSettingsProvider).value!.threshold,
      OutsideBackupThreshold.days60,
    );
    await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
    await tester.tap(key('confirm-ok'));
    await pumpIo(tester, until: find.byType(OnboardingScreen));
    final after = await app.real(
      () => app.container.read(outsideBackupSettingsProvider.future),
    );
    expect(after.lastExportAt, isNull);
    expect(after.threshold, OutsideBackupThreshold.standard);
    await app.real(() async {
      await app.container.read(autoBackupRunnerProvider).pause();
    });
  });

  testWidgets('failed mandatory backup blocks deletion and offers retry', (
    tester,
  ) async {
    final h = BackupUiHarness(tester);
    final app = await open(
      tester,
      h,
      extra: [
        resetBackupProvider.overrideWithValue(
          () async => throw const FileSystemException('disk full'),
        ),
      ],
    );
    expect(find.textContaining('No se ha borrado nada'), findsOneWidget);
    expect(tester.widget<FilledButton>(key('reset-delete')).onPressed, isNull);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(app.schedule.schedule.entries, isNotEmpty);
    expect(h.files, isEmpty);
  });
  testWidgets(
    'post-database failure reaches first use with warning and original data copy',
    (tester) async {
      final h = BackupUiHarness(tester);
      final app = await open(tester, h);
      app.container
          .read(resetEverythingProvider)
          .cleanup
          .insert(
            0,
            ResetCleanup(
              ResetCleanupStep.calendar,
              () async => throw StateError('private'),
            ),
          );
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(
        find.text(
          'Algunos eventos del calendario del móvil no se han podido quitar.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('No se ha podido completar el borrado'),
        findsNothing,
      );
      expect(app.schedule.schedule.entries, isEmpty);
      final tools = await app.real(
        () => app.container.read(backupToolsProvider.future),
      );
      final copies = await app.real(tools.copies);
      expect(copies.every((c) => c.kind == BackupCopyKind.safety), isTrue);
      for (final c in copies) {
        final bytes = await app.real(() => tools.read(c));
        expect(const BackupCodec().decode(bytes).data.dayEntries, isNotEmpty);
      }
    },
  );

  testWidgets(
    'database failure keeps data, touches no system cleanup and stays on reset',
    (tester) async {
      final h = BackupUiHarness(tester);
      final scheduler = FakeAlarmScheduler();
      final app = await open(
        tester,
        h,
        extra: [alarmSchedulerProvider.overrideWithValue(scheduler)],
      );
      await app.real(
        () => app.database.customStatement(
          "CREATE TRIGGER fail_reset BEFORE DELETE ON day_entries BEGIN SELECT RAISE(ABORT, 'test'); END",
        ),
      );
      var cleanupCalls = 0;
      app.container
          .read(resetEverythingProvider)
          .cleanup
          .insert(
            0,
            ResetCleanup(ResetCleanupStep.calendar, () async {
              cleanupCalls++;
            }),
          );
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: key('reset-error'));
      expect(find.byType(ResetScreen), findsOneWidget);
      expect(
        find.textContaining('No se ha podido completar el borrado'),
        findsOneWidget,
      );
      expect(app.schedule.schedule.entries, isNotEmpty);
      expect(cleanupCalls, 0);
      expect(scheduler.cancelAllCalls, 0);
    },
  );

  testWidgets(
    'double tap starts once; deletion absorbs interaction and blocks back',
    (tester) async {
      final h = BackupUiHarness(tester);
      final app = await open(tester, h);
      final gate = Completer<void>();
      var calls = 0;
      app.container
          .read(resetEverythingProvider)
          .cleanup
          .insert(
            0,
            ResetCleanup(ResetCleanupStep.calendar, () async {
              calls++;
              await gate.future;
            }),
          );
      final press = tester.widget<FilledButton>(key('reset-delete')).onPressed!;
      press();
      press();
      await pumpIo(tester, until: find.byType(AlertDialog));
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.text('Borrando…'));
      expect(calls, 1);
      expect(
        tester.widget<AbsorbPointer>(key('reset-barrier')).absorbing,
        isTrue,
      );
      expect(
        tester.widget<FilledButton>(key('reset-delete')).onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(ResetScreen), findsOneWidget);
      gate.complete();
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(calls, 1);
    },
  );

  testWidgets('back is allowed while saving the initial copy', (tester) async {
    final h = BackupUiHarness(tester);
    final gate = Completer<BackupEntry>();
    final app = await AppUnderTest.pump(
      tester,
      size: const Size(390, 2200),
      overrides: [
        ...h.overrides,
        resetBackupProvider.overrideWithValue(() => gate.future),
      ],
    );
    await app.openSettings();
    await tester.ensureVisible(key('settings-reset'));
    await tester.tap(key('settings-reset'));
    await tester.pump();
    expect(find.text('Guardando la copia…'), findsOneWidget);
    expect(
      tester.widget<AbsorbPointer>(key('reset-barrier')).absorbing,
      isFalse,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ResetScreen), findsNothing);
    gate.complete(
      BackupEntry(
        id: 'unused.turnly',
        modifiedAt: DateTime(2026),
        sizeBytes: 1,
      ),
    );
    await pumpIo(tester);
  });

  testWidgets(
    'reset stops folder backup without deleting SAF documents; clears export caches and revokes link',
    (tester) async {
      final h = BackupUiHarness(tester);
      final folder = FakeFolderPlatform()
        ..addFile('existing.turnly')
        ..addFile('personal.txt');
      final stateFile = File('${h.root.path}/folder-state.json');
      final scheduling = FakeFolderScheduling();
      final api = _ResetShareApi();
      await tester.runAsync(() async {
        await FolderBackupStateStore(stateFile)
            .save(FolderBackupState(uri: folder.uri, name: folder.name));
        await Directory('${h.root.path}/ics-export').create();
        await File('${h.root.path}/ics-export/shifts.ics')
            .writeAsString('private');
        await File('${h.root.path}/cuadrante-2026.png').writeAsBytes([1]);
      });
      final app = await open(
        tester,
        h,
        extra: [
          folderBackupSupportedProvider.overrideWithValue(true),
          folderBackupPlatformProvider.overrideWithValue(folder),
          folderBackupSchedulerProvider.overrideWithValue(scheduling),
          folderBackupStateFileProvider.overrideWith((ref) async => stateFile),
          folderBackupRunLockProvider.overrideWithValue(
            const NoFolderRunLock(),
          ),
          shareLinkApiProvider.overrideWithValue(api),
        ],
      );
      final token = ShareToken.generate();
      await app.real(
        () => app.container
            .read(shareLinkRepositoryProvider)
            .saveNewLink(token, 'main'),
      );
      await app.real(
        () => app.container
            .read(shareLinkControllerProvider.notifier)
            .load(force: true),
      );
      api.beforeRevoke = () async {
        expect(
          await app.database.select(app.database.dayEntries).get(),
          isEmpty,
        );
      };
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(api.revoked, [token]);
      expect(folder.names, ['existing.turnly', 'personal.txt']);
      expect(folder.released, [folder.uri]);
      expect(scheduling.calls.last, isFalse);
      expect(
        (await app.real(() => FolderBackupStateStore(stateFile).load())).uri,
        isNull,
      );
      expect(
        await app.real(() => Directory('${h.root.path}/ics-export').exists()),
        isFalse,
      );
      expect(
        await app.real(
          () => File('${h.root.path}/cuadrante-2026.png').exists(),
        ),
        isFalse,
      );
    },
  );
  testWidgets('«Borrar todo» forgets the date of the last folder copy too', (
    tester,
  ) async {
    final h = BackupUiHarness(tester);
    final folder = FakeFolderPlatform();
    final stateFile = File('${h.root.path}/folder-state.json');
    final copyAt = DateTime.utc(2026, 10, 16, 20);
    await tester.runAsync(
      () => FolderBackupStateStore(stateFile).save(
        FolderBackupState(
          uri: folder.uri,
          name: folder.name,
          lastAttemptAt: copyAt,
          lastSuccessAt: copyAt,
          lastFileName: 'turnly-auto.turnly',
          lastFileId: 'doc-1',
        ),
      ),
    );
    final app = await open(
      tester,
      h,
      extra: [
        folderBackupSupportedProvider.overrideWithValue(true),
        folderBackupPlatformProvider.overrideWithValue(folder),
        folderBackupSchedulerProvider.overrideWithValue(FakeFolderScheduling()),
        folderBackupStateFileProvider.overrideWith((ref) async => stateFile),
        folderBackupRunLockProvider.overrideWithValue(const NoFolderRunLock()),
      ],
    );
    await app.real(
      () => OutsideBackupRepository(app.database).saveFolderCopy(copyAt),
    );
    await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
    await tester.tap(key('confirm-ok'));
    await pumpIo(tester, until: find.byType(OnboardingScreen));
    expect(
      (await app.real(() => FolderBackupStateStore(stateFile).load())).uri,
      isNull,
    );
    final after = await app.real(
      () => OutsideBackupRepository(app.database).load(),
    );
    expect(after.folderCopyAt, isNull);
    final inMemory = await app.real(
      () => app.container.read(outsideBackupSettingsProvider.future),
    );
    expect(inMemory.folderCopyAt, isNull);
    await app.real(() async {
      await app.container.read(autoBackupRunnerProvider).pause();
    });
  });

  testWidgets(
    'offline revocation is reported without secrets and does not block first use',
    (tester) async {
      final h = BackupUiHarness(tester);
      final api = _ResetShareApi()..offline = true;
      final reporter = RecordingCrashReporter();
      final app = await open(
        tester,
        h,
        extra: [
          shareLinkApiProvider.overrideWithValue(api),
          crashReporterProvider.overrideWithValue(reporter),
        ],
      );
      final token = ShareToken.generate();
      await app.real(
        () => app.container
            .read(shareLinkRepositoryProvider)
            .saveNewLink(token, 'main'),
      );
      await app.real(
        () => app.container
            .read(shareLinkControllerProvider.notifier)
            .load(force: true),
      );
      final before = reporter.errors.length;
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(api.revoked, [token]);
      expect(app.schedule.schedule.entries, isEmpty);
      expect(key('reset-cleanup-warning'), findsOneWidget);
      final errors = reporter.errors.skip(before).toList();
      expect(errors, isNotEmpty);
      expect(errors.every((e) => e is RedactedError), isTrue);
      expect(
        errors.map((e) => e.toString()).join(),
        isNot(contains(token.value)),
      );

      // The link can still be taken down: it is kept, marked for revocation,
      // until the worker confirms.
      final repository = app.container.read(shareLinkRepositoryProvider);
      final pending = await app.real(repository.load);
      expect(pending.token, token);
      expect(pending.revokePending, isTrue);

      // Back online, as on the next start or resume.
      api.offline = false;
      app.container.invalidate(shareLinkControllerProvider);
      final controller = app.container.read(
        shareLinkControllerProvider.notifier,
      );
      await app.real(() => controller.load(force: true));
      await app.real(controller.autoSync);
      expect(api.revoked, [token, token]);
      expect(api.published, 0);
      expect((await app.real(repository.load)).token, isNull);
    },
  );

  testWidgets('reset waits for the real schedule write queue before copying', (
    tester,
  ) async {
    final h = BackupUiHarness(tester);
    final app = await open(tester, h);
    // A missing prepared copy requires a fresh export after draining writes.
    final tools = await app.real(
      () => app.container.read(backupToolsProvider.future),
    );
    final prepared = await app.real(() => tools.preResetStore.latest());
    await app.real(() => tools.preResetStore.delete(prepared!));
    final gate = Completer<void>();
    final reached = Completer<void>();
    final schedule = app.container.read(scheduleControllerProvider.notifier);
    final queued = schedule.runExclusive(() async {
      reached.complete();
      await gate.future;
      await app.database.customStatement(
        "UPDATE day_entries SET note = 'queued before reset'",
      );
    });
    await pumpIo(tester);
    expect(reached.isCompleted, isTrue);
    await tester.tap(key('reset-delete'));
    await tester.pump();
    expect(find.byType(AlertDialog), findsNothing);
    expect(h.filesStartingWith('pre-reset-'), isEmpty);
    gate.complete();
    await pumpIo(tester, until: find.byType(AlertDialog));
    await queued;
    final latest = await app.real(() => tools.preResetStore.latest());
    final bytes = await app.real(() => tools.preResetStore.read(latest!));
    expect(
      const BackupCodec()
          .decode(bytes)
          .data
          .dayEntries
          .every((e) => e.note == 'queued before reset'),
      isTrue,
    );
    await tester.tap(key('confirm-cancel'));
    await pumpIo(tester);
    expect(app.schedule.schedule.entries, isNotEmpty);
  });
  testWidgets(
    'a silently retained file is reported while other cleanup finishes',
    (tester) async {
      final h = BackupUiHarness(tester);
      final background = _UnsweptBackground(
        Directory('${h.root.path}/background'),
      );
      await tester.runAsync(() async {
        await background.root.create();
        await File('${background.root.path}/photo.png').writeAsBytes([1]);
      });
      final reporter = RecordingCrashReporter();
      final app = await open(
        tester,
        h,
        backgroundStore: background,
        extra: [crashReporterProvider.overrideWithValue(reporter)],
      );
      await tapIo(tester, key('reset-delete'), until: find.byType(AlertDialog));
      await tester.tap(key('confirm-ok'));
      await pumpIo(tester, until: find.byType(OnboardingScreen));
      expect(key('reset-cleanup-warning'), findsOneWidget);
      expect(app.schedule.schedule.entries, isEmpty);
      expect(
        reporter.errors.whereType<RedactedError>().map((e) => e.type),
        contains('StateError'),
      );
    },
  );
}

class _BrokenOrigins implements ExportOrigins {
  @override
  Future<Set<String>> all() async => throw StateError('unreadable');
  @override
  Future<String?> of(String calendarId) async => null;
}

class _BrokenSyncRepository extends CalendarSyncRepository {
  _BrokenSyncRepository(super.db);
  @override
  Future<CalendarSyncSettings> load() async => throw StateError('unreadable');
}

class _ResetShareApi implements ShareLinkApi {
  final revoked = <ShareToken>[];
  Future<void> Function()? beforeRevoke;
  bool offline = false;
  int published = 0;
  @override
  Uri feedUrl(ShareToken token) => Uri.parse('https://example.invalid/feed');
  @override
  Future<void> publish(ShareToken token, String ics) async => published++;
  @override
  Future<void> revoke(ShareToken token) async {
    await beforeRevoke?.call();
    revoked.add(token);
    if (offline) throw const ShareLinkException(ShareLinkFailure.network);
  }
}

class _UnsweptBackground extends CalendarBackgroundStore {
  _UnsweptBackground(super.root);
  @override
  Future<void> sweep(String? keep) async {}
}
