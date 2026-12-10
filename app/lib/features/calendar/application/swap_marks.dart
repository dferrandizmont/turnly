import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../schedule/domain/schedule_domain.dart';
import '../../swaps/application/swaps_providers.dart';
import 'schedule_controller.dart';

/// The days of a calendar that an applied shift swap holds, with who the swap
/// is with (QA 0.12.1, N31): the mark of the cell and the line of the day.
///
/// It is read again after every write of the queue has finished
/// ([scheduleWritesProvider]), which is when a swap is applied, edited, taken
/// off the calendar or undone: the schedule is published before its write
/// lands, so reading on that change alone could keep an old mark. It also
/// reads again when the schedule is replaced (a restore). It is a plain read,
/// not a live query: the month grid is on screen all the time and a second
/// open query on the swap tables for every month was not worth it.
final swapMarksProvider = FutureProvider.autoDispose
    .family<Map<CivilDate, String>, String>((ref, calendarId) async {
      ref.watch(scheduleControllerProvider.select((s) => s.schedule));
      ref.watch(scheduleWritesProvider);
      final claims = await ref
          .watch(swapAppliedStoreProvider)
          .claims(calendarId);
      return {for (final claim in claims) claim.date: claim.colleague};
    });

/// The days of a calendar that an applied swap really left empty (the shift
/// was ceded and nothing received), for the strip under the month: such a day
/// is a day off the person chose, not a day with no shift annotated. Read
/// like [swapMarksProvider]. A day where the swap put a shift is never in it,
/// so deleting that shift by hand leaves the day «Sin turno anotado».
final swapEmptiedDaysProvider = FutureProvider.autoDispose
    .family<Set<CivilDate>, String>((ref, calendarId) async {
      ref.watch(scheduleControllerProvider.select((s) => s.schedule));
      ref.watch(scheduleWritesProvider);
      return ref.watch(swapAppliedStoreProvider).emptiedDays(calendarId);
    });
