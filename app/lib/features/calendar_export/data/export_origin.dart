import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../../../core/database/app_database.dart';

/// Whose exported events these are: the Turnly calendar they come from, as
/// one installation created it. The tag cannot tell (every installation has a
/// calendar `main` and the same built-in shift types), so two people writing
/// to one shared phone calendar would delete each other's events.
///
/// Made from the calendar's creation time, which travels in the backup: after
/// restoring it, also on another phone, the events are still recognised.
String exportOrigin(String calendarId, int createdAtMillis) => sha256
    .convert(utf8.encode('$calendarId:$createdAtMillis'))
    .toString()
    .substring(0, 16);

/// [exportOrigin] of the calendars of this database.
class ExportOrigins {
  ExportOrigins(this._db);

  final AppDatabase _db;

  /// `null` when there is no such calendar.
  Future<String?> of(String calendarId) async {
    final row = await (_db.select(
      _db.calendars,
    )..where((c) => c.id.equals(calendarId))).getSingleOrNull();
    return row == null ? null : exportOrigin(row.id, row.createdAt);
  }

  Future<Set<String>> all() async => {
    for (final row in await _db.select(_db.calendars).get())
      exportOrigin(row.id, row.createdAt),
  };
}
