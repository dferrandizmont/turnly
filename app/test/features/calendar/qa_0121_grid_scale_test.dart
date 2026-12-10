import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/presentation/day_cell.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

/// QA 0.12.1, C2: in the two-pane month (a landscape phone) the text of the
/// cells of the grid stops growing at x1.5, so more than one or two rows of
/// weeks fit next to the pane at x2.0. The rest of the screen keeps the
/// reader's size.
void main() {
  setUpAll(initializeLocale);

  const day = CivilDate(2026, 10, 15);

  Future<double> cellHeight(
    WidgetTester tester, {
    required Size size,
    required double scale,
  }) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    await pumpCalendar(tester, size: size, textScale: scale);
    expect(tester.takeException(), isNull);
    await revealCell(tester, day);
    return tester.getSize(cell(day)).height;
  }

  testWidgets('landscape phone: the rows at x2.0 are the rows of x1.5', (
    tester,
  ) async {
    const size = Size(844, 390);
    final at15 = await cellHeight(tester, size: size, scale: 1.5);
    final at20 = await cellHeight(tester, size: size, scale: 2.0);
    expect(at20, closeTo(at15, 0.5));
  });

  testWidgets('landscape phone: the measure the rows get is the capped one', (
    tester,
  ) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    await pumpCalendar(tester, size: const Size(844, 390), textScale: 2.0);
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byKey(const ValueKey('month-scroll')));
    final capped = dayCellHeightWithTime(
      context,
      textScaler: monthGridTextScaler(context),
    );
    final uncapped = dayCellHeightWithTime(context);
    expect(capped, lessThan(uncapped - 10));
    // The pane keeps the reader's size: its text scaler is not capped.
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(20, 0.01));
  });

  testWidgets('a phone in portrait keeps the reader\'s size at x2.0', (
    tester,
  ) async {
    const size = Size(390, 844);
    final at15 = await cellHeight(tester, size: size, scale: 1.5);
    final at20 = await cellHeight(tester, size: size, scale: 2.0);
    expect(at20, greaterThan(at15 + 5));
  });
}
