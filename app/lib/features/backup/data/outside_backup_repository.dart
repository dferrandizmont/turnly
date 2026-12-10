import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../domain/outside_backup.dart';

/// Prefix of the three rows of the notice about the copy outside the phone,
/// for `isDeviceSetting`. They are **device** settings: they describe what
/// this phone did (when it last exported a file, how often the person wants
/// to be reminded, until when «Ahora no» holds), so they never go into a
/// `.turnly` file and a restore neither brings them nor erases them. A new
/// phone that restores a file starts with «Aún no has guardado ninguna copia
/// fuera del móvil»: honest, and the first export fixes it.
const String outsideBackupPrefix = 'backup.outside.';

/// When the last hand-made export finished well (JSON: ISO 8601, UTC).
const String outsideLastExportKey = '${outsideBackupPrefix}lastExportAt';

/// The reminder threshold in days (JSON: 14, 30 or 60; `0` is «Nunca»).
const String outsideThresholdKey = '${outsideBackupPrefix}reminderDays';

/// Until when «Ahora no» holds the reminder (JSON: ISO 8601, UTC).
const String outsideSnoozeKey = '${outsideBackupPrefix}snoozedUntil';

/// The last time the folder copy was confirmed up to date, kept when the
/// person stops copying to that folder or picks another one (the copies
/// already in the old folder stay there, and the state file of the folder is
/// wiped). JSON: ISO 8601, UTC.
const String outsideFolderCopyKey = '${outsideBackupPrefix}folderCopyAt';

/// What the notice remembers between sessions.
class OutsideBackupSettings {
  const OutsideBackupSettings({
    this.lastExportAt,
    this.folderCopyAt,
    this.threshold = OutsideBackupThreshold.standard,
    this.snoozedUntil,
  });

  final DateTime? lastExportAt;

  /// The date of a folder copy that is no longer tracked by the folder state.
  final DateTime? folderCopyAt;
  final OutsideBackupThreshold threshold;
  final DateTime? snoozedUntil;
}

/// Reads and writes the `backup.outside.*` rows of the `settings` table.
/// Every read is forgiving: a missing or unreadable value is "nothing
/// stored" (no date, the standard 30 days), never an error.
class OutsideBackupRepository {
  OutsideBackupRepository(this._db);

  final AppDatabase _db;

  Future<Object?> _read(String key) async {
    final row = await (_db.select(
      _db.settings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    try {
      return jsonDecode(row.value);
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String key, Object value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: jsonEncode(value)),
      );

  Future<DateTime?> _readDate(String key) async {
    final value = await _read(key);
    return value is String ? DateTime.tryParse(value)?.toUtc() : null;
  }

  Future<OutsideBackupSettings> load() async => OutsideBackupSettings(
    lastExportAt: await _readDate(outsideLastExportKey),
    folderCopyAt: await _readDate(outsideFolderCopyKey),
    threshold: OutsideBackupThreshold.fromStored(
      await _read(outsideThresholdKey),
    ),
    snoozedUntil: await _readDate(outsideSnoozeKey),
  );

  Future<void> saveLastExport(DateTime at) =>
      _write(outsideLastExportKey, at.toUtc().toIso8601String());

  /// Keeps the newest of the stored date and [at].
  Future<void> saveFolderCopy(DateTime at) async {
    final stored = await _readDate(outsideFolderCopyKey);
    if (stored != null && !at.isAfter(stored)) return;
    await _write(outsideFolderCopyKey, at.toUtc().toIso8601String());
  }

  Future<void> saveThreshold(OutsideBackupThreshold value) =>
      _write(outsideThresholdKey, value.stored);

  Future<void> saveSnoozedUntil(DateTime until) =>
      _write(outsideSnoozeKey, until.toUtc().toIso8601String());
}
