import 'dart:async';

import '../../../core/database/app_database.dart';
import '../data/backup_repository.dart' show isDeviceSetting;

/// Tells whether a write to the `settings` table changed something a backup
/// carries.
///
/// The database only says "the settings table changed", not which row. The
/// device-only settings (`isDeviceSetting`: the date of the last export, the
/// reminder, the review counters, the language...) never go into a backup
/// file, so writing them must not ask for a new automatic copy: after
/// «Guardar una copia fuera de Turnly» the screen said «Hay cambios nuevos»
/// and an extra local copy was taken (1.4.0 QA, iOS F4). This keeps the rows
/// that a backup carries as they were last seen and compares them.
class BackupSettingsChanges {
  BackupSettingsChanges(this._db) {
    _tail = _load().then<void>((rows) => _seen = rows, onError: (_) {});
  }

  final AppDatabase _db;
  Map<String, String>? _seen;
  Future<void> _tail = Future<void>.value();

  Future<Map<String, String>> _load() async {
    final rows = await _db.select(_db.settings).get();
    return {
      for (final row in rows)
        if (!isDeviceSetting(row.key)) row.key: row.value,
    };
  }

  /// Whether the settings a backup carries differ from the last time this
  /// was asked (or from when it was created). Calls are served one at a time;
  /// when the rows cannot be read it answers `true`: one copy too many is
  /// better than a change without its copy.
  Future<bool> check() {
    final result = _tail.then<bool>((_) async {
      final Map<String, String> now;
      try {
        now = await _load();
      } catch (_) {
        return true;
      }
      final before = _seen;
      _seen = now;
      return before == null || !_same(before, now);
    });
    _tail = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  static bool _same(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }
}
