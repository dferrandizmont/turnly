import 'package:cuadrante/app.dart';
import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/core/router.dart';
import 'package:cuadrante/features/settings/application/preferences_controller.dart';
import 'package:cuadrante/features/settings/domain/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import '../calendar/harness.dart';

/// QA 0.12.1, C3: at text x2.0 the four period buttons of the Summary stacked
/// into four full-width rows and the figures started below the first view.
/// They stop growing at the header's size (x1.5) and, where equal columns
/// would still stack (a long name such as Basque «Hiruhilekoa» on 360 dp),
/// the short periods share a row.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeLocale();
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> go(WidgetTester tester, String location) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CuadranteApp)),
    );
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }

  for (final (language, size, scale, maxRows) in [
    (AppLanguage.es, const Size(412, 892), 2.0, 2),
    (AppLanguage.es, const Size(390, 844), 2.0, 2),
    (AppLanguage.es, const Size(360, 780), 2.0, 2),
    (AppLanguage.eu, const Size(360, 780), 1.5, 2),
    (AppLanguage.eu, const Size(360, 780), 2.0, 2),
    (AppLanguage.eu, const Size(320, 640), 1.5, 3),
  ]) {
    testWidgets('${language.name} ${size.width.round()} dp, text x$scale: at '
        'most $maxRows rows of period buttons and the figures start '
        'high', (tester) async {
      await pumpCalendar(
        tester,
        size: size,
        textScale: scale,
        clock: () => DateTime(2026, 11, 12),
        overrides: [
          initialPreferencesProvider.overrideWithValue(
            Preferences(language: language),
          ),
        ],
      );
      await go(tester, '/resumen?mes=2026-11');
      expect(tester.takeException(), isNull);
      final tops = {
        for (final id in ['month', 'quarter', 'year', 'range'])
          tester.getRect(key('summary-mode-$id')).top.round(),
      };
      expect(tops.length, lessThanOrEqualTo(maxRows), reason: '$tops');
      // Where the figures start: the card of «¿Cómo voy?» begins in the
      // upper part of the screen (not under four stacked rows).
      final how = tester.getRect(key('summary-how'));
      expect(
        how.top,
        lessThan(size.height * 0.45),
        reason: 'the figures start at ${how.top} of ${size.height}',
      );
    });
  }
}
