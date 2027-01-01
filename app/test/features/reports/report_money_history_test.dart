import 'dart:convert';
import 'dart:typed_data';

import 'package:cuadrante/features/reports/data/csv_writer.dart';
import 'package:cuadrante/features/reports/data/pdf_renderer.dart';
import 'package:cuadrante/features/reports/data/report_fonts.dart';
import 'package:cuadrante/features/reports/domain/report_model.dart';
import 'package:cuadrante/features/reports/domain/report_options.dart';
import 'package:cuadrante/features/reports/domain/report_strings.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/summary/domain/summary_range.dart';
import 'package:flutter_test/flutter_test.dart';

import 'report_fixtures.dart';

// Astra audit of 30-dec-2026: «Grave 6» (money without consent) and
// «Grave 7» (the legend used today's terms of a shift type).

const _old = CivilDate(2026, 10, 10);
const _new = CivilDate(2026, 10, 20);
const _lastOld = CivilDate(2026, 10, 14);
const _range = SummaryRange(_old, _new);

const _morningNow = ShiftType(
  id: 'm',
  code: 'M',
  name: 'Mañana',
  colorValue: 0xFFF5A524,
  category: ShiftCategory.work,
  startMinute: 480,
  endMinute: 960,
);

/// Was an absence until [_lastOld], a rest day from then on: same name.
const _leaveNowRest = ShiftType(
  id: 'z',
  code: 'Z',
  name: secretLeaveName,
  colorValue: 0xFFD6409F,
  category: ShiftCategory.rest,
);

ReportModel _history({
  required List<String> ids,
  CivilDate from = _old,
  CivilDate to = _new,
  ReportOptions options = const ReportOptions(),
}) => buildReport(
  schedule: Schedule(
    shiftTypes: const [_morningNow, _leaveNowRest],
    shiftTypeVersions: const {
      'm': [
        ShiftTypeVersion(
          until: _lastOld,
          terms: ShiftTerms(
            category: ShiftCategory.work,
            startMinute: 360,
            endMinute: 840,
          ),
        ),
      ],
      'z': [
        ShiftTypeVersion(
          until: _lastOld,
          terms: ShiftTerms(category: ShiftCategory.absence),
        ),
      ],
    },
    entries: {
      _old: DayEntry(date: _old, shiftTypeIds: ids),
      _new: DayEntry(date: _new, shiftTypeIds: ids),
    },
  ),
  range: SummaryRange(from, to),
  calendarName: 'x',
  holidays: const {},
  today: _new,
  options: options,
);

ReportModel _money(ReportOptions options) => buildReport(
  schedule: Schedule(
    shiftTypes: const [_morningNow],
    entries: {
      _old: const DayEntry(
        date: _old,
        shiftTypeIds: ['m'],
        extraAmountCents: 1250,
      ),
    },
  ),
  range: _range,
  calendarName: 'x',
  holidays: const {},
  today: _new,
  options: options,
);

/// The text the PDF draws, to search it.
Future<String> _pdfTextOf(ReportModel model, ReportStrings strings) async {
  final Uint8List bytes = await renderReportPdf(
    model,
    strings,
    ReportFonts.standard(),
    compress: false,
  );
  final showText = RegExp(r'\[\(((?:\\.|[^\\)])*)\)\]TJ');
  final escape = RegExp(r'\\([0-7]{1,3}|.)');
  final octal = RegExp(r'^[0-7]+$');
  return showText
      .allMatches(latin1.decode(bytes))
      .map(
        (match) => match.group(1)!.replaceAllMapped(escape, (m) {
          final code = m.group(1)!;
          return octal.hasMatch(code)
              ? String.fromCharCode(int.parse(code, radix: 8))
              : code;
        }),
      )
      .join(' ');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final strings = spanishStrings(
    colExtra: 'Importe',
    extrasAmount: 'Otros importes',
  );

  group('money only with consent', () {
    test('by default neither the CSV nor the PDF carries an amount', () async {
      final model = _money(const ReportOptions());
      expect(model.days.first.extraAmountCents, 0);
      expect(model.extraAmountCents, 0);
      expect(model.earningsCents, isNull);

      final csv = reportCsvText(model, strings);
      expect(csv, isNot(contains('Importe')));
      expect(csv, isNot(contains('12.5 EUR')));

      final pdf = await _pdfTextOf(model, strings);
      expect(pdf, isNot(contains('Otros importes')));
      expect(pdf, isNot(contains('12.5 EUR')));
    });

    test('when authorised both carry them', () async {
      final model = _money(const ReportOptions(includeEarnings: true));
      final csv = reportCsvText(model, strings);
      expect(csv.split('\r\n').first, contains('Importe'));
      expect(csv, contains('12.5 EUR'));

      final pdf = await _pdfTextOf(model, strings);
      expect(pdf, contains('Otros importes'));
      expect(pdf, contains('12.5 EUR'));
    });
  });

  group('the legend uses the terms each day had', () {
    test('a past day shows the hours it had', () async {
      final model = _history(ids: ['m'], to: _old);
      expect(
        [for (final e in model.legend) (e.shift.startMinute, e.days)],
        [(360, 1)],
      );
      final pdf = await _pdfTextOf(model, spanishStrings());
      // The standard fonts of the test have no en dash: «06 14».
      expect(pdf, contains('Mañana · 06 14'));
      expect(pdf, isNot(contains('08 16')));
    });

    test('two schedules in the period are two lines', () {
      final model = _history(ids: ['m']);
      expect(
        [for (final e in model.legend) (e.shift.startMinute, e.days)],
        [(360, 1), (480, 1)],
      );
    });

    for (final mode in [
      ReportAbsenceMode.hidden,
      ReportAbsenceMode.generic,
    ]) {
      test('a former absence stays private (${mode.name})', () async {
        final model = _history(
          ids: ['z'],
          to: _old,
          options: ReportOptions(absences: mode),
        );
        expect(
          [for (final e in model.legend) e.shift.name],
          isNot(contains(secretLeaveName)),
        );
        expect(
          [for (final e in model.legend) e.shift.code],
          isNot(contains('Z')),
        );
        final pdf = await _pdfTextOf(model, spanishStrings());
        expect(pdf, isNot(contains('XQZ')));
        expect(reportCsvText(model, spanishStrings()), isNot(contains('XQZ')));
      });
    }

    test('after the change it counts only the days it was a rest day', () {
      final model = _history(ids: ['z']);
      final named = [
        for (final e in model.legend)
          if (e.shift.name == secretLeaveName) (e.shift.category, e.days),
      ];
      expect(named, [(ShiftCategory.rest, 1)]);
    });
  });
}
