import 'package:cuadrante/features/schedule/domain/schedule_domain.dart';
import 'package:cuadrante/features/swaps/domain/shift_swap.dart';
import 'package:cuadrante/features/swaps/domain/swap_application.dart';
import 'package:flutter_test/flutter_test.dart';

// QA 1.3.1 m8: the «Deshacer» of a day may undo a swap step only when it is
// the application of that one day (`SwapChange.onlyTouches`).

const _oct21 = CivilDate(2026, 10, 21);
const _oct24 = CivilDate(2026, 10, 24);

SwapApplicationRecord _record(CivilDate date, {List<String>? previous}) =>
    SwapApplicationRecord(
      swapId: 's1',
      date: date,
      previousShiftTypeIds: previous ?? const ['morning'],
      createdAt: 1,
      appliedOverride: (shiftTypeIds: const ['afternoon']),
    );

ShiftSwap _swap({String? note}) => ShiftSwap(
  id: 's1',
  calendarId: 'main',
  colleague: 'Marta',
  date: _oct21,
  direction: SwapDirection.theyOwe,
  note: note,
  createdAt: 1,
  updatedAt: 1,
);

void main() {
  test('applying the swap on that one day only touches that day', () {
    final step = SwapChange(
      swapId: 's1',
      before: const [],
      after: [_record(_oct21)],
    );
    expect(step.onlyTouches(_oct21), isTrue);
    expect(step.inverse().onlyTouches(_oct21), isTrue);
    // For a day the step does not change it is not the day's undo.
    expect(step.onlyTouches(_oct24), isFalse);
  });

  test('records of other days that stay as they are do not matter', () {
    final step = SwapChange(
      swapId: 's1',
      before: [_record(_oct24)],
      after: [_record(_oct24), _record(_oct21)],
    );
    expect(step.onlyTouches(_oct21), isTrue);
  });

  test('a record added, dropped or changed on another day does not count', () {
    final added = SwapChange(
      swapId: 's1',
      before: const [],
      after: [_record(_oct21), _record(_oct24)],
    );
    expect(added.onlyTouches(_oct21), isFalse);
    final dropped = SwapChange(
      swapId: 's1',
      before: [_record(_oct21), _record(_oct24)],
      after: [_record(_oct21)],
    );
    expect(dropped.onlyTouches(_oct21), isFalse);
    final changed = SwapChange(
      swapId: 's1',
      before: [_record(_oct21), _record(_oct24)],
      after: [
        _record(_oct21),
        _record(_oct24, previous: const ['rest']),
      ],
    );
    expect(changed.onlyTouches(_oct21), isFalse);
  });

  test('a step that edits or removes the swap is never the day undo', () {
    final edited = SwapChange(
      swapId: 's1',
      before: const [],
      after: [_record(_oct21)],
      definition: (before: _swap(), after: _swap(note: 'nota')),
    );
    expect(edited.onlyTouches(_oct21), isFalse);
    final removed = SwapChange(
      swapId: 's1',
      before: [_record(_oct21)],
      after: const [],
      definition: (before: _swap(), after: null),
    );
    expect(removed.onlyTouches(_oct21), isFalse);
    expect(removed.inverse().onlyTouches(_oct21), isFalse);
  });
}
