import 'dart:typed_data';

import 'package:cuadrante/features/schedule/data/demo_schedule.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/year/presentation/year_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

int _height(Uint8List png) => ByteData.sublistView(png).getUint32(20);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  const today = CivilDate(2026, 12, 19);
  final demo = buildDemoSchedule(today);

  Widget tree() => yearImageTree(
    year: 2026,
    schedule: demo,
    holidays: const {},
    today: today,
    weekStart: 1,
  );

  testWidgets('the shared year picture is as tall as its content', (
    tester,
  ) async {
    // The height the picture needs, laid out with no height limit.
    await tester.pumpWidget(
      SingleChildScrollView(child: Center(child: tree())),
    );
    final content = tester.getSize(find.byType(YearImageBody)).height;

    final png = (await tester.runAsync(
      () => renderYearImage(
        year: 2026,
        schedule: demo,
        holidays: const {},
        today: today,
        weekStart: 1,
      ),
    ))!;

    // Before the fix the column filled the renderer's 4000 dp limit: a
    // 1200 x 12000 px picture, mostly empty.
    expect(_height(png), closeTo(content * yearImagePixelRatio, 3));
    expect(_height(png), lessThan(4000 * yearImagePixelRatio));
  });
}
