import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/features/summary/presentation/summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../calendar/harness.dart';

// F6 of the iOS 1.3.0 QA: with a period that has planned days, every group of
// shift types shows «Total del periodo, con lo previsto» under its title, and
// the accessibility tree repeated it once per group. It stays on every group
// for the eye and is read once, on the first. Demo data of the harness around
// Monday 19 October 2026: work shifts and a rest day in October.

/// How many times the accessibility tree says [text], whatever the nodes it
/// is spread over (a merged node can hold it more than once).
int _nodesSaying(WidgetTester tester, String text) {
  var count = 0;
  void visit(SemanticsNode node) {
    count += text.allMatches(node.label).length;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  // ignore: deprecated_member_use
  visit(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
  return count;
}

void main() {
  testWidgets('the note of the period total is read once, shown on every '
      'group', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCalendar(
      tester,
      size: const Size(390, 2600),
      clock: () => DateTime(2026, 10, 19, 12),
    );
    containerOf(tester).read(routerProvider).go('/resumen?mes=2026-10');
    await tester.pumpAndSettle();
    expect(find.byType(SummaryScreen), findsOneWidget);

    const note = 'Total del periodo, con lo previsto';
    // Shown under each group...
    expect(find.text(note).evaluate().length, greaterThanOrEqualTo(2));
    // ...and heard once.
    expect(_nodesSaying(tester, note), 1);
    handle.dispose();
  });
}
