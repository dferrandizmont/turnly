import 'dart:async';

import '../../schedule/domain/schedule_domain.dart';
import '../data/alarm_scheduler.dart';
import '../domain/alarm_planner.dart';
import '../domain/alarm_settings.dart';
import '../domain/alarm_strings.dart';
import 'alarm_renewal.dart';

/// Keeps the alarms on the device equal to the plan for the current schedule
/// and settings.
///
/// - [resync] runs now; [requestResync] waits [debounce] of quiet first (the
///   calendar emits a change for every day painted).
/// - Runs are serialised and coalesced: while one is in flight, further
///   requests only mark it dirty and it runs once more, so a burst of changes
///   costs at most two reschedules.
/// - Without permission nothing is scheduled (and what was is cancelled);
///   it is picked up on the next resume.
/// - The plan includes the renewal notice when it is due
///   (`planAlarmSchedule`, A1); [lastPlan] and [plans] tell what was handed
///   to the scheduler (the «Avisos programados hasta…» line), and [renewal]
///   keeps the background renewal registered while the shift alarms are on.
/// - A run that fails leaves no [lastPlan] and sets [failed]: the device may
///   not hold what the schedule says, and the screens must not promise it.
class AlarmSync {
  AlarmSync({
    required this.scheduler,
    required this.loadSettings,
    required this.readSchedule,
    required this.now,
    this.strings,
    this.debounce = const Duration(seconds: 1),
    this.onError,
    this.renewal,
  });

  final AlarmScheduler scheduler;
  final Future<AlarmSettings> Function() loadSettings;
  final FutureOr<Schedule> Function() readSchedule;
  final DateTime Function() now;
  final Duration debounce;

  /// Called with errors of a run (it never stops later runs).
  final void Function(Object error, StackTrace stack)? onError;

  /// Registers or cancels the background renewal after every run (A1).
  final AlarmRenewalRegistrar? renewal;

  /// The plan of the last run that reached the scheduler, or null before
  /// the first one. Empty when the permission is missing.
  AlarmPlan? get lastPlan => _lastPlan;
  AlarmPlan? _lastPlan;

  /// Emits [lastPlan] every time a run hands a plan to the scheduler.
  Stream<AlarmPlan> get plans => _plans.stream;
  final StreamController<AlarmPlan> _plans = StreamController.broadcast();

  /// Whether the last run failed, for instance because the system refused an
  /// alarm. The next run that works clears it.
  bool get failed => _failed;
  bool _failed = false;

  /// Emits [failed] every time a run ends, well or not.
  Stream<bool> get results => _results.stream;
  final StreamController<bool> _results = StreamController.broadcast();

  /// Texts of the current locale. Until they are set (the host sets them as
  /// soon as it has a context) runs wait; setting them triggers a resync.
  AlarmStrings? strings;

  Timer? _timer;
  Future<void>? _loop;
  bool _dirty = false;
  bool _disposed = false;
  bool _paused = false;

  /// Stops triggers and drains an in-flight pass before destructive cleanup.
  Future<void> pause() async {
    _paused = true;
    _timer?.cancel();
    _timer = null;
    await _loop;
  }

  void resume() => _paused = false;

  /// Number of runs that reached the scheduler (for tests and diagnostics).
  int runs = 0;

  /// Debounced: the plan is recomputed [debounce] after the last call.
  void requestResync() {
    if (_disposed || _paused) return;
    _timer?.cancel();
    _timer = Timer(debounce, () {
      _timer = null;
      unawaited(resync());
    });
  }

  /// Completes when the (possibly coalesced) schedule is up to date.
  Future<void> resync() {
    if (_disposed || _paused) return Future.value();
    _timer?.cancel();
    _timer = null;
    _dirty = true;
    return _loop ??= _run();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _timer = null;
    unawaited(_plans.close());
    unawaited(_results.close());
  }

  Future<void> _run() async {
    await null; // never complete synchronously (see `_loop = null` below)
    try {
      while (_dirty && !_disposed && !_paused) {
        _dirty = false;
        try {
          await _once();
        } catch (error, stack) {
          // A failed run must not stop later ones; the next change retries.
          // Once disposed nobody is left to report to.
          if (!_disposed) {
            _lastPlan = null;
            _finished(failed: true);
            onError?.call(error, stack);
          }
        }
      }
    } finally {
      _loop = null;
    }
  }

  void _finished({required bool failed}) {
    _failed = failed;
    if (!_results.isClosed) _results.add(failed);
  }

  Future<void> _once() async {
    final texts = strings;
    if (texts == null) return;
    final settings = await loadSettings();
    if (_disposed || _paused) return;

    // Texts first: the iOS notification actions take their labels from them
    // when the plugin is initialized.
    await scheduler.configure(texts);
    await scheduler.initialize();

    final permission = await scheduler.permissionStatus();
    final granted = permission == AlarmPermission.granted;
    final plan = granted
        ? planAlarmSchedule(
            schedule: await readSchedule(),
            settings: settings,
            now: now(),
            strings: texts,
            location: await scheduler.planningZone(),
          )
        : AlarmPlan.empty;
    if (_disposed || _paused) return;
    runs++;
    await scheduler.replaceAll(plan.toSchedule);
    _lastPlan = plan;
    if (!_plans.isClosed) _plans.add(plan);
    _finished(failed: false);
    // A snoozed alarm survives a resync (it is not part of the plan), but
    // not turning the alarms off or losing the permission.
    if (!granted || !settings.anyActive) await scheduler.cancelSnoozes();
    // The background renewal follows the switches, not the permission: a
    // run without it does nothing, and the permission may come back.
    final registrar = renewal;
    if (registrar != null && !_disposed && !_paused) {
      try {
        await registrar.setEnabled(settings.anyActive);
      } catch (error, stack) {
        if (!_disposed) onError?.call(error, stack);
      }
    }
  }
}
