import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../schedule/domain/schedule_domain.dart';
import '../../summary/application/summary_providers.dart';
import '../../summary/domain/hours_goal.dart';
import '../../summary/domain/month_summary.dart';
import '../../summary/domain/pay_period.dart';
import '../../summary/domain/period_hours.dart';
import 'off_outlook.dart';
import 'schedule_controller.dart';
import 'swap_marks.dart';
import 'today_status.dart';

/// The day off the strip under the month names.
class MonthStripOff {
  const MonthStripOff({
    required this.date,
    this.daysAway,
    this.inferred = false,
  });

  final CivilDate date;

  /// Days from today (0 = today) in the current month: «Próximo libre».
  /// `null` in a month to come: the first day off of that month.
  final int? daysAway;
  final bool inferred;

  @override
  bool operator ==(Object other) =>
      other is MonthStripOff &&
      other.date == date &&
      other.daysAway == daysAway &&
      other.inferred == inferred;

  @override
  int get hashCode => Object.hash(date, daysAway, inferred);

  @override
  String toString() => 'MonthStripOff($date, $daysAway)';
}

/// The day off of [month] (its first day) for the strip, with the rules of
/// [computeOffOutlook] (a day with nothing annotated only counts between
/// annotated days):
///
/// - the month of [today]: the next day off from today, today included (it
///   may fall in the following month);
/// - a month to come: its first day off, or `null` when it has none;
/// - a month gone by: `null`.
///
/// [emptiedBySwap] are the days an applied swap left empty on purpose (the
/// shift was ceded and nothing was received): they are days off the person
/// chose, not days with no shift annotated, so the strip never says «Sin turno
/// anotado» about them (QA iOS 1.3.0, F5).
MonthStripOff? monthStripOff(
  Schedule schedule,
  CivilDate month,
  CivilDate today, {
  Set<CivilDate> emptiedBySwap = const {},
}) {
  final first = month.firstDayOfMonth;
  final current = today.firstDayOfMonth;
  final kindOf = _kindOfWith(schedule, emptiedBySwap);
  if (first == current) {
    final next = computeOffOutlookWith(kindOf, today).nextOff;
    return next == null
        ? null
        : MonthStripOff(
            date: next.date,
            daysAway: next.daysAway,
            inferred: next.inferred,
          );
  }
  if (first.isBefore(current)) return null;
  final next = computeOffOutlookWith(kindOf, first, lookBack: 0).nextOff;
  if (next == null || next.date.firstDayOfMonth != first) return null;
  return MonthStripOff(date: next.date, inferred: next.inferred);
}

/// The kind of each day of [schedule], with the days [emptiedBySwap] (empty
/// on purpose) as days of rest.
DayKind Function(CivilDate date) _kindOfWith(
  Schedule schedule,
  Set<CivilDate> emptiedBySwap,
) => (date) {
  final kind = schedule.resolve(date).kind;
  return kind == DayKind.unrecorded && emptiedBySwap.contains(date)
      ? DayKind.rest
      : kind;
};

/// The three facts of the strip under the month (`docs/diseno.md`, «Tira del
/// mes»), with the same numbers as the summary it opens.
class MonthStripData {
  const MonthStripData({
    required this.shifts,
    required this.workedMinutes,
    this.goal,
    this.off,
  });

  /// Shifts worked in the month (`MonthSummary.shiftsWorked`).
  final int shifts;

  /// Hours of the month, worked and planned (`MonthSummary.workedMinutes`).
  final int workedMinutes;

  /// The hours against the hours goal, when there is one: the hours that
  /// count for it, the goal of the month and what is missing or left over.
  final GoalProgress? goal;

  final MonthStripOff? off;

  @override
  bool operator ==(Object other) =>
      other is MonthStripData &&
      other.shifts == shifts &&
      other.workedMinutes == workedMinutes &&
      other.goal?.targetMinutes == goal?.targetMinutes &&
      other.goal?.hours == goal?.hours &&
      other.off == off;

  @override
  int get hashCode =>
      Object.hash(shifts, workedMinutes, goal?.targetMinutes, goal?.hours, off);
}

/// [MonthStripData] of a month (its first day) of the ACTIVE calendar. The
/// shifts and the hours are those of the summary of that month (the payroll
/// month when there is a closing day) and the goal is shared out like there
/// (`summarizeMonth`, `splitPeriodHours`, `goalMinutesForMonth`). While the
/// goal and the closing day are being read, or if reading them fails, the
/// strip shows the calendar month without a goal.
final monthStripProvider = Provider.autoDispose
    .family<MonthStripData, CivilDate>((ref, month) {
      final (schedule, calendarId) = ref.watch(
        scheduleControllerProvider.select((s) => (s.schedule, s.calendarId)),
      );
      // The days an applied swap left empty on purpose (a plain read like
      // the one of the marks of the month grid, not a second live query on
      // the swap tables), as long as nothing was written there since.
      final emptiedBySwap = <CivilDate>{
        for (final date
            in ref.watch(swapEmptiedDaysProvider(calendarId)).value ??
                const <CivilDate>{})
          if (schedule.resolve(date).kind == DayKind.unrecorded) date,
      };
      final today = ref.watch(summaryTodayProvider);
      final goal = ref.watch(monthStripGoalProvider).value;
      final closingDay = ref.watch(monthStripClosingDayProvider).value;
      final summary = summarizeMonth(
        schedule,
        month,
        holidays: ref.watch(summaryHolidaysProvider),
        closingDay: closingDay,
      );
      final period = payPeriodOf(month, closingDay);
      final off = month.firstDayOfMonth == today.firstDayOfMonth
          ? switch (emptiedBySwap.isEmpty
                ? ref.watch(offOutlookProvider).nextOff
                : computeOffOutlookWith(
                    _kindOfWith(schedule, emptiedBySwap),
                    today,
                  ).nextOff) {
              final next?
                  when !ref.watch(
                    todayStatusProvider.select(
                      (status) => status.activeShiftOverlaps(next.date),
                    ),
                  ) =>
                MonthStripOff(
                  date: next.date,
                  daysAway: next.daysAway,
                  inferred: next.inferred,
                ),
              _ => null,
            }
          : monthStripOff(schedule, month, today, emptiedBySwap: emptiedBySwap);
      return MonthStripData(
        shifts: summary.shiftsWorked,
        workedMinutes: summary.workedMinutes,
        goal: goal == null
            ? null
            : GoalProgress(
                targetMinutes: goalMinutesForMonth(goal),
                hours: splitPeriodHours(
                  schedule,
                  period.from,
                  period.to,
                  today,
                  forGoal: true,
                ),
              ),
        off: off,
      );
    });
