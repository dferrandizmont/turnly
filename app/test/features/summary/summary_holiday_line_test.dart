import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/summary/domain/month_summary.dart';
import 'package:cuadrante/features/summary/presentation/summary_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA 0.12.1, J8 (Astra, round 2): «Horas en festivo» shows by minutes only.
/// A shift can touch a holiday and still add up to 0 minutes (a shift of
/// 22:01-00:01 with 30 paid minutes and only its last minute on the holiday
/// rounds to 0), and then the line would say «0 h», which «Cómo se cuenta»
/// promises it never does.
MonthSummary _summary({required int holidayMinutes, required int shifts}) =>
    MonthSummary(
      month: const CivilDate(2026, 10, 1),
      types: const [],
      shiftsWorked: 1,
      workedDays: 1,
      workedMinutes: 30,
      nightMinutes: 0,
      restDays: 0,
      absenceDays: 0,
      holidayShifts: shifts,
      holidayMinutes: holidayMinutes,
      earningsCents: 0,
      shiftsWithoutTimes: 0,
    );

void main() {
  test('minutes on a holiday show the line', () {
    expect(showHolidayHours(_summary(holidayMinutes: 90, shifts: 1)), isTrue);
  });

  test('a shift that touches a holiday and rounds to 0 minutes does not', () {
    // 22:01-00:01, 30 paid minutes, one minute on the holiday:
    // (1 * 30 + 120 ~/ 2) ~/ 120 = 0 minutes, yet the shift touches it.
    const clock = 120;
    const paid = 30;
    const onHoliday = 1;
    expect((onHoliday * paid + clock ~/ 2) ~/ clock, 0);
    final summary = _summary(holidayMinutes: 0, shifts: 1);
    expect(summary.holidayShifts, 1);
    expect(showHolidayHours(summary), isFalse);
  });

  test('nothing on a holiday does not show it either', () {
    expect(showHolidayHours(_summary(holidayMinutes: 0, shifts: 0)), isFalse);
  });
}
