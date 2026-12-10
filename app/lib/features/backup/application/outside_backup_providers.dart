import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/providers.dart';
import '../../review/application/review_providers.dart';
import '../../review/data/review_repository.dart';
import '../../schedule/domain/civil_date.dart';
import '../data/outside_backup_repository.dart';
import '../domain/outside_backup.dart';
import 'folder_backup_providers.dart';

// The notice about the copy outside the phone (docs/copia-de-seguridad.md,
// "Aviso de copia fuera del móvil"): what counts as such a copy, and when the
// month screen reminds the person. The rules are in `domain/outside_backup.dart`.
//
// «Today» is `minuteClockProvider`: the line and the card follow the clock
// (the day rolling over, the end of «Ahora no»), and the card also asks for it
// again when the app comes back to the front (`BackupReminderCard`).

final outsideBackupRepositoryProvider = Provider<OutsideBackupRepository>(
  (ref) => OutsideBackupRepository(ref.watch(appDatabaseProvider)),
);

/// The date of the last hand-made export, the threshold and «Ahora no».
///
/// Every write goes one after another and, once written, the state is what
/// the database holds (never a copy patched in memory), so two quick writes
/// cannot undo each other.
class OutsideBackupSettingsController
    extends AsyncNotifier<OutsideBackupSettings> {
  Future<void> _tail = Future<void>.value();

  @override
  Future<OutsideBackupSettings> build() =>
      ref.watch(outsideBackupRepositoryProvider).load();

  OutsideBackupRepository get _repository =>
      ref.read(outsideBackupRepositoryProvider);

  Future<void> _write(Future<void> Function(OutsideBackupRepository) job) {
    final result = _tail.then((_) async {
      await future;
      await job(_repository);
      state = AsyncData(await _repository.load());
    });
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// An export (share sheet or «Guardar en el móvil») that finished well.
  Future<void> recordExport(DateTime at) =>
      _write((repository) => repository.saveLastExport(at));

  /// The folder copy this phone is about to stop tracking (the person
  /// disconnects the folder or picks another one): its date stays.
  Future<void> recordFolderCopy(DateTime at) =>
      _write((repository) => repository.saveFolderCopy(at));

  Future<void> setThreshold(OutsideBackupThreshold value) =>
      _write((repository) => repository.saveThreshold(value));

  /// «Ahora no»: the reminder stays away for [outsideReminderSnooze].
  Future<void> snooze() {
    final until = outsideReminderSnoozeEnd(ref.read(clockProvider)());
    return _write((repository) => repository.saveSnoozedUntil(until));
  }
}

final outsideBackupSettingsProvider =
    AsyncNotifierProvider<
      OutsideBackupSettingsController,
      OutsideBackupSettings
    >(OutsideBackupSettingsController.new);

/// The copies outside the phone the person holds: the file they exported
/// and, on Android, the folder copy (live, or the last date kept when the
/// folder was disconnected). `null` while any of those dates is still being
/// read: nothing is said, and no card shows, until they are known.
///
/// The folder counts from the later of its last write and its last «up to
/// date» check (`FolderBackupState.lastDoneAt`): the data had not changed
/// since, so the copy in the folder is still the current one.
final outsideBackupProvider = Provider<OutsideBackup?>((ref) {
  final settings = ref.watch(outsideBackupSettingsProvider).value;
  if (settings == null) return null;
  DateTime? folderAt = settings.folderCopyAt;
  if (ref.watch(folderBackupSupportedProvider)) {
    final folder = ref.watch(folderBackupControllerProvider);
    if (!folder.hasValue && !folder.hasError) return null;
    final live = folder.value?.state.lastDoneAt;
    if (live != null && (folderAt == null || live.isAfter(folderAt))) {
      folderAt = live;
    }
  }
  return OutsideBackup(manualAt: settings.lastExportAt, folderAt: folderAt);
});

/// The day the app was first opened on this phone (the review counters),
/// `null` until it is recorded. Read again when the counters are written (a
/// first read that found nothing is corrected) and when the app comes back to
/// the front.
final outsideInstalledOnProvider = FutureProvider<CivilDate?>((ref) async {
  ref.watch(reviewWritesProvider);
  final state = await ReviewRepository(ref.watch(appDatabaseProvider)).load();
  return state.firstLaunch;
});

/// Whether any calendar has anything to lose: a rotation or a day with
/// something on it. Not just the active calendar: with another one open (a
/// new, empty one) the others are still there. It follows the two tables, so
/// deleting the only calendar that held data takes the reminder away, and it
/// is read again when the app comes back to the front.
///
/// Updates are read one event turn after the change, like
/// `autoBackupReadyProvider`: Drift's `select(...).watch()` starts its read
/// synchronously and in widget tests that read can hold the executor in fake
/// time while a multi-write action in `runAsync` waits for it.
final outsideHasDataProvider = StreamProvider<bool>((ref) {
  final db = ref.watch(appDatabaseProvider);
  var disposed = false;
  Timer? deferredRead;
  Completer<void>? pendingTurn;
  ref.onDispose(() {
    disposed = true;
    deferredRead?.cancel();
    final turn = pendingTurn;
    if (turn != null && !turn.isCompleted) turn.complete();
  });

  Future<bool> read() async {
    final rows = await db
        .customSelect(
          'SELECT (EXISTS(SELECT 1 FROM pattern_runs) '
          'OR EXISTS(SELECT 1 FROM day_entries)) AS present',
        )
        .get();
    return rows.isNotEmpty && rows.first.read<int>('present') == 1;
  }

  return (() async* {
    if (disposed) return;
    yield await read();
    if (disposed) return;
    final changes = db.tableUpdates(
      TableUpdateQuery.onAllTables([db.patternRuns, db.dayEntries]),
    );
    await for (final _ in changes) {
      if (disposed) return;
      final turn = Completer<void>();
      pendingTurn = turn;
      deferredRead = Timer(Duration.zero, turn.complete);
      await turn.future;
      deferredRead = null;
      pendingTurn = null;
      if (disposed) return;
      yield await read();
    }
  })();
});

/// Whether the month screen shows its reminder card now.
final outsideBackupReminderProvider = Provider<bool>((ref) {
  final copies = ref.watch(outsideBackupProvider);
  final settings = ref.watch(outsideBackupSettingsProvider).value;
  if (copies == null || settings == null) return false;
  return shouldRemindOutsideBackup(
    copies: copies,
    threshold: settings.threshold,
    now: ref.watch(minuteClockProvider),
    hasData: ref.watch(outsideHasDataProvider).value ?? false,
    installedOn: ref.watch(outsideInstalledOnProvider).value,
    snoozedUntil: settings.snoozedUntil,
  );
});
