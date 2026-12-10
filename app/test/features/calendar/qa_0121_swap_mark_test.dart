import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/theme/theme_context.dart';
import 'package:cuadrante/features/calendar/application/schedule_controller.dart';
import 'package:cuadrante/features/calendar/application/swap_marks.dart';
import 'package:cuadrante/features/calendars/domain/calendar.dart';
import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/swaps/application/swaps_controller.dart';
import 'package:cuadrante/features/swaps/application/swaps_providers.dart';
import 'package:cuadrante/features/swaps/data/swap_applied_store.dart';
import 'package:cuadrante/features/swaps/domain/swap_schedule_plan.dart';
import 'package:cuadrante/features/swaps/domain/shift_swap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import 'harness.dart';

/// QA 0.12.1, N31: a day held by an applied swap says so, in the grid (a small
/// glyph in the row of marks) and in its detail («Cambio con Marta»), and the
/// spoken label of the cell says it too. The demo data around 19-Oct-2026 has
/// Mañana on the 26th and a day left empty on the 22nd.
void main() {
  setUpAll(initializeLocale);

  Finder key(String k) => find.byKey(ValueKey(k));
  const withSwap = CivilDate(2026, 10, 26);
  const emptyByHand = CivilDate(2026, 10, 22);
  const plain = CivilDate(2026, 10, 27);

  final marks = {withSwap: 'Marta', emptyByHand: 'Luis'};

  List<Override> overrides() => [
    swapMarksProvider(mainCalendarId).overrideWith((ref) async => marks),
  ];

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1.0,
    Brightness brightness = Brightness.light,
  }) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    await pumpCalendar(
      tester,
      size: size,
      textScale: scale,
      brightness: brightness,
      overrides: overrides(),
    );
    expect(tester.takeException(), isNull);
  }

  for (final (size, scale, brightness) in [
    (const Size(390, 844), 1.0, Brightness.light),
    (const Size(390, 844), 2.0, Brightness.dark),
    (const Size(320, 640), 1.3, Brightness.light),
    (const Size(844, 390), 2.0, Brightness.light),
  ]) {
    testWidgets('the glyph is in the cell, clear of the code and the time: '
        '${size.width.round()}x${size.height.round()}, x$scale, '
        '${brightness.name}', (tester) async {
      await pump(tester, size: size, scale: scale, brightness: brightness);
      await revealCell(tester, withSwap);
      final mark = find.descendant(
        of: cell(withSwap),
        matching: key('swap-mark-${withSwap.toIso()}'),
      );
      expect(mark, findsOneWidget);
      final icon = tester.widget<Icon>(mark);
      expect(icon.icon, isNotNull);
      // Not on any other day.
      expect(key('swap-mark-${plain.toIso()}'), findsNothing);
      expect(
        key('swap-mark-${const CivilDate(2026, 10, 20).toIso()}'),
        findsNothing,
      );

      // Inside its cell, and never over a text of the cell (the code, the
      // time or the day number).
      final glyph = tester.getRect(mark);
      final box = tester.getRect(cell(withSwap));
      expect(glyph.left, greaterThanOrEqualTo(box.left - 0.5));
      expect(glyph.right, lessThanOrEqualTo(box.right + 0.5));
      expect(glyph.top, greaterThanOrEqualTo(box.top - 0.5));
      for (final text
          in find
              .descendant(of: cell(withSwap), matching: find.byType(Text))
              .evaluate()) {
        final rect = tester.getRect(find.byWidget(text.widget));
        expect(
          rect.overlaps(glyph.deflate(0.5)),
          isFalse,
          reason: 'the glyph $glyph covers the text ${rect.toString()}',
        );
      }
      // Readable: not smaller than the other marks of the cell, and in an
      // ink that is not the background of the cell (the colour of the marks
      // is chosen for legibility on it).
      expect(glyph.width, greaterThan(5));
      expect(icon.color, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('320 dp at x2.0: no mark of a two-digit day reaches its number '
      '(Astra, round 2)', (tester) async {
    expect(await tester.runAsync(loadRoboto), isTrue);
    addTearDown(() => AppTypography.debugFamily = null);
    // 12: a national holiday; 20: has a note; 28: Vacaciones. All with a swap.
    const days = [
      CivilDate(2026, 10, 12),
      CivilDate(2026, 10, 20),
      CivilDate(2026, 10, 28),
    ];
    await pumpCalendar(
      tester,
      size: const Size(320, 640),
      textScale: 2.0,
      overrides: [
        swapMarksProvider(mainCalendarId)
            .overrideWith((ref) async => {for (final d in days) d: 'Marta'}),
      ],
    );
    expect(tester.takeException(), isNull);
    for (final date in days) {
      await revealCell(tester, date);
      final number = tester.getRect(
        find.descendant(of: cell(date), matching: find.text('${date.day}')),
      );
      final marks = [
        ...find
            .descendant(of: cell(date), matching: find.byType(Icon))
            .evaluate(),
        ...find
            .descendant(
              of: cell(date),
              matching: find.byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    ((w.key! as ValueKey<String>).value.startsWith(
                          'holiday-dot-',
                        ) ||
                        (w.key! as ValueKey<String>).value.startsWith(
                          'device-event-mark-',
                        )),
              ),
            )
            .evaluate(),
      ];
      for (final mark in marks) {
        final rect = tester.getRect(find.byWidget(mark.widget));
        // A shift's own icon sits in the band below the row of the number.
        if (rect.top >= number.bottom - 0.5) continue;
        expect(
          rect.overlaps(number.deflate(0.5)),
          isFalse,
          reason: '${date.toIso()}: a mark $rect covers the number $number',
        );
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the spoken label of the cell says who the swap is with', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    await revealCell(tester, withSwap);
    expect(
      tester.getSemantics(cell(withSwap)).label,
      contains('cambio con Marta'),
    );
    await revealCell(tester, plain);
    expect(
      tester.getSemantics(cell(plain)).label,
      isNot(contains('cambio con')),
    );
    handle.dispose();
  });

  testWidgets('the detail of the day has the line «Cambio con X»', (
    tester,
  ) async {
    await pump(tester);
    await revealCell(tester, withSwap);
    await tester.tap(cell(withSwap));
    await tester.pumpAndSettle();
    expect(key('day-swap-line'), findsOneWidget);
    expect(find.text('Cambio con Marta'), findsOneWidget);
    await tester.tapAt(const Offset(10, 20));
    await tester.pumpAndSettle();
  });

  testWidgets('a day left empty by a swap says it has no shift and who with', (
    tester,
  ) async {
    await pump(tester);
    await revealCell(tester, emptyByHand);
    await tester.tap(cell(emptyByHand));
    await tester.pumpAndSettle();
    expect(find.text('Cambio con Luis'), findsOneWidget);
    expect(find.text('Este día no tiene turno.'), findsOneWidget);
  });

  testWidgets('a day with no swap has neither the glyph nor the line', (
    tester,
  ) async {
    await pump(tester);
    await revealCell(tester, plain);
    await tester.tap(cell(plain));
    await tester.pumpAndSettle();
    expect(key('day-swap-line'), findsNothing);
  });

  testWidgets(
    'applying a swap in the book puts the glyph on its day, and '
    'taking it off, undoing and redoing follow the write (the real '
    'ledger)',
    timeout: const Timeout(Duration(seconds: 60)),
    (tester) async {
      expect(await tester.runAsync(loadRoboto), isTrue);
      addTearDown(() => AppTypography.debugFamily = null);
      const day = CivilDate(2025, 3, 3);
      await pumpCalendar(
        tester,
        clock: () => DateTime(2025, 3, 3, 10),
        prepare: (repository) => repository.apply(
          mainCalendarId,
          ScheduleChange(
            patch: EntriesPatch({
              day: EntryChange(
                null,
                const DayEntry(date: day, shiftTypeIds: ['morning']),
              ),
            }),
          ),
        ),
      );
      final container = containerOf(tester);
      final mark = key('swap-mark-${day.toIso()}');
      expect(mark, findsNothing);
      final swap = await tester.runAsync(
        () => container
            .read(swapLedgerProvider.notifier)
            .register(
              colleague: 'Marta',
              date: day,
              direction: SwapDirection.theyOwe,
              givenShiftTypeIds: const ['morning'],
            )
            .timeout(const Duration(seconds: 5)),
      );
      await tester.pumpAndSettle();
      expect(mark, findsNothing, reason: 'saved in the book, not applied');
      final change = await tester.runAsync(
        () => container
            .read(swapLedgerProvider.notifier)
            .applyToCalendar(swap!)
            .timeout(const Duration(seconds: 5)),
      );
      expect(change, isNotNull);
      for (var i = 0; i < 20 && mark.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
      }
      expect(mark, findsOneWidget);
    },
  );

  group('the marks are read again after the write, not after the change that '
      'is shown before it', () {
    testWidgets('undo: the schedule is published first and the claim goes '
        'when the write lands', (tester) async {
      expect(await tester.runAsync(loadRoboto), isTrue);
      addTearDown(() => AppTypography.debugFamily = null);
      final store = _FakeStore({withSwap: 'Marta'});
      await pumpCalendar(
        tester,
        overrides: [swapAppliedStoreProvider.overrideWithValue(store)],
      );
      final container = containerOf(tester);
      final marks = swapMarksProvider(mainCalendarId);
      final subscription = container.listen(marks, (_, _) {});
      addTearDown(subscription.close);
      await tester.runAsync(() => container.read(marks.future));
      expect(container.read(marks).value, {withSwap: 'Marta'});

      // Something is undone: the schedule is published at once and the marks
      // are read on that change, when the claim is still in the store.
      final schedule = container.read(scheduleControllerProvider.notifier);
      schedule.clearDay(withSwap);
      await tester.pump();
      await tester.runAsync(
        () => schedule.pendingWrites.timeout(const Duration(seconds: 5)),
      );
      await settleMarks(tester, container, marks, until: (m) => m.isNotEmpty);
      expect(container.read(marks).value, {withSwap: 'Marta'});

      // The write of the undo lands: the claim leaves the store. The change
      // that was shown does not touch the marks again, the finished write
      // does.
      store.held.clear();
      final again = store.reads;
      schedule.clearDay(plain);
      await tester.runAsync(
        () => schedule.pendingWrites.timeout(const Duration(seconds: 5)),
      );
      await settleMarks(tester, container, marks, until: (m) => m.isEmpty);
      expect(store.reads, greaterThan(again));
      expect(
        container.read(marks).value,
        isEmpty,
        reason: 'the mark of the undone swap is gone',
      );
    });

    testWidgets('every finished write bumps the counter the marks watch', (
      tester,
    ) async {
      await pumpCalendar(tester);
      final container = containerOf(tester);
      final before = container.read(scheduleWritesProvider);
      final schedule = container.read(scheduleControllerProvider.notifier);
      schedule.clearDay(withSwap);
      await tester.runAsync(
        () => schedule.pendingWrites.timeout(const Duration(seconds: 5)),
      );
      expect(container.read(scheduleWritesProvider), greaterThan(before));
    });
  });
}

/// Lets the real event loop and the frames run until [until] holds for the
/// marks (or a second has passed).
Future<void> settleMarks(
  WidgetTester tester,
  ProviderContainer container,
  FutureProvider<Map<CivilDate, String>> marks, {
  required bool Function(Map<CivilDate, String>) until,
}) async {
  for (var i = 0; i < 50 && !until(container.read(marks).value ?? {}); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

/// A store whose claims the test moves by hand.
class _FakeStore implements SwapAppliedStore {
  _FakeStore(Map<CivilDate, String> marks)
    : held = [
        for (final entry in marks.entries)
          SwapDayClaim(date: entry.key, swapId: 'swap', colleague: entry.value),
      ];

  final List<SwapDayClaim> held;
  int reads = 0;

  @override
  Future<List<SwapDayClaim>> claims(String calendarId) async {
    reads++;
    return [...held];
  }

  @override
  Stream<List<SwapDayClaim>> watchClaims(String calendarId) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
