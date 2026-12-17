import 'package:cuadrante/core/widgets/keyboard_done_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';

// 1.4.0 QA, Android F3: the money sheets of Ajustes (closing day, overtime
// cap) in landscape and at large text, with the keyboard up: the field, and
// what is needed to save, must be reachable above the keyboard.
void main() {
  Finder key(String k) => find.byKey(ValueKey(k));

  for (final (size, scale, keyboard, name) in [
    (const Size(390, 844), 1.0, 300.0, 'portrait, text 1.0'),
    (const Size(390, 844), 1.3, 300.0, 'portrait, text 1.3'),
    (const Size(844, 390), 1.0, 190.0, 'landscape, text 1.0'),
    (const Size(844, 390), 1.3, 190.0, 'landscape, text 1.3'),
  ]) {
    for (final (opener, field, save) in [
      ('settings-closing-day', 'closing-day-field', 'closing-day-save'),
      ('settings-overtime-cap', 'overtime-cap-field', 'overtime-cap-save'),
    ]) {
      testWidgets('$opener sheet, $name: field and save above the keyboard', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        final app = await AppUnderTest.pump(tester, size: size);
        await app.openSettings();
        await tester.ensureVisible(key(opener));
        await tester.pumpAndSettle();
        // The keyboard rises as the sheet opens (the field has the focus).
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
        addTearDown(tester.view.resetViewInsets);
        await tester.tap(key(opener));
        await tester.pumpAndSettle();
        // The sheet brings the field above the keyboard once it settles.
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // The cap field does not take the focus by itself: a tap does.
        if (opener == 'settings-overtime-cap') {
          await tester.ensureVisible(key(field));
          await tester.pumpAndSettle();
          await tester.tap(key(field));
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();
        }
        final visibleBottom = size.height - keyboard;
        final box = tester.getRect(key(field));
        expect(box.top, greaterThanOrEqualTo(0), reason: 'field top');
        expect(
          box.bottom,
          lessThanOrEqualTo(visibleBottom),
          reason: 'field bottom $box over the keyboard at $visibleBottom',
        );

        // The save button is within reach: scrolling the sheet brings it
        // above the Done bar of the number pad, which is above the keyboard.
        final scroll = find
            .descendant(
              of: find.byType(BottomSheet),
              matching: find.byType(SingleChildScrollView),
            )
            .first;
        final reachable = visibleBottom - KeyboardDoneBar.height;
        for (var i = 0; i < 20; i++) {
          final r = tester.getRect(key(save));
          if (r.bottom <= reachable && r.top >= 48) break;
          await tester.drag(scroll, const Offset(0, -40));
          await tester.pumpAndSettle();
        }
        final button = tester.getRect(key(save));
        expect(
          button.bottom,
          lessThanOrEqualTo(reachable),
          reason: 'save $button under the keyboard at $visibleBottom',
        );
        expect(
          button.top,
          greaterThanOrEqualTo(48),
          reason: 'save $button above the sheet',
        );
      });
    }
  }
}
