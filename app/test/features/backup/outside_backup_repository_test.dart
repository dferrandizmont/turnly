import 'package:cuadrante/core/database/app_database.dart';
import 'package:cuadrante/features/backup/data/outside_backup_repository.dart';
import 'package:cuadrante/features/backup/domain/outside_backup.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_storage.dart';

/// The three `backup.outside.*` rows of the notice about the copy outside
/// the phone: what is stored, and that a missing or damaged row is never an
/// error.
void main() {
  late AppDatabase db;
  late OutsideBackupRepository repository;

  setUp(() {
    db = openMemoryDatabase();
    repository = OutsideBackupRepository(db);
  });
  tearDown(() => db.close());

  Future<void> setRow(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  test('the keys are backup.*', () {
    expect(outsideLastExportKey, 'backup.outside.lastExportAt');
    expect(outsideThresholdKey, 'backup.outside.reminderDays');
    expect(outsideSnoozeKey, 'backup.outside.snoozedUntil');
  });

  test('a fresh database: no export, 30 days, not snoozed', () async {
    final settings = await repository.load();
    expect(settings.lastExportAt, isNull);
    expect(settings.threshold, OutsideBackupThreshold.days30);
    expect(settings.snoozedUntil, isNull);
  });

  test('the date of the last export is stored in UTC and read back', () async {
    final at = DateTime(2026, 12, 3, 18, 45);
    await repository.saveLastExport(at);
    final read = (await repository.load()).lastExportAt!;
    expect(read.isAtSameMomentAs(at), isTrue);
    expect(read.isUtc, isTrue);
    final row = await (db.select(
      db.settings,
    )..where((s) => s.key.equals(outsideLastExportKey))).getSingle();
    expect(row.value, '"${at.toUtc().toIso8601String()}"');
  });

  test('a later export replaces the earlier one', () async {
    await repository.saveLastExport(DateTime.utc(2026, 11, 1));
    await repository.saveLastExport(DateTime.utc(2026, 12, 1));
    expect((await repository.load()).lastExportAt, DateTime.utc(2026, 12, 1));
  });

  test('every threshold is stored and read back', () async {
    for (final t in OutsideBackupThreshold.values) {
      await repository.saveThreshold(t);
      expect((await repository.load()).threshold, t);
    }
    await repository.saveThreshold(OutsideBackupThreshold.never);
    final row = await (db.select(
      db.settings,
    )..where((s) => s.key.equals(outsideThresholdKey))).getSingle();
    expect(row.value, '0');
  });

  test('«Ahora no» is stored and read back', () async {
    final until = DateTime.utc(2026, 12, 17, 9);
    await repository.saveSnoozedUntil(until);
    expect((await repository.load()).snoozedUntil, until);
  });

  test('the three rows are independent of each other', () async {
    await repository.saveThreshold(OutsideBackupThreshold.days60);
    await repository.saveLastExport(DateTime.utc(2026, 12, 1));
    final settings = await repository.load();
    expect(settings.threshold, OutsideBackupThreshold.days60);
    expect(settings.lastExportAt, DateTime.utc(2026, 12, 1));
    expect(settings.snoozedUntil, isNull);
  });

  test('damaged rows read as nothing stored, never as an error', () async {
    await setRow(outsideLastExportKey, 'not json');
    await setRow(outsideThresholdKey, '"mucho"');
    await setRow(outsideSnoozeKey, '12');
    final settings = await repository.load();
    expect(settings.lastExportAt, isNull);
    expect(settings.threshold, OutsideBackupThreshold.days30);
    expect(settings.snoozedUntil, isNull);
  });

  test('a date that is not a date reads as none', () async {
    await setRow(outsideLastExportKey, '"ayer"');
    expect((await repository.load()).lastExportAt, isNull);
  });
}
