import '../../schedule/domain/civil_date.dart';

// The copy that saves you is the one outside the phone (docs/copia-de-seguridad.md,
// "Aviso de copia fuera del móvil"). This file is the pure part of the notice:
// how old that copy is, when the month screen reminds you, and for how long
// "Ahora no" keeps it quiet. No clock of its own: «today» is always an
// argument (`clockProvider` in the app, a fake clock in the tests).

/// What came of handing a file to the system share sheet.
enum ShareOutcome {
  /// The person picked a place for it (an app, Files, a cloud): the platform
  /// says it went out.
  shared,

  /// The sheet was closed without choosing anything.
  dismissed,

  /// The platform cannot tell (share_plus `unavailable`). The file may or may
  /// not have left the phone, so it never counts as a copy.
  unknown,
}

/// After how many days without a copy outside the phone the month screen
/// reminds the person. `never` switches the reminder off; the line in Ajustes
/// and in Copia de seguridad stays.
enum OutsideBackupThreshold {
  days14(14),
  days30(30),
  days60(60),
  never(null);

  const OutsideBackupThreshold(this.days);

  /// `null` for [never].
  final int? days;

  /// What a fresh install and an unreadable value mean.
  static const OutsideBackupThreshold standard = days30;

  /// The JSON value in the `settings` table: the days, `0` for [never].
  int get stored => days ?? 0;

  /// Reads a stored value; anything unknown is the [standard] one, so a
  /// damaged or foreign value never silences the reminder.
  static OutsideBackupThreshold fromStored(Object? value) {
    if (value is! int) return standard;
    for (final t in values) {
      if (t.stored == value) return t;
    }
    return standard;
  }
}

/// How long «Ahora no» keeps the reminder away.
const Duration outsideReminderSnooze = Duration(days: 7);

/// When a reminder snoozed [now] comes back: [outsideReminderSnooze] later,
/// cut to the minute, the precision of the clock the card is judged with
/// (`minuteClockProvider`), so that a tap at 12:00:30 hides the card at once
/// and it comes back at 12:00 seven days later.
DateTime outsideReminderSnoozeEnd(DateTime now) => DateTime(
  now.year,
  now.month,
  now.day,
  now.hour,
  now.minute,
).add(outsideReminderSnooze);

/// Whether a snooze that ends at [until] still holds at [now]. A date further
/// away than the snooze itself can only come from a clock that was moved back
/// after saving it: it is ignored instead of silencing the reminder for months.
bool outsideReminderSnoozed(DateTime? until, DateTime now) {
  if (until == null) return false;
  if (!now.isBefore(until)) return false;
  // A minute of slack: the saved end and [now] may differ by the seconds.
  return until.difference(now) <=
      outsideReminderSnooze + const Duration(minutes: 1);
}

CivilDate _civil(DateTime at) => CivilDate.fromDateTime(at.toLocal());

/// The copies the person holds outside the phone: the file they exported by
/// hand (share sheet or «Guardar en el móvil») and, on Android, the automatic
/// copy to a folder. The automatic copies on the phone and iCloud (which does
/// not exist) do not count.
class OutsideBackup {
  const OutsideBackup({this.manualAt, this.folderAt});

  /// When the last hand-made export finished well.
  final DateTime? manualAt;

  /// When the automatic folder copy was last written or found up to date.
  final DateTime? folderAt;

  /// The newest of the two, or `null` when there is none.
  DateTime? get lastAt {
    final a = manualAt;
    final b = folderAt;
    if (a == null) return b;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }

  bool get none => lastAt == null;

  /// Whole calendar days from the newest copy to [now] (0 is today, 1 is
  /// yesterday; a date in the future, from a clock that moved back, is
  /// today), or `null` when there is no copy.
  int? daysSince(DateTime now) {
    final last = lastAt;
    if (last == null) return null;
    final days = _civil(now).differenceInDays(_civil(last));
    return days < 0 ? 0 : days;
  }
}

/// Whether the month screen shows its small reminder card.
///
/// - Off when the person chose [OutsideBackupThreshold.never], when the app
///   has no schedule data yet ([hasData]) and while «Ahora no» holds.
/// - With a copy: when it is **older than** the threshold.
/// - With none: when the app has been installed **at least** the threshold
///   ([installedOn], the day it was first opened; unknown means no reminder,
///   because a new install must not be nagged).
bool shouldRemindOutsideBackup({
  required OutsideBackup copies,
  required OutsideBackupThreshold threshold,
  required DateTime now,
  required bool hasData,
  CivilDate? installedOn,
  DateTime? snoozedUntil,
}) {
  final limit = threshold.days;
  if (limit == null || !hasData) return false;
  if (outsideReminderSnoozed(snoozedUntil, now)) return false;
  final days = copies.daysSince(now);
  if (days != null) return days > limit;
  if (installedOn == null) return false;
  return _civil(now).differenceInDays(installedOn) >= limit;
}
