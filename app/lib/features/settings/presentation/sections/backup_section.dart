import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/icons/settings_icons.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/router.dart';
import '../../../backup/application/backup_providers.dart';
import '../../../backup/presentation/backup_format.dart' show BackupIcons;
import '../../../backup/presentation/outside_backup_text.dart';
import '../settings_widgets.dart';

/// «Copias y cambio de móvil» (design 6A): the backup, with the copy outside
/// the phone at the right. Moving to another phone is done from the same
/// screen (export a file, import it on the new phone). When the last
/// automatic copy failed, a notice of its own comes under the row.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final failing = ref.watch(
      autoBackupStatusProvider.select((s) => s.failing),
    );
    return SettingsSection(
      title: l10n.settingsSectionBackup,
      children: [
        const BackupSettingsRow(),
        if (failing)
          SettingsRow(
            key: const ValueKey('settings-backup-failing'),
            icon: BackupIcons.warning,
            title: l10n.backupUiStatusFailedTitle,
            destructive: true,
            onTap: () => context.push(AppRoutes.settingsBackup),
          ),
      ],
    );
  }
}

/// The «Copia de seguridad» row: always «Última copia fuera del móvil: hace
/// 40 días» or «Aún no has guardado ninguna copia fuera del móvil» (the copy
/// that saves you is the one outside the phone; it replaces the old «Última:
/// ayer a las 22:14, comprobada», which the screen of the backup keeps), and,
/// while the date is still being read, what the screen holds. The failure of
/// the last automatic copy never takes the line's place.
class BackupSettingsRow extends ConsumerWidget {
  const BackupSettingsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SettingsRow(
      key: const ValueKey('settings-backup'),
      icon: SettingsIcons.backup,
      title: l10n.settingsBackupTitle,
      subtitle: outsideBackupLine(ref, l10n) ?? l10n.backupUiRowSubtitle,
      onTap: () => context.push(AppRoutes.settingsBackup),
    );
  }
}
