import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../application/outside_backup_providers.dart';
import '../domain/outside_backup.dart';

/// «Última copia fuera del móvil: hace 40 días», or «Aún no has guardado
/// ninguna copia fuera del móvil». The one fixed line of Ajustes and Copia de
/// seguridad; `null` while the date of the last export is still being read.
String? outsideBackupLine(WidgetRef ref, AppLocalizations l10n) {
  final copies = ref.watch(outsideBackupProvider);
  if (copies == null) return null;
  final days = copies.daysSince(ref.watch(minuteClockProvider));
  return days == null ? l10n.backupOutsideNone : l10n.backupOutsideLast(days);
}

/// «14 días», «30 días», «60 días» or «Nunca».
String outsideThresholdLabel(
  AppLocalizations l10n,
  OutsideBackupThreshold threshold,
) {
  final days = threshold.days;
  return days == null
      ? l10n.backupReminderNever
      : l10n.backupReminderDays(days);
}
