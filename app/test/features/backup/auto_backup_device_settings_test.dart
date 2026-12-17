import 'dart:io';

import 'package:cuadrante/core/database/app_database.dart';
import 'package:cuadrante/core/providers.dart';
import 'package:cuadrante/features/backup/application/backup_providers.dart';
import 'package:cuadrante/features/backup/application/backup_service.dart';
import 'package:cuadrante/features/backup/application/backup_settings_changes.dart';
import 'package:cuadrante/features/backup/data/outside_backup_repository.dart';
import 'package:cuadrante/features/backup/domain/auto_backup_policy.dart';
import 'package:cuadrante/features/onboarding/application/onboarding_providers.dart';
import 'package:cuadrante/features/onboarding/data/onboarding_repository.dart';
import 'package:cuadrante/features/settings/domain/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_storage.dart';

Future<void> _put(AppDatabase db, String key, String value) => db
    .into(db.settings)
    .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BackupSettingsChanges', () {
    test('device-only rows are not a change; the others are', () async {
      final storage = await TestStorage.open(
        now: DateTime(2026, 12, 1, 12),
        demo: false,
      );
      addTearDown(storage.close);
      final changes = BackupSettingsChanges(storage.database);
      expect(await changes.check(), isFalse);

      await OutsideBackupRepository(storage.database)
          .saveLastExport(DateTime.utc(2026, 12, 1, 12));
      expect(await changes.check(), isFalse);
      await _put(storage.database, PreferenceKeys.language, '"eu"');
      expect(await changes.check(), isFalse);

      await _put(storage.database, PreferenceKeys.currency, '"USD"');
      expect(await changes.check(), isTrue);
      expect(await changes.check(), isFalse);
      // Writing the same value again is not a change either.
      await _put(storage.database, PreferenceKeys.currency, '"USD"');
      expect(await changes.check(), isFalse);
    });
  });

  test(
    'saving a file outside the phone does not ask for another copy',
    () async {
      final now = DateTime(2026, 12, 1, 12);
      final storage = await TestStorage.open(now: now, demo: false);
      addTearDown(storage.close);
      final directory = makeTempDir('backup-device-settings');
      final container = ProviderContainer(
        overrides: [
          ...storage.overrides,
          clockProvider.overrideWithValue(() => now),
          initialOnboardingProvider.overrideWithValue(
            const OnboardingStatus(needed: false),
          ),
          backupDirectoryProvider.overrideWith((ref) async => directory),
          backupTaskRunnerProvider.overrideWithValue(runOnThisIsolate),
          autoBackupPolicyProvider.overrideWithValue(
            const AutoBackupPolicy(
              debounce: Duration(milliseconds: 10),
              minInterval: Duration.zero,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        autoBackupRunnerProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      final runner = container.read(autoBackupRunnerProvider);
      expect(await container.read(autoBackupReadyProvider.future), isTrue);

      final tools = await container.read(backupToolsProvider.future);
      Future<int> settledCopies() async {
        // Long enough for the debounce and a copy, and for a second one.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return (await tools.autoStore.list()).length;
      }

      // Turning the copies on takes the first one.
      final first = await settledCopies();
      expect(first, greaterThan(0));
      expect(runner.status.pending, isFalse);

      // «Guardar una copia fuera de Turnly» stores when it happened and nothing
      // else: no «Hay cambios nuevos» and no copy.
      await OutsideBackupRepository(storage.database)
          .saveLastExport(now.toUtc());
      expect(await settledCopies(), first);
      expect(runner.status.pending, isFalse);

      // A setting that a backup carries still asks for its copy.
      final before = runner.status.lastSuccessAt;
      await _put(storage.database, PreferenceKeys.currency, '"USD"');
      await settledCopies();
      expect(
        runner.status.lastSuccessAt != before ||
            (await tools.autoStore.list()).length > first ||
            runner.status.pending,
        isTrue,
      );
      expect(Directory(directory.path).existsSync(), isTrue);
    },
  );
}
