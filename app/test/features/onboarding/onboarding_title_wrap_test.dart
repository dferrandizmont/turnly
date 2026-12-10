import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import '../../support/text_lines.dart';
import 'onboarding_support.dart';

/// F3 of the iOS 1.3.0 QA: at the largest accessibility text size «empiezas?»
/// was wider than the line, so «?» sat alone on a line under «¿Cuándo
/// empiezas». The titles of first use now keep their last word whole.
void main() {
  setUpAll(initializeLocale);
  setUpAll(() async {
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });

  /// The lines the title on screen is laid out on.
  List<String> titleLines(WidgetTester tester) {
    final title = find.descendant(
      of: key('onboarding-title'),
      matching: find.byType(RichText),
    );
    final paragraph = tester.renderObject<RenderParagraph>(title.first);
    expect(
      wrapsOnlyBetweenWords(paragraph),
      isTrue,
      reason: paragraphLines(paragraph).join(' | '),
    );
    return paragraphLines(paragraph);
  }

  for (final width in [320.0, 360.0, 393.0, 430.0]) {
    for (final scale in [1.0, 2.0, 3.1]) {
      testWidgets('«¿Cómo empiezas tu cuadrante?» and «¿Cuándo empiezas?» keep '
          'their last word and «?» together at $width dp, text x$scale', (
        tester,
      ) async {
        final app = await FirstLaunch.open(
          tester,
          size: Size(width, 844),
          textScale: scale,
        );
        expect(app.title, '¿Cómo empiezas tu cuadrante?');
        expect(titleLines(tester), everyElement(isNot('?')));

        await app.chooseRotation();
        await app.tap(key('onboarding-pattern-12h'));
        await app.tap(key('onboarding-next'));
        expect(app.title, '¿Cuándo empiezas?');
        expect(titleLines(tester), everyElement(isNot('?')));
      });
    }
  }
}
