import '../../schedule/domain/schedule_domain.dart';

/// How many days of a year each shift type appears on ("turnos por tipo").
class YearSummary {
  const YearSummary(this.counts, {this.types = const {}});

  /// Days per shift type id, in the order of the schedule's shift types;
  /// only types that appear.
  final Map<String, int> counts;

  /// Each of those types as the counted days had it (a type changed «only
  /// from today on» keeps its earlier terms on earlier days), the first of
  /// them when it changed in between.
  final Map<String, ShiftType> types;

  int countOf(String shiftTypeId) => counts[shiftTypeId] ?? 0;

  bool get isEmpty => counts.isEmpty;
}

/// [day] as a picture that leaves the phone may show it: its shifts without
/// the absences (the app cannot tell a sick leave from a holiday, so none
/// goes out), and neither the note nor the extras.
ResolvedDay shareableDay(ResolvedDay day) => ResolvedDay(
  date: day.date,
  shifts: [
    for (final shift in day.shifts)
      if (shift.category != ShiftCategory.absence) shift,
  ],
  source: day.source,
);

/// Counts, over every day of [year], the shifts [schedule] gives (an
/// override, the pattern...). A day with two shifts counts once for each.
/// [hideAbsences] leaves them out, for the shared picture.
YearSummary summarizeYear(
  Schedule schedule,
  int year, {
  bool hideAbsences = false,
}) {
  final days = schedule.resolveRange(
    CivilDate(year, 1, 1),
    CivilDate(year, 12, 31),
  );
  return summarizeDays(schedule, hideAbsences ? days.map(shareableDay) : days);
}

/// The days each shift type takes among [days].
YearSummary summarizeDays(Schedule schedule, Iterable<ResolvedDay> days) {
  final raw = <String, int>{};
  final had = <String, ShiftType>{};
  for (final day in days) {
    final seen = <String>{};
    for (final shift in day.shifts) {
      if (!seen.add(shift.id)) continue;
      raw[shift.id] = (raw[shift.id] ?? 0) + 1;
      had.putIfAbsent(shift.id, () => shift);
    }
  }
  final ids = [
    for (final type in schedule.shiftTypes)
      if (raw.containsKey(type.id)) type.id,
  ];
  return YearSummary(
    {for (final id in ids) id: raw[id]!},
    types: {for (final id in ids) id: had[id]!},
  );
}
