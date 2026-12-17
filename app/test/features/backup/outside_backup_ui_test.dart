import 'dart:async';
import 'dart:io';

import 'package:cuadrante/core/bootstrap/bootstrap.dart' show initializeLocale;
import 'package:cuadrante/core/database/app_database.dart';
import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/features/alarms/data/alarm_foreground_relay.dart';
import 'package:cuadrante/features/backup/application/auto_backup_runner.dart';
import 'package:cuadrante/features/backup/application/backup_providers.dart';
import 'package:cuadrante/features/backup/application/folder_backup_engine.dart';
import 'package:cuadrante/features/backup/application/folder_backup_providers.dart';
import 'package:cuadrante/features/backup/application/outside_backup_providers.dart';
import 'package:cuadrante/features/backup/data/folder_backup_state_store.dart';
import 'package:cuadrante/features/backup/data/outside_backup_repository.dart';
import 'package:cuadrante/features/backup/data/platform_backup_channel.dart'
    show BackupSaveOutcome;
import 'package:cuadrante/features/backup/domain/folder_backup.dart';
import 'package:cuadrante/features/backup/domain/outside_backup.dart';
import 'package:cuadrante/features/calendar/application/paint_controller.dart';
import 'package:cuadrante/features/calendars/data/calendars_repository.dart';
import 'package:cuadrante/features/review/data/review_repository.dart';
import 'package:cuadrante/features/review/domain/review_policy.dart';
import 'package:cuadrante/features/schedule/domain/civil_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/app_harness.dart';
import '../../support/real_font.dart';
import '../../support/test_storage.dart';
import 'backup_ui_support.dart';
import 'folder_backup_support.dart';

// M2: the card at the top of the month, the fixed line in Ajustes and in
// Copia de seguridad, and the threshold. «Now» is `harnessNow` (19 October
// 2026, 12:00).

Finder _key(String k) => find.byKey(ValueKey(k));

const _line40 = 'Última copia fuera del móvil: hace 40 días';
const _none = 'Aún no has guardado ninguna copia fuera del móvil';

/// 40 days before the harness' «now».
final DateTime _fortyAgo = DateTime(2026, 9, 9, 22);

Future<void> _pumpUntilGone(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 150; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isEmpty) return;
  }
  fail('Still there: $finder');
}

/// Pumps (with real time for the database and files) until [done].
Future<void> _settle(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (done()) return;
  }
  fail('Never happened');
}

void main() {
  setUpAll(() async {
    await initializeLocale();
    // The test font is twice as wide as a real one: the layout at x2 text
    // only says something with Roboto.
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });

  /// The month, with what the notice remembers set up first.
  Future<({AppUnderTest app, BackupUiHarness h})> pumpMonth(
    WidgetTester tester, {
    DateTime? lastExport,
    OutsideBackupThreshold? threshold,
    CivilDate? firstLaunch,
    DateTime? snoozedUntil,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<Override> extra = const [],
    BackupUiHarness? harness,
    DateTime Function()? clock,
    Future<void> Function(AppDatabase db)? prepareMore,
  }) async {
    final h = harness ?? BackupUiHarness(tester);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    final app = await AppUnderTest.pump(
      tester,
      size: size,
      clock: clock,
      overrides: [...h.overrides, ...extra],
      prepare: (db) async {
        await prepareMore?.call(db);
        final repository = OutsideBackupRepository(db);
        if (lastExport != null) await repository.saveLastExport(lastExport);
        if (threshold != null) await repository.saveThreshold(threshold);
        if (snoozedUntil != null) {
          await repository.saveSnoozedUntil(snoozedUntil);
        }
        if (firstLaunch != null) {
          await ReviewRepository(db)
              .save(ReviewState(firstLaunch: firstLaunch));
        }
      },
    );
    await pumpIo(tester);
    return (app: app, h: h);
  }

  Future<OutsideBackupSettings> stored(AppUnderTest app) =>
      app.real(() => OutsideBackupRepository(app.database).load());

  group('the card at the top of the month', () {
    testWidgets('shows when the last copy is older than the threshold', (
      tester,
    ) async {
      await pumpMonth(tester, lastExport: _fortyAgo);
      expect(_key('backup-reminder-card'), findsOneWidget);
      expect(
        tester.widget<Text>(_key('backup-reminder-text')).data,
        '$_line40.',
      );
      expect(find.text('Guardar copia'), findsOneWidget);
      expect(find.text('Ahora no'), findsOneWidget);
    });

    testWidgets('slides in when it is decided after the month is up', (
      tester,
    ) async {
      final app = await pumpMonth(
        tester,
        lastExport: DateTime(2026, 10, 9, 22),
      );
      expect(_key('backup-reminder-card'), findsNothing);
      final grid = find.byKey(const ValueKey('day-2026-10-19'));
      final before = tester.getTopLeft(grid).dy;

      // The folder, the copies and the data were read late: the answer says
      // that the last copy is old, with the month already on screen.
      await app.app.real(
        () =>
            OutsideBackupRepository(app.app.database).saveLastExport(_fortyAgo),
      );
      app.app.container.invalidate(outsideBackupSettingsProvider);
      await pumpIo(tester, until: _key('backup-reminder-card'));
      // The card is in, but the days have not jumped to their place: they
      // are on their way (one frame later they still moved less than the
      // card is tall).
      final cardHeight = tester.getSize(_key('backup-reminder-card')).height;
      await tester.pump(const Duration(milliseconds: 16));
      final midway = tester.getTopLeft(grid).dy - before;
      expect(midway, lessThan(cardHeight));
      await tester.pumpAndSettle();
      final moved = tester.getTopLeft(grid).dy - before;
      expect(moved, greaterThan(midway));
      expect(moved, closeTo(cardHeight, 1));
    });

    testWidgets('does not show with a recent copy', (tester) async {
      await pumpMonth(tester, lastExport: DateTime(2026, 10, 9, 22));
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('does not show at exactly the threshold', (tester) async {
      await pumpMonth(tester, lastExport: DateTime(2026, 9, 19, 22));
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('14 days reminds sooner, 60 days later', (tester) async {
      await pumpMonth(
        tester,
        lastExport: DateTime(2026, 9, 29, 22),
        threshold: OutsideBackupThreshold.days14,
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
      expect(
        tester.widget<Text>(_key('backup-reminder-text')).data,
        'Última copia fuera del móvil: hace 20 días.',
      );
    });

    testWidgets('60 days: a copy of 40 days is not old yet', (tester) async {
      await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        threshold: OutsideBackupThreshold.days60,
      );
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('«Nunca» switches the card off', (tester) async {
      await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        threshold: OutsideBackupThreshold.never,
      );
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('with no copy it shows once the app is old enough', (
      tester,
    ) async {
      await pumpMonth(tester, firstLaunch: const CivilDate(2026, 9, 1));
      expect(_key('backup-reminder-card'), findsOneWidget);
      expect(tester.widget<Text>(_key('backup-reminder-text')).data, '$_none.');
    });

    testWidgets('a new install is not reminded', (tester) async {
      await pumpMonth(tester, firstLaunch: const CivilDate(2026, 10, 10));
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('«Ahora no» hides it and keeps it away for 7 days', (
      tester,
    ) async {
      final (:app, :h) = await pumpMonth(tester, lastExport: _fortyAgo);
      await tester.tap(_key('backup-reminder-not-now'));
      await _pumpUntilGone(tester, _key('backup-reminder-card'));
      final settings = await stored(app);
      expect(
        settings.snoozedUntil!.isAtSameMomentAs(
          harnessNow.add(const Duration(days: 7)),
        ),
        isTrue,
      );
      // Nothing was exported, and the date of the last copy did not move.
      expect(h.shared, isEmpty);
      expect(settings.lastExportAt!.isAtSameMomentAs(_fortyAgo), isTrue);
    });

    testWidgets('«Ahora no» with seconds on the clock hides it at once', (
      tester,
    ) async {
      final tapped = DateTime(2026, 10, 19, 12, 0, 30);
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        clock: () => tapped,
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
      await tester.tap(_key('backup-reminder-not-now'));
      await _pumpUntilGone(tester, _key('backup-reminder-card'));
      final until = (await stored(app)).snoozedUntil!;
      expect(
        until.isAtSameMomentAs(
          DateTime(2026, 10, 19, 12).add(const Duration(days: 7)),
        ),
        isTrue,
        reason: 'the minute, 168 hours later (the clocks change in between)',
      );
    });

    testWidgets('a snooze that is still running keeps it hidden', (
      tester,
    ) async {
      await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        snoozedUntil: harnessNow.add(const Duration(days: 3)),
      );
      expect(_key('backup-reminder-card'), findsNothing);
    });

    testWidgets('a snooze that ended lets it back', (tester) async {
      await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        snoozedUntil: harnessNow.subtract(const Duration(hours: 1)),
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
    });

    testWidgets('«Guardar copia» exports the file and the card goes', (
      tester,
    ) async {
      final (:app, :h) = await pumpMonth(tester, lastExport: _fortyAgo);
      await tester.tap(_key('backup-reminder-save'));
      await _pumpUntilGone(tester, _key('backup-reminder-card'));
      expect(h.shared, hasLength(1));
      expect(h.shared.single.fileName, endsWith('.turnly'));
      final settings = await stored(app);
      expect(settings.lastExportAt!.isAtSameMomentAs(harnessNow), isTrue);
      expect(settings.snoozedUntil, isNull);
    });

    testWidgets('a share sheet that was closed is not a copy', (tester) async {
      final h = BackupUiHarness(tester)..shareOutcome = ShareOutcome.dismissed;
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        harness: h,
      );
      await tester.tap(_key('backup-reminder-save'));
      await pumpIo(tester);
      expect(_key('backup-reminder-card'), findsOneWidget);
      final settings = await stored(app);
      expect(settings.lastExportAt!.isAtSameMomentAs(_fortyAgo), isTrue);
    });

    testWidgets(
      'a platform that cannot say is not a copy either, but the card rests',
      (tester) async {
        final h = BackupUiHarness(tester)..shareOutcome = ShareOutcome.unknown;
        final (:app, h: _) = await pumpMonth(
          tester,
          lastExport: _fortyAgo,
          harness: h,
        );
        await tester.tap(_key('backup-reminder-save'));
        await _pumpUntilGone(tester, _key('backup-reminder-card'));
        final settings = await stored(app);
        // The line keeps telling the truth...
        expect(settings.lastExportAt!.isAtSameMomentAs(_fortyAgo), isTrue);
        // ...and the card does not come back at once.
        expect(settings.snoozedUntil, isNotNull);
      },
    );

    testWidgets('an export that fails says so and the card stays', (
      tester,
    ) async {
      final h = BackupUiHarness(tester)
        ..shareImpl = (bytes, name) async =>
            throw const FileSystemException('nope');
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        harness: h,
      );
      await tester.tap(_key('backup-reminder-save'));
      await pumpIo(
        tester,
        until: find.text('No se ha podido exportar el archivo.'),
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
      expect(
        (await stored(app)).lastExportAt!.isAtSameMomentAs(_fortyAgo),
        isTrue,
      );
    });

    testWidgets('at x2 text the two actions stack and both stay visible', (
      tester,
    ) async {
      const size = Size(360, 740);
      await pumpMonth(tester, lastExport: _fortyAgo, textScale: 2, size: size);
      expect(tester.takeException(), isNull);
      final card = tester.getRect(_key('backup-reminder-card'));
      expect(
        card.height,
        lessThan(size.height * 0.5),
        reason: 'the card must not cover half the month',
      );
      // «Ahora no» is a text button with its words, not an icon: no X.
      expect(find.text('Ahora no'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsNothing);
      expect(tester.widget(_key('backup-reminder-not-now')), isA<TextButton>());
      final save = tester.getRect(_key('backup-reminder-save'));
      final notNow = tester.getRect(_key('backup-reminder-not-now'));
      // One above the other, each one on its own line.
      expect(save.bottom, lessThanOrEqualTo(notNow.top));
      for (final entry in {'save': save, 'not-now': notNow}.entries) {
        expect(entry.value.height, greaterThanOrEqualTo(48), reason: entry.key);
        expect(
          entry.value.bottom,
          lessThanOrEqualTo(size.height),
          reason: entry.key,
        );
      }
      await tester.tap(_key('backup-reminder-not-now'));
      await _pumpUntilGone(tester, _key('backup-reminder-card'));
      expect(tester.takeException(), isNull);
    });

    for (final scale in [1.0, 1.3, 1.31, 3.0]) {
      testWidgets('fits 320 dp wide at text x$scale', (tester) async {
        await pumpMonth(
          tester,
          lastExport: _fortyAgo,
          textScale: scale,
          size: const Size(320, 568),
        );
        expect(tester.takeException(), isNull);
        final card = tester.getRect(_key('backup-reminder-card'));
        expect(card.width, lessThanOrEqualTo(320));
        for (final k in ['backup-reminder-not-now', 'backup-reminder-save']) {
          final rect = tester.getRect(_key(k));
          expect(rect.left, greaterThanOrEqualTo(card.left), reason: k);
          expect(rect.right, lessThanOrEqualTo(card.right), reason: k);
        }
      });
    }

    testWidgets('screen readers get the sentence and both buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpMonth(tester, lastExport: _fortyAgo);
      expect(find.bySemanticsLabel('$_line40.'), findsOneWidget);
      expect(find.bySemanticsLabel('Guardar copia'), findsOneWidget);
      expect(find.bySemanticsLabel('Ahora no'), findsOneWidget);
      handle.dispose();
    });
  });

  group('it follows the clock', () {
    final card = _key('backup-reminder-card');

    testWidgets('a day going by brings the card without restarting', (
      tester,
    ) async {
      var now = harnessNow;
      await pumpMonth(
        tester,
        lastExport: DateTime(2026, 9, 19, 22),
        clock: () => now,
      );
      expect(card, findsNothing, reason: '30 days exactly: not older yet');
      now = DateTime(2026, 10, 20, 12);
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(card, findsOneWidget);
      expect(
        tester.widget<Text>(_key('backup-reminder-text')).data,
        'Última copia fuera del móvil: hace 31 días.',
      );
    });

    testWidgets('the end of «Ahora no» brings it back', (tester) async {
      var now = harnessNow;
      await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        snoozedUntil: harnessNow.add(const Duration(minutes: 5)),
        clock: () => now,
      );
      expect(card, findsNothing);
      now = harnessNow.add(const Duration(minutes: 6));
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(card, findsOneWidget);
    });

    testWidgets('coming back to the app reads the day again', (tester) async {
      var now = harnessNow;
      await pumpMonth(
        tester,
        lastExport: DateTime(2026, 9, 19, 22),
        clock: () => now,
      );
      expect(card, findsNothing);
      // The phone slept through the night: no minute timer fired in between.
      now = DateTime(2026, 10, 21, 8);
      final binding = tester.binding;
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
      await tester.pump();
      expect(card, findsOneWidget);
    });

    testWidgets('the line in Ajustes counts the new day too', (tester) async {
      var now = harnessNow;
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        clock: () => now,
      );
      await app.openSettings();
      await pumpIo(tester, until: find.text(_line40));
      now = harnessNow.add(const Duration(days: 1));
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(
        find.text('Última copia fuera del móvil: hace 41 días'),
        findsOneWidget,
      );
    });
  });

  group('what counts as data', () {
    testWidgets('data in another calendar is still data', (tester) async {
      // The active calendar is a new, empty one; «main» keeps its rotation.
      await pumpMonth(
        tester,
        firstLaunch: const CivilDate(2026, 9, 1),
        prepareMore: (db) async {
          final calendars = CalendarsRepository(db);
          final empty = await calendars.create(
            name: 'Vacío',
            colorValue: 0xFF30A46C,
          );
          await calendars.setActive(empty.id);
        },
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
    });

    testWidgets(
      'deleting the only calendar with data takes the reminder away',
      (tester) async {
        late String archived;
        final (:app, h: _) = await pumpMonth(
          tester,
          firstLaunch: const CivilDate(2026, 9, 1),
          prepareMore: (db) async {
            await db.customStatement('DELETE FROM day_entries');
            await db.customStatement('DELETE FROM pattern_runs');
            final calendars = CalendarsRepository(db);
            // The only data lives in an archived calendar; the one on screen is
            // new and empty.
            archived = await addSecondCalendar(db, name: 'Archivado');
            await calendars.archive(archived);
            final empty = await calendars.create(
              name: 'Vacío',
              colorValue: 0xFF30A46C,
            );
            await calendars.setActive(empty.id);
          },
        );
        expect(_key('backup-reminder-card'), findsOneWidget);
        await app.real(
          () => CalendarsRepository(app.database).deleteArchived(archived),
        );
        await _pumpUntilGone(tester, _key('backup-reminder-card'));
      },
    );

    testWidgets('a phone with nothing in any calendar is not reminded', (
      tester,
    ) async {
      await pumpMonth(
        tester,
        firstLaunch: const CivilDate(2026, 9, 1),
        prepareMore: (db) async {
          await db.customStatement('DELETE FROM day_entries');
          await db.customStatement('DELETE FROM pattern_runs');
        },
      );
      expect(_key('backup-reminder-card'), findsNothing);
    });
  });

  group('writes of the notice', () {
    testWidgets('quick writes one after another do not undo each other', (
      tester,
    ) async {
      final (:app, h: _) = await pumpMonth(tester);
      final settings = app.container.read(
        outsideBackupSettingsProvider.notifier,
      );
      await app.real(
        () => Future.wait([
          settings.recordExport(_fortyAgo),
          settings.setThreshold(OutsideBackupThreshold.days60),
          settings.snooze(),
        ]),
      );
      final saved = await stored(app);
      expect(saved.lastExportAt!.isAtSameMomentAs(_fortyAgo), isTrue);
      expect(saved.threshold, OutsideBackupThreshold.days60);
      expect(saved.snoozedUntil, isNotNull);
      final inMemory = app.container.read(outsideBackupSettingsProvider).value!;
      expect(inMemory.lastExportAt!.isAtSameMomentAs(_fortyAgo), isTrue);
      expect(inMemory.threshold, OutsideBackupThreshold.days60);
      expect(inMemory.snoozedUntil, isNotNull);
    });
  });

  group('the card in the month of two panes', () {
    testWidgets('shows beside the month and goes while painting', (
      tester,
    ) async {
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        size: const Size(1280, 1000),
      );
      expect(_key('backup-reminder-card'), findsOneWidget);
      app.container.read(paintControllerProvider.notifier).enter();
      await tester.pump();
      await tester.pump();
      expect(_key('backup-reminder-card'), findsNothing);
      app.container.read(paintControllerProvider.notifier).exit();
      await tester.pump();
      await tester.pump();
      expect(_key('backup-reminder-card'), findsOneWidget);
    });
  });

  group('the fixed line in Ajustes', () {
    Future<void> openSettings(WidgetTester tester, AppUnderTest app) async {
      await app.openSettings();
      await pumpIo(tester);
    }

    testWidgets('says how old the last copy outside the phone is', (
      tester,
    ) async {
      final (:app, h: _) = await pumpMonth(tester, lastExport: _fortyAgo);
      await openSettings(tester, app);
      await pumpIo(tester, until: find.text(_line40));
      expect(
        find.descendant(
          of: _key('settings-backup'),
          matching: find.text(_line40),
        ),
        findsOneWidget,
      );
    });

    testWidgets('says «hoy»', (tester) async {
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: DateTime(2026, 10, 19, 8),
      );
      await openSettings(tester, app);
      await pumpIo(
        tester,
        until: find.text('Última copia fuera del móvil: hoy'),
      );
    });

    testWidgets('«ayer»', (tester) async {
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: DateTime(2026, 10, 18, 23),
      );
      await openSettings(tester, app);
      await pumpIo(
        tester,
        until: find.text('Última copia fuera del móvil: ayer'),
      );
    });

    testWidgets('without any copy on a phone with nothing saved', (
      tester,
    ) async {
      final (:app, h: _) = await pumpMonth(tester);
      await openSettings(tester, app);
      await pumpIo(tester, until: find.text(_none));
      expect(find.text('Todavía no hay ninguna copia'), findsNothing);
    });

    testWidgets('a copy on the phone, none outside', (tester) async {
      final (:app, h: _) = await pumpMonth(tester);
      await openSettings(tester, app);
      await pumpIo(tester, until: find.text(_none));
      await tapIo(
        tester,
        _key('settings-backup'),
        until: _key('backup-status'),
      );
      await tapIo(
        tester,
        _key('backup-now'),
        until: find.text('Hoy a las 12:00'),
      );
      await app.back();
      await pumpIo(tester, until: find.text(_none));
      expect(
        find.descendant(
          of: _key('settings-backup'),
          matching: find.text(_none),
        ),
        findsOneWidget,
      );
    });

    testWidgets('keeps showing with the reminder off', (tester) async {
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        threshold: OutsideBackupThreshold.never,
      );
      expect(_key('backup-reminder-card'), findsNothing);
      await openSettings(tester, app);
      await pumpIo(tester, until: find.text(_line40));
    });

    testWidgets('a failed automatic copy is a notice of its own', (
      tester,
    ) async {
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        size: const Size(390, 3600),
      );
      await openSettings(tester, app);
      app.container
          .read(autoBackupStatusProvider.notifier)
          .publish(
            AutoBackupStatus(
              lastFailureAt: harnessNow,
              lastError: StateError('x'),
            ),
          );
      await pumpIo(tester, until: _key('settings-backup-failing'));
      expect(
        find.descendant(
          of: _key('settings-backup'),
          matching: find.text(_line40),
        ),
        findsOneWidget,
        reason: 'the failure does not take the place of the line',
      );
      expect(
        find.descendant(
          of: _key('settings-backup-failing'),
          matching: find.text('La última copia automática ha fallado'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Copia de seguridad', () {
    testWidgets('shows the line above «Guardar una copia fuera de Turnly»', (
      tester,
    ) async {
      final h = BackupUiHarness(tester);
      await h.open(
        prepare: (db) => OutsideBackupRepository(db).saveLastExport(_fortyAgo),
      );
      await pumpIo(tester, until: _key('backup-outside-line'));
      expect(textOf(tester, _key('backup-outside-line')), _line40);
      expect(
        tester.getTopLeft(_key('backup-outside-line')).dy,
        lessThan(tester.getTopLeft(_key('backup-export')).dy),
      );
    });

    testWidgets('«Recuperar una copia» shows the line too', (tester) async {
      final (:app, h: _) = await pumpMonth(tester, lastExport: _fortyAgo);
      app.container.read(routerProvider).go(AppRoutes.settingsBackupRecover);
      await pumpIo(tester, until: _key('backup-outside-line'));
      expect(tester.widget<Text>(_key('backup-outside-line')).data, _line40);
    });

    testWidgets('says there is none', (tester) async {
      final h = BackupUiHarness(tester);
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      expect(textOf(tester, _key('backup-outside-line')), _none);
    });

    testWidgets('a copy exported from here updates it at once', (tester) async {
      final h = BackupUiHarness(tester);
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      await tapIo(tester, _key('backup-export'));
      await pumpIo(
        tester,
        until: find.text('Última copia fuera del móvil: hoy'),
      );
      expect(h.shared, hasLength(1));
    });

    testWidgets('a closed share sheet leaves it as it was', (tester) async {
      final h = BackupUiHarness(tester)..shareOutcome = ShareOutcome.dismissed;
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      await tapIo(tester, _key('backup-export'));
      expect(textOf(tester, _key('backup-outside-line')), _none);
    });

    testWidgets('«Guardar en el móvil» counts when it was saved', (
      tester,
    ) async {
      final h = BackupUiHarness(tester);
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      await tapIo(
        tester,
        _key('backup-save'),
        until: find.text('Última copia fuera del móvil: hoy'),
      );
      expect(h.saved, hasLength(1));
    });

    testWidgets('«Guardar en el móvil» closed does not count', (tester) async {
      final h = BackupUiHarness(tester)
        ..saveOutcome = BackupSaveOutcome.cancelled;
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      await tapIo(tester, _key('backup-save'));
      expect(textOf(tester, _key('backup-outside-line')), _none);
    });

    testWidgets('«Hacer copia ahora» is a copy on the phone: not counted', (
      tester,
    ) async {
      final h = BackupUiHarness(tester);
      await h.open();
      await pumpIo(tester, until: _key('backup-outside-line'));
      await tapIo(
        tester,
        _key('backup-now'),
        until: find.text('Hoy a las 12:00'),
      );
      expect(textOf(tester, _key('backup-outside-line')), _none);
    });

    testWidgets('the threshold is 30 days, and can be changed', (tester) async {
      final h = BackupUiHarness(tester);
      final app = await h.open();
      await pumpIo(tester, until: _key('backup-reminder-row'));
      expect(
        find.descendant(
          of: _key('backup-reminder-row'),
          matching: find.text('30 días'),
        ),
        findsOneWidget,
      );
      for (final option in ['14 días', '60 días', 'Nunca', '30 días']) {
        await tapIo(tester, _key('backup-reminder-row'));
        await pumpIo(tester, until: find.text('Nunca'));
        // The sheet lists the four options.
        for (final label in ['14 días', '30 días', '60 días', 'Nunca']) {
          expect(find.text(label), findsWidgets);
        }
        await tester.tap(find.text(option).last);
        await pumpIo(tester);
        final threshold = (await stored(app)).threshold;
        expect(threshold, switch (option) {
          '14 días' => OutsideBackupThreshold.days14,
          '60 días' => OutsideBackupThreshold.days60,
          'Nunca' => OutsideBackupThreshold.never,
          _ => OutsideBackupThreshold.days30,
        });
        expect(
          find.descendant(
            of: _key('backup-reminder-row'),
            matching: find.text(option),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('iOS: the help does not name the folder', (tester) async {
      final h = BackupUiHarness(tester);
      await h.open(
        extraOverrides: [
          folderBackupSupportedProvider.overrideWithValue(false),
        ],
      );
      await pumpIo(tester, until: _key('backup-reminder-row'));
      final help = find.descendant(
        of: _key('backup-reminder-row'),
        matching: find.textContaining('guardaste un archivo'),
      );
      expect(help, findsOneWidget);
      expect(
        find.descendant(
          of: _key('backup-reminder-row'),
          matching: find.textContaining('carpeta'),
        ),
        findsNothing,
      );
    });
  });

  group('the automatic folder copy (Android) counts too', () {
    late FakeFolderPlatform folder;
    late File stateFile;

    setUp(() {
      folder = FakeFolderPlatform();
      stateFile = File(
        p.join(makeTempDir('outside-folder').path, folderBackupStateFileName),
      );
    });

    List<Override> overrides({Future<File>? stateFileFuture}) => [
      folderBackupSupportedProvider.overrideWithValue(true),
      folderBackupPlatformProvider.overrideWithValue(folder),
      folderBackupSchedulerProvider.overrideWithValue(FakeFolderScheduling()),
      folderBackupStateFileProvider.overrideWith(
        (ref) => stateFileFuture ?? Future.value(stateFile),
      ),
      folderBackupRunLockProvider.overrideWithValue(const NoFolderRunLock()),
      folderBackupRelayProvider.overrideWithValue(
        AlarmForegroundRelay(portName: 'test/outside-folder'),
      ),
    ];

    Future<void> saveState(WidgetTester tester, DateTime at) => tester.runAsync(
      () => FolderBackupStateStore(stateFile).save(
        FolderBackupState(
          uri: 'content://tree/turnly',
          name: 'Turnly',
          lastAttemptAt: at,
          lastSuccessAt: at,
          lastFileName: 'turnly-auto.turnly',
          lastFileId: 'doc-1',
        ),
      ),
    );

    testWidgets('a recent folder copy beats an old exported file', (
      tester,
    ) async {
      await saveState(tester, DateTime.utc(2026, 10, 16, 20));
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        extra: overrides(),
      );
      await pumpIo(tester);
      expect(_key('backup-reminder-card'), findsNothing);
      await app.openSettings();
      await pumpIo(
        tester,
        until: find.text('Última copia fuera del móvil: hace 3 días'),
      );
    });

    testWidgets(
      'an old folder copy and an old file: the card shows the newer',
      (tester) async {
        await saveState(tester, DateTime.utc(2026, 9, 14, 20));
        await pumpMonth(tester, lastExport: _fortyAgo, extra: overrides());
        await pumpIo(tester, until: _key('backup-reminder-card'));
        // The folder copy (35 days) is newer than the file (40 days).
        expect(
          tester.widget<Text>(_key('backup-reminder-text')).data,
          'Última copia fuera del móvil: hace 35 días.',
        );
      },
    );

    testWidgets('disconnecting the folder keeps the date of its last copy', (
      tester,
    ) async {
      await saveState(tester, DateTime.utc(2026, 10, 16, 20));
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        extra: overrides(),
      );
      await pumpIo(tester);
      expect(_key('backup-reminder-card'), findsNothing);
      // The way the screen does it: in fake time, while the test pumps.
      unawaited(
        app.container.read(folderBackupControllerProvider.notifier).stop(),
      );
      for (var i = 0; i < 200; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
        final view = app.container.read(folderBackupControllerProvider).value;
        if (view != null && view.state.uri == null) break;
      }
      await pumpIo(tester);
      final kept = (await stored(app)).folderCopyAt;
      expect(kept, isNotNull);
      expect(kept!.isAtSameMomentAs(DateTime.utc(2026, 10, 16, 20)), isTrue);
      // The folder state is gone, the copies in the folder are not.
      expect(
        app.container.read(folderBackupControllerProvider).value!.state.uri,
        isNull,
      );
      expect(_key('backup-reminder-card'), findsNothing);
      await app.openSettings();
      await pumpIo(
        tester,
        until: find.text('Última copia fuera del móvil: hace 3 días'),
      );
    });

    testWidgets('a copy that ends while stop() waits is the date kept', (
      tester,
    ) async {
      await saveState(tester, DateTime.utc(2026, 10, 16, 20));
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        extra: overrides(),
      );
      await pumpIo(tester);
      final engine = await app.real(
        () => app.container.read(folderBackupEngineProvider.future),
      );
      final newer = DateTime.utc(2026, 10, 18, 20);
      final gate = Completer<void>();
      var holding = true;
      // A copy that holds the lock and finishes (a newer state) meanwhile.
      unawaited(
        engine.locked(() async {
          await gate.future;
          await FolderBackupStateStore(stateFile).save(
            FolderBackupState(
              uri: 'content://tree/turnly',
              name: 'Turnly',
              lastAttemptAt: newer,
              lastSuccessAt: newer,
              lastFileName: 'turnly-auto.turnly',
              lastFileId: 'doc-2',
            ),
          );
          holding = false;
        }),
      );
      unawaited(
        app.container.read(folderBackupControllerProvider.notifier).stop(),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(holding, isTrue, reason: 'stop() waits for the lock');
      gate.complete();
      await _settle(tester, () {
        final view = app.container.read(folderBackupControllerProvider).value;
        return !holding && view != null && view.state.uri == null;
      });
      final kept = (await stored(app)).folderCopyAt;
      expect(kept, isNotNull);
      expect(kept!.isAtSameMomentAs(newer), isTrue);
    });

    testWidgets('while the folder is being read nothing is said yet', (
      tester,
    ) async {
      final never = Completer<File>();
      final (:app, h: _) = await pumpMonth(
        tester,
        lastExport: _fortyAgo,
        extra: overrides(stateFileFuture: never.future),
      );
      await pumpIo(tester);
      expect(_key('backup-reminder-card'), findsNothing);
      await app.openSettings();
      await pumpIo(tester);
      expect(find.textContaining('Última copia fuera del móvil'), findsNothing);
      expect(find.text(_none), findsNothing);
    });
  });
}
