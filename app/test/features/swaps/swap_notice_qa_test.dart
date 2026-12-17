import 'dart:async';

import 'package:cuadrante/app.dart';
import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/core/widgets/app_snack_bar.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/calendars/domain/calendar.dart';
import 'package:cuadrante/features/schedule/application/schedule_providers.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/swaps/application/swaps_controller.dart';
import 'package:cuadrante/features/swaps/application/swaps_providers.dart';
import 'package:cuadrante/features/swaps/domain/shift_swap.dart';
import 'package:cuadrante/features/swaps/presentation/swap_apply.dart';
import 'package:cuadrante/features/swaps/presentation/swap_sheet.dart';
import 'package:cuadrante/features/swaps/presentation/swaps_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import '../calendar/day_sheet_finders.dart';
import '../calendar/harness.dart';

// QA 0.13.0 / 1.3.1: m3 (the swap notice at large text: compact, and gone
// when the person leaves the page that said it) and m8 (the day's «Deshacer»
// after applying a swap, and only for that).

const _oct21 = CivilDate(2026, 10, 21);
const _both = ['morning', 'afternoon'];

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
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<ShiftSwap> _register(WidgetTester tester) async {
  final swap = await tester.runAsync(
    () => _container(tester)
        .read(swapLedgerProvider.notifier)
        .register(
          colleague: 'Marta',
          date: _oct21,
          direction: SwapDirection.theyOwe,
          givenShiftTypeIds: const ['morning'],
        ),
  );
  await _settle(tester);
  return swap!;
}

Future<void> _go(WidgetTester tester, String route) async {
  _container(tester).read(routerProvider).go(route);
  await _settle(tester);
}

Future<void> _push(WidgetTester tester, String route) async {
  unawaited(_container(tester).read(routerProvider).push<void>(route));
  await _settle(tester);
}

List<String> _ids(WidgetTester tester) =>
    _container(tester)
        .read(scheduleControllerProvider)
        .schedule
        .resolve(_oct21)
        .shiftIds;

Future<List<ShiftSwap>> _stored(WidgetTester tester) async =>
    (await tester.runAsync(
      () => _container(tester).read(shiftSwapsRepositoryProvider).list(),
    ))!;

Future<int> _records(WidgetTester tester, String id) async =>
    (await tester.runAsync(
      () => _container(tester).read(swapAppliedStoreProvider).before(id),
    ))!.length;

/// The shifts of [_oct21] as the database holds them.
Future<List<String>?> _persisted(WidgetTester tester) async {
  final stored = await tester.runAsync(
    () =>
        _container(tester)
            .read(scheduleRepositoryProvider)
            .entriesOn(mainCalendarId, const [_oct21]),
  );
  return stored![_oct21]?.shiftTypeIds;
}

/// Applies the swap from its card in the book, as a person does.
Future<void> _applyFromBook(WidgetTester tester, ShiftSwap swap) async {
  await _go(tester, AppRoutes.swaps);
  final apply = _key('swap-apply-${swap.id}');
  await tester.ensureVisible(apply);
  await tester.pumpAndSettle();
  await tester.tap(apply);
  await _settle(tester);
  expect(find.text('Cambio aplicado al cuadrante'), findsOneWidget);
}

Future<void> _openDay(WidgetTester tester) async {
  await revealCell(tester, _oct21);
  await tester.tap(cell(_oct21));
  await tester.pumpAndSettle();
}

bool _undoEnabled(WidgetTester tester) =>
    tester.widget<IconButton>(_key('day-undo')).onPressed != null;

/// Registers a change on the day detail of the month, as a person does, with
/// the switch of «Cambiar también mi cuadrante» left as it comes.
Future<void> _saveFromMonth(WidgetTester tester) async {
  await _openDay(tester);
  await revealDayControl(tester, 'day-swap-add');
  await tester.tap(_key('day-swap-add'));
  await _settle(tester);
  await tester.enterText(_key('swap-field-colleague'), 'Raúl');
  await tester.ensureVisible(_key('swap-given-morning'));
  await tester.tap(_key('swap-given-morning'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(_key('swap-save'));
  await tester.pumpAndSettle();
  await tester.tap(_key('swap-save'));
  await _settle(tester);
}

/// The day detail stays open under the notice, whose button is behind its
/// barrier until the sheet is closed: a tap above the sheet closes it.
Future<void> _closeDaySheet(WidgetTester tester) async {
  if (_key('day-undo').evaluate().isEmpty) return;
  await tester.tapAt(const Offset(165, 12));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeLocale();
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });

  group('m8: the day «Deshacer» after a swap', () {
    testWidgets('undoes a swap applied from the book and only that', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      await _applyFromBook(tester, swap);
      expect(_ids(tester), const ['afternoon']);
      expect(await _records(tester, swap.id), 1);

      await _go(tester, AppRoutes.home);
      await _openDay(tester);
      expect(_undoEnabled(tester), isTrue, reason: 'the swap is the last step');
      await tester.tap(_key('day-undo'));
      await _settle(tester);

      // The shifts, the stored day, the records and the swap itself.
      expect(_ids(tester), _both);
      expect(await _persisted(tester), _both);
      expect(await _records(tester, swap.id), 0);
      expect((await _stored(tester)).map((s) => s.id), [swap.id]);
      expect(_undoEnabled(tester), isFalse);
      await _go(tester, AppRoutes.swaps);
      expect(find.text('Sin aplicar'), findsOneWidget);
      expect(find.text('Aplicado'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not bring back a swap removed with «Quitar y devolver»', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      await _applyFromBook(tester, swap);
      final container = _container(tester);
      // The write goes through the schedule queue, which needs frames: the
      // screen is pumped while it runs, as with a tap.
      final removal = container
          .read(swapLedgerProvider.notifier)
          .remove(swap.id, restoreCalendar: true);
      await _settle(tester);
      expect(await removal, isNotNull);
      expect(await _stored(tester), isEmpty);
      expect(_ids(tester), _both);

      final schedule = container.read(scheduleControllerProvider.notifier);
      expect(schedule.lastStepOnlyOn(_oct21), isNull);
      await _go(tester, AppRoutes.home);
      await _openDay(tester);
      expect(_undoEnabled(tester), isFalse);
      expect(await _stored(tester), isEmpty);
      expect(await _records(tester, swap.id), 0);
      expect(await _persisted(tester), _both);
    });

    testWidgets('does not revert an edit made while applying', (tester) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      final container = _container(tester);
      final saving = container
          .read(swapLedgerProvider.notifier)
          .save(swap.copyWith(note: 'Con nota'), apply: true);
      await _settle(tester);
      expect(await saving, isNotNull);
      expect(_ids(tester), const ['afternoon']);

      final schedule = container.read(scheduleControllerProvider.notifier);
      expect(schedule.lastStepOnlyOn(_oct21), isNull);
      await _go(tester, AppRoutes.home);
      await _openDay(tester);
      expect(_undoEnabled(tester), isFalse);
      expect((await _stored(tester)).single.note, 'Con nota');
      expect(_ids(tester), const ['afternoon']);
    });
  });

  testWidgets('a sheet closed while it saves does not close the day detail', (
    tester,
  ) async {
    await pumpCalendar(tester, size: const Size(390, 1600));
    await _openDay(tester);
    await revealDayControl(tester, 'day-swap-add');
    await tester.tap(_key('day-swap-add'));
    await _settle(tester);
    await tester.enterText(_key('swap-field-colleague'), 'Raúl');
    await tester.ensureVisible(_key('swap-given-morning'));
    await tester.tap(_key('swap-given-morning'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('swap-save'));
    await tester.pumpAndSettle();
    expect(_key('day-undo'), findsOneWidget);

    // «Guardar», and the person closes the sheet before the write ends.
    await tester.tap(_key('swap-save'));
    Navigator.of(tester.element(find.byType(SwapSheet))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(SwapSheet), findsNothing);
    await _settle(tester);
    // The change was saved, and the day detail under the sheet is still up.
    expect(await _stored(tester), hasLength(1));
    expect(_key('day-undo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('m3: the swap notice and the page that said it', () {
    testWidgets('applied from the month, it is compact and leaves with it', (
      tester,
    ) async {
      const size = Size(330, 740);
      await pumpCalendar(tester, size: size, textScale: 1.5);
      await _saveFromMonth(tester);
      expect(find.text('Guardado y aplicado a tu cuadrante'), findsOneWidget);
      expect(_ids(tester), const ['afternoon']);

      final rect = tester.getRect(find.byType(SnackBar));
      // ignore: avoid_print
      print('month notice x1.5 height ${rect.height} of ${size.height}');
      expect(rect.height, lessThanOrEqualTo(size.height * 0.25));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(size.width));
      await _closeDaySheet(tester);
      expect(find.text('Deshacer').hitTestable(), findsOneWidget);

      // Going to the book (Ajustes › Cambios de turno) leaves the month.
      await _push(tester, AppRoutes.swaps);
      await tester.pumpAndSettle();
      expect(find.text('Guardado y aplicado a tu cuadrante'), findsNothing);
      expect(find.text('Deshacer'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('saved from the day detail, the notice is not hidden by it', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 844));
      await _saveFromMonth(tester);
      expect(_ids(tester), const ['afternoon']);
      // The day detail left with the sheet of the change: the notice and its
      // «Deshacer» are on the page, within reach (iOS 1.4.0 QA, F1).
      expect(_key('day-undo'), findsNothing);
      expect(find.text('Guardado y aplicado a tu cuadrante'), findsOneWidget);
      expect(find.text('Deshacer').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Deshacer'));
      await _settle(tester);
      expect(_ids(tester), _both);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the «Deshacer» of a notice still works while it is up', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(330, 740), textScale: 1.5);
      await _saveFromMonth(tester);
      expect(_ids(tester), const ['afternoon']);
      await _closeDaySheet(tester);
      await tester.tap(find.text('Deshacer'));
      await _settle(tester);
      expect(_ids(tester), _both);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a notice of the book leaves with the book', (tester) async {
      await pumpCalendar(tester, size: const Size(330, 740), textScale: 1.5);
      final swap = await _register(tester);
      await _applyFromBook(tester, swap);
      final rect = tester.getRect(find.byType(SnackBar));
      expect(rect.height, lessThanOrEqualTo(740 * 0.25));

      await _go(tester, AppRoutes.home);
      await tester.pumpAndSettle();
      expect(find.text('Cambio aplicado al cuadrante'), findsNothing);
      expect(find.text('Deshacer'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a write that ends after leaving shows nothing', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      await _go(tester, AppRoutes.swaps);
      final apply = _key('swap-apply-${swap.id}');
      await tester.ensureVisible(apply);
      await tester.pumpAndSettle();
      // Tap, and go back before the database has answered.
      await tester.tap(apply);
      _container(tester).read(routerProvider).go(AppRoutes.home);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await _settle(tester);
      // The change was applied (the write is not cancelled) but the notice
      // of the book does not turn up on the month.
      expect(_ids(tester), const ['afternoon']);
      expect(find.text('Cambio aplicado al cuadrante'), findsNothing);
      expect(find.text('Deshacer'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaving does not take down the notice of another page', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      await _applyFromBook(tester, swap);
      final container = _container(tester);
      final messenger = ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold).first),
      );
      final cover = container.read(snackBarCoverProvider.notifier);
      // Another page's notice turns up in the same frame the book is left,
      // before the book's own notice is taken down.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showTrackedSnackBarAfter(
          cover,
          messenger: messenger,
          clearance: 100,
          content: const Text('Aviso de otra pantalla'),
        );
      });
      container.read(routerProvider).go(AppRoutes.home);
      await tester.pump();
      await _settle(tester);
      expect(find.text('Aviso de otra pantalla'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a write that ends over the same page opened again shows '
        'nothing there', (tester) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      final swap = await _register(tester);
      final router = _container(tester).read(routerProvider);
      await _push(tester, AppRoutes.settings);
      await _push(tester, AppRoutes.swaps);
      final apply = _key('swap-apply-${swap.id}');
      await tester.ensureVisible(apply);
      await tester.pumpAndSettle();
      // Tap «Aplicar», go back to Ajustes and open the book again (same
      // address, same depth, another page) before the write is answered.
      await tester.tap(apply);
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      unawaited(router.push<void>(AppRoutes.swaps));
      await tester.pump();
      await _settle(tester);
      expect(_ids(tester), const ['afternoon']);
      expect(find.text('Cambio aplicado al cuadrante'), findsNothing);
      expect(find.text('Deshacer'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a notice that is still queued behind another leaves with its '
        'page', (tester) async {
      await pumpCalendar(tester, size: const Size(390, 1600));
      await _go(tester, AppRoutes.swaps);
      final page = tester.element(find.byType(SwapsScreen));
      final messenger = ScaffoldMessenger.of(page);
      final owner = SnackBarOwner.maybeOf(page);
      expect(owner, isNotNull);
      // A is on its way in when B (the book's) is said, and the book is left
      // while A goes out.
      showSwapNotice(messenger, 'Aviso A');
      await tester.pump(const Duration(milliseconds: 100));
      showSwapNotice(messenger, 'Aviso B', owner: owner);
      await tester.pump(const Duration(milliseconds: 16));
      // B is the one being shown at once, not queued behind A's exit: that is
      // what lets its page take it down.
      expect(find.text('Aviso A'), findsNothing);
      expect(find.text('Aviso B'), findsOneWidget);
      _container(tester).read(routerProvider).go(AppRoutes.home);
      await tester.pump();
      await _settle(tester);
      await tester.pumpAndSettle();
      expect(find.text('Aviso B'), findsNothing);
      expect(find.text('Aviso A'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final (scale, share) in [(1.5, 0.25), (2.0, 0.4)]) {
      testWidgets('the book notice stays compact at text x$scale on 330 dp', (
        tester,
      ) async {
        const size = Size(330, 740);
        await pumpCalendar(tester, size: size, textScale: scale);
        final swap = await _register(tester);
        await _applyFromBook(tester, swap);
        final rect = tester.getRect(find.byType(SnackBar));
        expect(rect.height, lessThanOrEqualTo(size.height * share));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
        expect(find.text('Deshacer').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
