import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/widgets/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// 1.4.0 QA, iOS F3: turning the phone on Agenda or Resumen (and back) left
/// the tab as a pushed page: a back arrow and no bottom bar. Turning across
/// the cut-off between one column and two panes changed the widgets above the
/// whole app, which mounted it again and the router forgot how the page was
/// opened.
void main() {
  setUpAll(initializeLocale);

  Finder key(String value) => find.byKey(ValueKey(value));

  /// The hidden month can throw in _DayMarks in landscape (QA C2/m6); each
  /// known exception is consumed, any other still fails.
  Future<void> turn(WidgetTester tester, Size size) async {
    final previous = FlutterError.onError!;
    FlutterError.onError = (details) {
      previous(details);
      if (details.exception is ArgumentError &&
          details.stack.toString().contains('_DayMarks.build')) {
        expect(tester.takeException(), isA<ArgumentError>());
      }
    };
    try {
      tester.view.physicalSize = size * tester.view.devicePixelRatio;
      await tester.pumpAndSettle();
    } finally {
      FlutterError.onError = previous;
    }
  }

  for (final destination in ['open-agenda', 'open-summary', 'open-rotation']) {
    testWidgets('$destination keeps being a tab after turning the phone', (
      tester,
    ) async {
      await pumpCalendar(tester, size: const Size(390, 844));
      addTearDown(tester.view.resetPhysicalSize);
      await tester.tap(key(destination));
      await tester.pumpAndSettle();
      expect(key('month-nav-bar'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await turn(tester, const Size(844, 390));
      expect(key('month-nav-rail'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);

      await turn(tester, const Size(390, 844));
      expect(key('month-nav-bar'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });
  }

  testWidgets(
    'the title of a tab lines up with the page, not the screen edge',
    (tester) async {
      await pumpCalendar(tester, size: const Size(390, 844));
      await tester.tap(key('open-agenda'));
      await tester.pumpAndSettle();
      expect(find.byType(BackButton), findsNothing);
      final title = find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Agenda'),
      );
      // Sp.page (20): where the search field and the rest of the page start.
      expect(tester.getTopLeft(title).dx, closeTo(20, 0.5));
      final search = tester.getTopLeft(
        find.byKey(const ValueKey('agenda-search')),
      );
      expect(search.dx, closeTo(tester.getTopLeft(title).dx, 4));
    },
  );

  testWidgets('AppSnackBarLayout keeps its child mounted across the cut-off', (
    tester,
  ) async {
    var mounts = 0;
    Widget app(double width) => MediaQuery(
      data: MediaQueryData(size: Size(width, 400)),
      child: MaterialApp(
        home: AppSnackBarLayout(child: _Probe(onMount: () => mounts++)),
      ),
    );
    await tester.pumpWidget(app(390));
    await tester.pumpWidget(app(900));
    await tester.pumpWidget(app(390));
    expect(mounts, 1);
  });
}

class _Probe extends StatefulWidget {
  const _Probe({required this.onMount});

  final VoidCallback onMount;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onMount();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
