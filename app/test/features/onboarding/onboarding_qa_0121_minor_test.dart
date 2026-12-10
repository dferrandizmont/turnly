import 'package:cuadrante/core/bootstrap/bootstrap.dart';
import 'package:cuadrante/features/backup/application/backup_models.dart';
import 'package:cuadrante/features/backup/application/backup_providers.dart';
import 'package:cuadrante/features/settings/application/preferences_controller.dart';
import 'package:cuadrante/features/settings/domain/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/real_font.dart';
import '../../support/text_lines.dart';
import 'onboarding_support.dart';

/// Minor findings of the 0.12.1 QA in first use (`qa/0.12.1/report-run2.md`):
/// N19 (at 2.0 only «Importar» fit in the first view), N12 (the jobs slid
/// sideways with only an edge showing at 2.0), N14 (choosing a job moved
/// «Crear mi ciclo» under the finger) and N29 (the backup screen of «Recuperar
/// una copia de seguridad» offered the export first).
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeLocale();
    expect(await loadRoboto(), isTrue, reason: 'Roboto from the Flutter SDK');
  });

  Rect rectOf(WidgetTester tester, String id) => tester.getRect(key(id));

  group('N19: the three ways take less height at 2.0', () {
    // With the drawing gone the words get the whole width: at 412 x 892 the
    // «rotation» card went from 386 to 266 dp and «Pintar a mano» from 226 to
    // 190, so the second way starts in the first view with its name and hint.
    for (final size in [const Size(360, 780), const Size(412, 892)]) {
      testWidgets('${size.width.round()} x ${size.height.round()}', (
        tester,
      ) async {
        await FirstLaunch.open(tester, size: size, textScale: 2.0);
        expect(tester.takeException(), isNull);
        final screen = tester.getRect(find.byType(Scaffold).first);
        final rotation = rectOf(tester, 'onboarding-path-rotation');
        final paint = rectOf(tester, 'onboarding-path-paint');
        // A 360 dp phone wraps more: it still gains the width of the drawing.
        expect(
          rotation.height,
          lessThanOrEqualTo(size.width > 400 ? 300 : 420),
        );
        expect(paint.height, lessThanOrEqualTo(size.width > 400 ? 210 : 260));
        // The name of the second way is inside the first view.
        if (size.width > 400) {
          expect(rotation.top + 150, lessThanOrEqualTo(screen.bottom));
        }

        expect(find.text('Usar una rotación'), findsOneWidget);
      });
    }

    testWidgets('a normal phone keeps the drawings', (tester) async {
      await FirstLaunch.open(tester, size: const Size(390, 844));
      final card = key('onboarding-path-rotation');
      final text = tester.getRect(
        find.descendant(of: card, matching: find.text('Usar una rotación')),
      );
      // The drawing is to the left of the name.
      expect(text.left - tester.getRect(card).left, greaterThan(60));
    });
  });

  group('N12: the jobs of the rotation step', () {
    testWidgets('x2.0: they wrap, every job whole inside the screen', (
      tester,
    ) async {
      final app = await FirstLaunch.open(
        tester,
        size: const Size(412, 892),
        textScale: 2.0,
      );
      await app.chooseRotation();
      expect(tester.takeException(), isNull);
      final chips = key('onboarding-profession-chips');
      expect(
        find.descendant(of: chips, matching: find.byType(Wrap)),
        findsNothing,
        reason: 'the chips widget is the Wrap itself',
      );
      expect(tester.widget(chips), isA<Wrap>());
      expect(
        find.descendant(
          of: chips,
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
      for (final name in [
        'nursing',
        'medicine',
        'police',
        'firefighters',
        'industry',
        'security',
        'hospitality',
      ]) {
        final chip = key('onboarding-profession-$name');
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        final rect = tester.getRect(chip);
        expect(rect.left, greaterThanOrEqualTo(0), reason: name);
        expect(rect.right, lessThanOrEqualTo(412.5), reason: name);
      }
    });

    testWidgets('x1.0: they scroll sideways as before', (tester) async {
      final app = await FirstLaunch.open(tester);
      await app.chooseRotation();
      expect(
        tester.widget(key('onboarding-profession-chips')),
        isA<SingleChildScrollView>(),
      );
    });
  });

  group('N14: choosing a job moves nothing', () {
    const jobs = [
      'nursing',
      'medicine',
      'police',
      'firefighters',
      'industry',
      'security',
      'hospitality',
    ];

    for (final (language, size, scale) in [
      (AppLanguage.es, const Size(390, 844), 1.0),
      (AppLanguage.es, const Size(390, 844), 1.5),
      (AppLanguage.es, const Size(390, 844), 2.0),
      (AppLanguage.eu, const Size(360, 780), 1.4),
      (AppLanguage.eu, const Size(360, 780), 2.0),
    ]) {
      testWidgets(
        '${language.name} ${size.width.round()} dp, text x$scale: every job, '
        'chosen or not, keeps its size and «Crear mi ciclo» stays',
        (tester) async {
          final app = await FirstLaunch.open(
            tester,
            size: size,
            textScale: scale,
            overrides: [
              initialPreferencesProvider.overrideWithValue(
                Preferences(language: language),
              ),
            ],
          );
          await app.chooseRotation();
          final wraps = scale >= 1.5;
          final chips = key('onboarding-profession-chips');

          // Every chip, as it is before any job is chosen: its size, and in
          // the wrapped row its place in it.
          Map<String, Rect> shapes() {
            final origin = tester.getTopLeft(chips);
            return {
              for (final job in jobs)
                job: wraps
                    ? tester
                          .getRect(key('onboarding-profession-$job'))
                          .shift(-origin)
                    : (Offset.zero &
                          tester.getSize(key('onboarding-profession-$job'))),
            };
          }

          double gap() =>
              rectOf(tester, 'onboarding-own-cycle-new').top -
              rectOf(tester, 'onboarding-profession-chips').top;

          final before = shapes();
          final none = gap();
          for (final job in jobs) {
            await app.tap(key('onboarding-profession-$job'));
            expect(
              key('onboarding-profession-hours'),
              findsOneWidget,
              reason: job,
            );
            final after = shapes();
            for (final other in jobs) {
              expect(
                after[other],
                before[other],
                reason: 'choosing $job moved or resized $other',
              );
            }
            expect(gap(), closeTo(none, 0.5), reason: 'choosing $job');
            expect(tester.takeException(), isNull);
          }
          // And choosing the same one again to leave none.
          await app.tap(key('onboarding-profession-hospitality'));
          expect(gap(), closeTo(none, 0.5));
        },
      );
    }

    for (final scale in [1.4, 2.0]) {
      testWidgets('eu 360 dp, text x$scale: no job name splits in a word', (
        tester,
      ) async {
        final app = await FirstLaunch.open(
          tester,
          size: const Size(360, 780),
          textScale: scale,
          overrides: [
            initialPreferencesProvider.overrideWithValue(
              const Preferences(language: AppLanguage.eu),
            ),
          ],
        );
        await app.chooseRotation();
        for (final job in jobs) {
          final chip = key('onboarding-profession-$job');
          await tester.ensureVisible(chip);
          await tester.pumpAndSettle();
          for (final element
              in find
                  .descendant(of: chip, matching: find.byType(RichText))
                  .evaluate()) {
            final paragraph = element.renderObject! as RenderParagraph;
            if (paragraph.text.toPlainText().trim().isEmpty) continue;
            expect(
              wrapsOnlyBetweenWords(paragraph),
              isTrue,
              reason: '$job: ${paragraphLines(paragraph).join(' | ')}',
            );
          }
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the gap to «Crear mi ciclo» is the same with no job and '
        'with one', (tester) async {
      final app = await FirstLaunch.open(tester, size: const Size(390, 844));
      await app.chooseRotation();
      double gap() =>
          rectOf(tester, 'onboarding-own-cycle-new').top -
          rectOf(tester, 'onboarding-profession-chips').top;
      final none = gap();
      await app.tap(key('onboarding-profession-nursing'));
      expect(gap(), closeTo(none, 0.5));
      await app.tap(key('onboarding-profession-nursing'));
      expect(gap(), closeTo(none, 0.5));
    });
  });

  group('N29: «Recuperar una copia de seguridad» offers the import first', () {
    // The list of copies is resolved and empty (a new install), not loading:
    // its card is the full state of «no copy yet».
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(390, 844), 2.0),
      (const Size(844, 390), 1.0),
      (const Size(844, 390), 2.0),
    ]) {
      testWidgets('${size.width.round()} x ${size.height.round()}, text '
          'x$scale', (tester) async {
        final app = await FirstLaunch.open(
          tester,
          size: size,
          textScale: scale,
          overrides: [
            backupCopiesProvider.overrideWith((ref) async => <BackupCopy>[]),
          ],
        );
        await tester.ensureVisible(key('onboarding-restore'));
        await tester.pumpAndSettle();
        await tester.tap(key('onboarding-restore'));
        await tester.pumpAndSettle();
        expect(app.taps, 0);
        expect(tester.takeException(), isNull);
        expect(
          key('backup-status'),
          findsOneWidget,
          reason: 'the empty state is up, not a spinner',
        );
        final import = tester.getRect(key('backup-import-first'));
        // Before the state and whole in the first view, with no scrolling.
        expect(
          import.bottom,
          lessThan(tester.getTopLeft(key('backup-status')).dy),
        );
        expect(import.top, greaterThanOrEqualTo(0));
        expect(import.bottom, lessThanOrEqualTo(size.height));
        expect(import.height, greaterThanOrEqualTo(47.5));
        expect(
          tester.getRect(key('backup-import-first')).bottom,
          lessThan(tester.getTopLeft(key('backup-export')).dy),
        );
      });
    }
  });
}
