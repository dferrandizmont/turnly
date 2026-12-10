import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../calendar/application/schedule_controller.dart';
import '../../schedule/domain/schedule_domain.dart';
import '../../summary/presentation/summary_format.dart';
import '../application/swaps_controller.dart';
import '../domain/shift_swap.dart';
import '../domain/swap_schedule_plan.dart';

/// A notice of the swap screens, with an action («Deshacer», «Aplicar») when
/// there is something to do about it.
///
/// It is tracked by [snackBarCoverProvider]: the notice floats over the
/// bottom of the book, and the list leaves that room under its last card so
/// «Aplicar al cuadrante» can be scrolled clear of it (QA N33).
///
/// [owner] is the page that began the action (`SnackBarOwner.maybeOf` of its
/// context, taken before waiting for anything): the notice is not shown if
/// that page is no longer on top by now, and it goes away when the page is
/// left. Without one it stays until it goes by itself. The action goes beside
/// the text, so the notice stays short at large text.
void showSwapNotice(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
  SnackBarOwner? owner,
}) {
  if (!messenger.mounted) return;
  final context = messenger.context;
  showTrackedSnackBarAfter(
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(snackBarCoverProvider.notifier),
    messenger: messenger,
    clearance: snackBarClearance(context),
    content: Text(message),
    action: action,
    owner: owner,
    actionOverflowThreshold: kSnackBarActionInlineMax,
  );
}

void showSwapUndoNotice(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  ScheduleController schedule,
  String message,
  ScheduleChange step, {
  SnackBarOwner? owner,
}) => showSwapNotice(
  messenger,
  message,
  owner: owner,
  action: SnackBarAction(
    label: l10n.undo,
    onPressed: () => schedule.undoIfLast(step),
  ),
);

/// The dates whose shift was kept. With [removalRefused] (a «Quitar y
/// devolver» that one date stopped) it also says that the swap is still in
/// the book and that none of its dates were touched.
void showSkippedSwapDays(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  ScheduleController schedule,
  List<CivilDate> days, {
  ScheduleChange? step,
  bool removalRefused = false,
  SnackBarOwner? owner,
}) {
  final message = [
    for (final day in days)
      l10n.swapRestoreSkipped(formatRangeDate(l10n.localeName, day)),
    if (removalRefused) l10n.swapRemoveKept,
  ].join('\n');
  if (step == null) {
    showSwapNotice(messenger, message, owner: owner);
  } else {
    showSwapUndoNotice(messenger, l10n, schedule, message, step, owner: owner);
  }
}

/// Applies the swap from the card or the save notice. An in-flight tap does
/// not replace the notice or its Undo action.
Future<void> applySwapToCalendar({
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required SwapsController controller,
  required ScheduleController schedule,
  required ShiftSwap swap,
  SnackBarOwner? owner,
}) async {
  if (controller.isBusy(swap.id)) return;
  try {
    final step = await controller.applyToCalendar(swap);
    if (!messenger.mounted) return;
    if (step == null) {
      showSwapNotice(messenger, l10n.swapNothingToApply, owner: owner);
    } else {
      showSwapUndoNotice(
        messenger,
        l10n,
        schedule,
        l10n.swapApplied,
        step,
        owner: owner,
      );
    }
  } on SwapApplyConflict catch (conflict) {
    if (messenger.mounted) {
      showSwapNotice(
        messenger,
        swapConflictMessage(l10n, conflict.claim),
        owner: owner,
      );
    }
  } catch (_) {
    if (messenger.mounted) {
      showSwapNotice(messenger, l10n.swapSaveFailed, owner: owner);
    }
  }
}

/// Why a swap cannot be applied: [claim]'s day already holds another one.
String swapConflictMessage(AppLocalizations l10n, SwapDayClaim claim) =>
    l10n.swapApplyConflict(
      formatRangeDate(l10n.localeName, claim.date),
      claim.colleague,
    );

/// True also restores the calendar. False removes the ledger entry only.
Future<bool?> confirmSwapRemoval(
  BuildContext context,
  ShiftSwap swap, {
  required bool hasRecords,
  required bool confirmUnapplied,
}) async {
  final l10n = context.l10n;
  final date = formatRangeDate(l10n.localeName, swap.date);
  if (hasRecords) {
    return showConfirmDialogWithAlternative(
      context,
      title: l10n.swapRemoveTitle,
      body: l10n.swapRemoveAppliedBody,
      confirmLabel: l10n.swapRemoveAndRestore,
      alternativeLabel: l10n.swapRemoveOnly,
      destructive: true,
    );
  }
  if (!confirmUnapplied) return false;
  return await showConfirmDialog(
        context,
        title: l10n.swapRemoveTitle,
        body: l10n.swapRemoveBody(swap.colleague, date),
        confirmLabel: l10n.swapRemoveConfirm,
        destructive: true,
        scrollable: true,
        confirmKey: const ValueKey('swap-remove-confirm'),
      )
      ? false
      : null;
}
