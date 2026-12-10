import 'dart:async';

import 'package:cuadrante/app.dart';
import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/swaps/application/swaps_controller.dart';
import 'package:cuadrante/features/swaps/application/swaps_providers.dart';
import 'package:cuadrante/features/swaps/domain/shift_swap.dart';
import 'package:cuadrante/features/swaps/presentation/swap_sheet.dart';
import 'package:cuadrante/features/swaps/presentation/swaps_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../calendar/harness.dart';

// F4 of the iOS 1.3.0 QA: the dates of the swap form and of «Marcar como
// devuelto» opened the Material calendar dialog on an iPhone. On iOS they use
// the sheet of the app (the one of the start day of a rotation); Android keeps
// the Material dialog (`swaps_screen_test.dart`, which finds a
// `DatePickerDialog`). The theme is cached per isolate without looking at the
// platform, so a file tests one platform only.

const _oct21 = CivilDate(2026, 10, 21);

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(CuadranteApp)));

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (i >= 7 && !tester.binding.hasScheduledFrame) return;
  }
  expect(tester.binding.hasScheduledFrame, isFalse, reason: 'Swap UI settled');
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _pump(
  WidgetTester tester, {
  Size size = const Size(390, 1600),
}) async {
  await pumpCalendar(tester, size: size);
}

Future<void> _openSwapBook(WidgetTester tester) async {
  _container(tester).read(routerProvider).go(AppRoutes.swaps);
  await _settle(tester);
}

void main() {
  setUpAll(initializeLocale);

  testWidgets('on iOS «Marcar como devuelto» asks for the day in the sheet '
      'of the app', (tester) async {
    await _pump(tester);
    final container = _container(tester);
    final swap = (await tester.runAsync(
      () => container
          .read(swapLedgerProvider.notifier)
          .register(
            colleague: 'Marta',
            date: _oct21,
            direction: SwapDirection.theyOwe,
          )
          .timeout(const Duration(seconds: 5)),
    ))!;
    await _settle(tester);
    await _openSwapBook(tester);

    await tester.tap(_key('swap-menu-${swap.id}'));
    await tester.pumpAndSettle();
    await tester.tap(_key('swap-menu-returned'));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
    expect(_key('date-sheet'), findsOneWidget);
    expect(
      find.descendant(
        of: _key('date-sheet'),
        matching: find.text('¿Qué día te lo devuelven?'),
      ),
      findsOneWidget,
    );

    // One tap on the day chooses it and closes the sheet.
    await tester.tap(_key('date-sheet-day-2026-10-25'));
    await _settle(tester);
    expect(_key('date-sheet'), findsNothing);
    final repository = container.read(shiftSwapsRepositoryProvider);
    final stored = (await tester.runAsync(() => repository.list()))!;
    expect(stored.single.returnDate, const CivilDate(2026, 10, 25));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('on iOS the dates of the swap form open the sheet of the app', (
    tester,
  ) async {
    await _pump(tester);
    await _openSwapBook(tester);
    unawaited(
      showSwapSheet(tester.element(find.byType(SwapsScreen)), date: _oct21),
    );
    await _settle(tester);

    await tester.ensureVisible(_key('swap-field-return-date'));
    await tester.pumpAndSettle();
    await tester.tap(_key('swap-field-return-date'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(_key('date-sheet'), findsOneWidget);

    await tester.tap(_key('date-sheet-day-2026-10-27'));
    await tester.pumpAndSettle();
    expect(_key('date-sheet'), findsNothing);
    expect(find.textContaining('27 oct'), findsWidgets);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
