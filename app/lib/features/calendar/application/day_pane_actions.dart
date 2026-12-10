import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Deshacer» of the day open in the side pane, handed to the date row of the
/// pane (QA 0.12.1, C1b): the detail of the day keeps the history of its own
/// edits, and the date row (`_DateHeader` of the month screen) shows the
/// button next to «Hoy» and the close button, so the pane does not spend a
/// row of its own on them.
@immutable
class DayPaneUndo {
  const DayPaneUndo({
    required this.owner,
    required this.enabled,
    required this.onUndo,
  });

  /// The detail that published it (only it may take it back).
  final Object owner;

  /// There is a step of this day to undo.
  final bool enabled;
  final VoidCallback onUndo;

  @override
  bool operator ==(Object other) =>
      other is DayPaneUndo &&
      other.owner == owner &&
      other.enabled == enabled &&
      other.onUndo == onUndo;

  @override
  int get hashCode => Object.hash(owner, enabled, onUndo);
}

class DayPaneActions extends Notifier<DayPaneUndo?> {
  @override
  DayPaneUndo? build() => null;

  void publish(DayPaneUndo undo) {
    if (!ref.mounted) return;
    state = undo;
  }

  /// Takes the button back, but only if it is still [owner]'s: the detail of
  /// the next day may have published its own already.
  void clearIf(Object owner) {
    if (!ref.mounted) return;
    if (state?.owner == owner) state = null;
  }
}

final dayPaneActionsProvider = NotifierProvider<DayPaneActions, DayPaneUndo?>(
  DayPaneActions.new,
);
