import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/diagnostics/crash_reporting.dart' show redactError;
import '../../../core/l10n/l10n.dart';
import '../../../core/platform/share_origin.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../../../core/widgets/buttons.dart';
import '../application/backup_actions.dart';
import '../application/outside_backup_providers.dart';
import '../domain/outside_backup.dart';
import 'outside_backup_text.dart';

/// The small reminder at the top of the month: «Última copia fuera del móvil:
/// hace 40 días.» with «Guardar copia» and «Ahora no». It shows only when
/// [outsideBackupReminderProvider] says so, sits in the scroll of the month
/// (it never covers the days and never blocks anything), and is gone for a
/// week with «Ahora no». No notification, no dialog, no emoji.
class BackupReminderCard extends ConsumerStatefulWidget {
  const BackupReminderCard({super.key});

  @override
  ConsumerState<BackupReminderCard> createState() => _BackupReminderCardState();
}

class _BackupReminderCardState extends ConsumerState<BackupReminderCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Back in front after a while (the phone slept, a day went by): the minute
  /// timer does not count time asleep, so «today» is read again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(minuteClockProvider);
      ref.invalidate(outsideInstalledOnProvider);
      ref.invalidate(outsideHasDataProvider);
    }
  }

  /// The card slides in and out, it never jumps: what decides it (the
  /// copies, the folder, the data) is read in the background, and when the
  /// answer comes after the month is already on screen the days glide down
  /// instead of being pushed in one frame (1.4.0 QA, Android F2). The width
  /// is kept, so only the height moves.
  @override
  Widget build(BuildContext context) {
    final show = ref.watch(outsideBackupReminderProvider);
    // Only a change of [show] animates (a change of the room it is given, as
    // when a screen is opened over the month, does not).
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: show ? 1 : 0),
      duration: Motion.of(context, Motion.state),
      curve: Motion.curve,
      builder: (context, open, child) => !show && open == 0
          ? const SizedBox.shrink()
          : ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: open,
                child: child,
              ),
            ),
      child: const _ReminderBody(),
    );
  }
}

class _ReminderBody extends ConsumerStatefulWidget {
  const _ReminderBody();

  @override
  ConsumerState<_ReminderBody> createState() => _ReminderBodyState();
}

class _ReminderBodyState extends ConsumerState<_ReminderBody> {
  bool _saving = false;

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final reporter = ref.read(crashReporterProvider);
    final settings = ref.read(outsideBackupSettingsProvider.notifier);
    setState(() => _saving = true);
    try {
      final outcome = await ref.read(backupActionsProvider).exportFile();
      // The platform could not say whether the file left the phone: it is not
      // counted as a copy (the line keeps the true date), but the card does
      // not ask again right now.
      if (outcome == ShareOutcome.unknown) await settings.snooze();
    } catch (error, stack) {
      reporter.record(redactError(error), stack, fatal: false);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(appSnackBar(content: Text(l10n.backupUiExportFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _startSave() {
    // The share sheet of an iPad opens from the card.
    rememberShareOrigin(context);
    _save();
  }

  Future<void> _notNow() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = context.l10n.settingsSaveFailed;
    try {
      await ref.read(outsideBackupSettingsProvider.notifier).snooze();
    } catch (_) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(appSnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final line = outsideBackupLine(ref, l10n);
    if (line == null) return const SizedBox.shrink();
    final text = Text(
      '$line.',
      key: const ValueKey('backup-reminder-text'),
      style: context.type.body,
    );
    final notNow = TextButton(
      key: const ValueKey('backup-reminder-not-now'),
      onPressed: _saving ? null : _notNow,
      style: TextButton.styleFrom(foregroundColor: colors.textSecondary),
      child: Text(l10n.backupReminderNotNow),
    );
    // With large text the two actions do not fit side by side: they stack,
    // «Guardar copia» first, each one on its own line and wide enough to tap.
    final stacked = context.largeText;
    return Padding(
      key: const ValueKey('backup-reminder-card'),
      padding: const EdgeInsets.fromLTRB(Sp.l, Sp.s, Sp.l, 0),
      child: AppCard.tinted(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            text,
            const SizedBox(height: Sp.s),
            if (stacked) ...[
              PrimaryButton(
                key: const ValueKey('backup-reminder-save'),
                label: l10n.backupReminderSave,
                loading: _saving,
                onPressed: _startSave,
              ),
              notNow,
            ] else
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Sp.s,
                runSpacing: Sp.xs,
                children: [
                  notNow,
                  PrimaryButton(
                    key: const ValueKey('backup-reminder-save'),
                    label: l10n.backupReminderSave,
                    loading: _saving,
                    expand: false,
                    onPressed: _startSave,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
