import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scribegoblin_flutter/theme/app_theme.dart';
import 'package:scribegoblin_flutter/widgets/goblin_art.dart';

double _luminance(Color c) {
  double f(double v) => v <= 0.03928
      ? v / 12.92
      : ((v + 0.055) / 1.055) *
            ((v + 0.055) / 1.055) *
            ((v + 0.055) / 1.055) *
            ((v + 0.055) / 1.055);
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final hi = l1 > l2 ? l1 : l2;
  final lo = l1 > l2 ? l2 : l1;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('M3 themes', () {
    for (final entry in {
      'light': scribeGoblinLightTheme,
      'dark': scribeGoblinDarkTheme,
    }.entries) {
      test('${entry.key} theme is Material 3 with paired foregrounds', () {
        final theme = entry.value;
        expect(theme.useMaterial3, isTrue);
        final s = theme.colorScheme;
        expect(
          s.brightness,
          entry.key == 'light' ? Brightness.light : Brightness.dark,
        );
        for (final pair in <(Color, Color)>[
          (s.primary, s.onPrimary),
          (s.primaryContainer, s.onPrimaryContainer),
          (s.secondary, s.onSecondary),
          (s.secondaryContainer, s.onSecondaryContainer),
          (s.tertiary, s.onTertiary),
          (s.surface, s.onSurface),
          (s.surface, s.onSurfaceVariant),
        ]) {
          expect(
            _contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(4.5),
            reason:
                '${entry.key} ${pair.$1} on ${pair.$2} must pass WCAG AA text contrast',
          );
        }
      });

      testWidgets('${entry.key} theme renders header and empty state', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: entry.value,
            home: Scaffold(
              body: Column(
                children: [
                  const ScreenHeader(
                    title: 'Your chronicles',
                    art: GoblinArtAssets.mascot,
                  ),
                  const Expanded(
                    child: EmptyState(
                      title: 'No sessions yet',
                      message: 'Create one to get started.',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Your chronicles'), findsOneWidget);
        expect(find.text('No sessions yet'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('GoblinArt renders mascot, d20 and quill in both themes', (
      tester,
    ) async {
      for (final theme in [scribeGoblinLightTheme, scribeGoblinDarkTheme]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Row(
                children: [
                  for (final art in [
                    GoblinArtAssets.mascot,
                    GoblinArtAssets.d20,
                    GoblinArtAssets.quillScroll,
                  ])
                    GoblinArt(asset: art),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    test('launcher icon config points at rendered A2 art', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('flutter_launcher_icons:'));
      expect(pubspec, contains('adaptive_icon_foreground'));
      expect(pubspec, contains('adaptive_icon_background'));
      expect(pubspec, contains('assets/icon/icon_foreground.png'));
      expect(pubspec, contains('assets/icon/icon_background.png'));
    });
  });
}
