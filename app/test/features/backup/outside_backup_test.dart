import 'package:cuadrante/features/backup/domain/outside_backup.dart';
import 'package:cuadrante/features/schedule/domain/civil_date.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pure rules of the notice about the copy outside the phone: how many
/// days old it is, when the month reminds, and what «Ahora no» holds. The
/// clock is always an argument.
void main() {
  // Thursday 10 December 2026, 09:00 (the fake «now»).
  final now = DateTime(2026, 12, 10, 9);

  DateTime daysAgo(int days, {int hour = 22}) =>
      DateTime(2026, 12, 10 - days, hour);

  group('how many days old', () {
    test('no copy at all', () {
      expect(const OutsideBackup().daysSince(now), isNull);
      expect(const OutsideBackup().none, isTrue);
    });

    test('today is 0 and yesterday is 1, by calendar day, not by 24 h', () {
      // 22:00 yesterday is 11 hours ago, but yesterday.
      expect(OutsideBackup(manualAt: daysAgo(1)).daysSince(now), 1);
      // 00:30 today is today, whatever the hour of «now».
      expect(
        OutsideBackup(manualAt: DateTime(2026, 12, 10, 0, 30)).daysSince(now),
        0,
      );
      // 23:59 the day before is yesterday even one minute ago.
      expect(
        OutsideBackup(manualAt: DateTime(2026, 12, 9, 23, 59))
            .daysSince(DateTime(2026, 12, 10, 0, 1)),
        1,
      );
    });

    test('40 days', () {
      expect(OutsideBackup(manualAt: daysAgo(40)).daysSince(now), 40);
    });

    test('a UTC date counts in local time', () {
      final local = daysAgo(3, hour: 12);
      expect(OutsideBackup(manualAt: local.toUtc()).daysSince(now), 3);
    });

    test('a date in the future (the clock moved back) is today', () {
      expect(
        OutsideBackup(manualAt: now.add(const Duration(days: 5)))
            .daysSince(now),
        0,
      );
    });
  });

  group('the newest copy wins, manual or folder', () {
    test('the folder is newer', () {
      final copies = OutsideBackup(manualAt: daysAgo(40), folderAt: daysAgo(2));
      expect(copies.lastAt, daysAgo(2));
      expect(copies.daysSince(now), 2);
    });

    test('the file is newer', () {
      final copies = OutsideBackup(manualAt: daysAgo(1), folderAt: daysAgo(30));
      expect(copies.lastAt, daysAgo(1));
      expect(copies.daysSince(now), 1);
    });

    test('only one of them is enough', () {
      expect(OutsideBackup(folderAt: daysAgo(9)).daysSince(now), 9);
      expect(OutsideBackup(manualAt: daysAgo(8)).daysSince(now), 8);
    });
  });

  group('the threshold', () {
    test('30 days is the standard one, and an unreadable value is too', () {
      expect(OutsideBackupThreshold.standard, OutsideBackupThreshold.days30);
      expect(
        OutsideBackupThreshold.fromStored(null),
        OutsideBackupThreshold.days30,
      );
      expect(
        OutsideBackupThreshold.fromStored('x'),
        OutsideBackupThreshold.days30,
      );
      expect(
        OutsideBackupThreshold.fromStored(7),
        OutsideBackupThreshold.days30,
      );
      expect(
        OutsideBackupThreshold.fromStored(true),
        OutsideBackupThreshold.days30,
      );
    });

    test('every option survives being stored', () {
      for (final t in OutsideBackupThreshold.values) {
        expect(OutsideBackupThreshold.fromStored(t.stored), t);
      }
      expect(OutsideBackupThreshold.never.stored, 0);
      expect(OutsideBackupThreshold.days14.days, 14);
      expect(OutsideBackupThreshold.never.days, isNull);
    });
  });

  group('when the month reminds', () {
    bool remind({
      OutsideBackup copies = const OutsideBackup(),
      OutsideBackupThreshold threshold = OutsideBackupThreshold.days30,
      bool hasData = true,
      CivilDate? installedOn,
      DateTime? snoozedUntil,
    }) => shouldRemindOutsideBackup(
      copies: copies,
      threshold: threshold,
      now: now,
      hasData: hasData,
      installedOn: installedOn,
      snoozedUntil: snoozedUntil,
    );

    test('a copy older than the threshold reminds; one at it does not', () {
      expect(remind(copies: OutsideBackup(manualAt: daysAgo(31))), isTrue);
      expect(remind(copies: OutsideBackup(manualAt: daysAgo(40))), isTrue);
      expect(remind(copies: OutsideBackup(manualAt: daysAgo(30))), isFalse);
      expect(remind(copies: OutsideBackup(manualAt: daysAgo(3))), isFalse);
    });

    test('14 and 60 days move the line', () {
      final copies = OutsideBackup(manualAt: daysAgo(20));
      expect(
        remind(copies: copies, threshold: OutsideBackupThreshold.days14),
        isTrue,
      );
      expect(remind(copies: copies), isFalse);
      expect(
        remind(
          copies: OutsideBackup(manualAt: daysAgo(45)),
          threshold: OutsideBackupThreshold.days60,
        ),
        isFalse,
      );
      expect(
        remind(
          copies: OutsideBackup(manualAt: daysAgo(61)),
          threshold: OutsideBackupThreshold.days60,
        ),
        isTrue,
      );
    });

    test('«Nunca» never reminds', () {
      expect(
        remind(
          copies: OutsideBackup(manualAt: daysAgo(400)),
          threshold: OutsideBackupThreshold.never,
        ),
        isFalse,
      );
      expect(
        remind(
          threshold: OutsideBackupThreshold.never,
          installedOn: const CivilDate(2025, 1, 1),
        ),
        isFalse,
      );
    });

    test('a recent folder copy keeps an old exported file quiet', () {
      expect(
        remind(
          copies: OutsideBackup(manualAt: daysAgo(90), folderAt: daysAgo(1)),
        ),
        isFalse,
      );
    });

    test('no copy: only when installed at least the threshold', () {
      // 30 days before 10 December is 10 November.
      expect(remind(installedOn: const CivilDate(2026, 11, 10)), isTrue);
      expect(remind(installedOn: const CivilDate(2026, 11, 11)), isFalse);
      expect(remind(installedOn: const CivilDate(2026, 12, 9)), isFalse);
      expect(
        remind(
          installedOn: const CivilDate(2026, 11, 26),
          threshold: OutsideBackupThreshold.days14,
        ),
        isTrue,
      );
    });

    test('no copy and no known install day: no reminder', () {
      expect(remind(), isFalse);
    });

    test('an app with nothing in it is left alone', () {
      expect(
        remind(copies: OutsideBackup(manualAt: daysAgo(90)), hasData: false),
        isFalse,
      );
      expect(
        remind(hasData: false, installedOn: const CivilDate(2026, 1, 1)),
        isFalse,
      );
    });
  });

  group('«Ahora no» holds for 7 days', () {
    test('it ends exactly 7 days after', () {
      expect(outsideReminderSnooze, const Duration(days: 7));
      expect(outsideReminderSnoozeEnd(now), DateTime(2026, 12, 17, 9));
    });

    test('it is cut to the minute, the precision of the clock of the card', () {
      final tapped = DateTime(2026, 12, 10, 12, 0, 30, 450);
      final until = outsideReminderSnoozeEnd(tapped);
      expect(until, DateTime(2026, 12, 17, 12));
      // The card is judged with the clock cut to the minute: at once hidden.
      expect(outsideReminderSnoozed(until, DateTime(2026, 12, 10, 12)), isTrue);
      // And a snooze saved with seconds by an older version still holds.
      expect(
        outsideReminderSnoozed(
          DateTime(2026, 12, 17, 12, 0, 30),
          DateTime(2026, 12, 10, 12),
        ),
        isTrue,
      );
    });

    test('quiet until then, back after', () {
      final until = outsideReminderSnoozeEnd(now);
      expect(outsideReminderSnoozed(until, now), isTrue);
      expect(
        outsideReminderSnoozed(until, now.add(const Duration(days: 6))),
        isTrue,
      );
      expect(outsideReminderSnoozed(until, until), isFalse);
      expect(
        outsideReminderSnoozed(until, now.add(const Duration(days: 8))),
        isFalse,
      );
      expect(outsideReminderSnoozed(null, now), isFalse);
    });

    test('a date too far ahead (the clock moved back) does not silence it', () {
      final far = now.add(const Duration(days: 90));
      expect(outsideReminderSnoozed(far, now), isFalse);
    });

    test('the reminder obeys it, and comes back', () {
      final old = OutsideBackup(manualAt: daysAgo(40));
      final until = outsideReminderSnoozeEnd(now);
      bool at(DateTime when) => shouldRemindOutsideBackup(
        copies: old,
        threshold: OutsideBackupThreshold.days30,
        now: when,
        hasData: true,
        snoozedUntil: until,
      );
      expect(at(now), isFalse);
      expect(at(now.add(const Duration(days: 6, hours: 23))), isFalse);
      expect(at(now.add(const Duration(days: 7, minutes: 1))), isTrue);
    });
  });
}
