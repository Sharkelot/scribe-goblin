import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scribegoblin_flutter/data/database.dart';
import 'package:scribegoblin_flutter/screens/library_screen.dart';
import 'package:scribegoblin_flutter/theme/app_theme.dart';
import 'package:scribegoblin_flutter/widgets/goblin_art.dart';

double _luminance(Color c) {
  double f(double v) => v <= 0.03928
      ? v / 12.92
      : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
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
                    GoblinArt(asset: art, decorative: true),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('EmptyState scrolls in short viewports without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: scribeGoblinLightTheme,
          home: Scaffold(
            body: SizedBox(
              height: 150,
              width: 640,
              child: EmptyState(
                title: 'No sessions yet',
                message: 'Create a session to get started.',
                action: FilledButton(
                  onPressed: () {},
                  child: const Text('New session'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('No sessions yet'), findsOneWidget);
    });

    testWidgets('EmptyState without action renders no FilledButton', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              title: 'No sessions yet',
              message: 'Tap New session to get started.',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsNothing);
      expect(find.text('New session'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('alignTop EmptyState puts the title near the top', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 731);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              title: 'No sessions yet',
              message: 'Tap New session to get started.',
              alignTop: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('No sessions yet')).dy,
        lessThan(400),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('ScreenHeader with null title renders only the subtitle', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: scribeGoblinLightTheme,
          home: const Scaffold(
            body: ScreenHeader(subtitle: 'x', art: GoblinArtAssets.quillScroll),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Text), findsOneWidget);
      expect(find.text('x'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('sessionSubtitle includes formatted date and duration', () {
      final session = Session(
        id: 1,
        title: 'Chronicle E2E',
        createdAt: DateTime(2026, 12, 31, 9, 5).millisecondsSinceEpoch,
        durationMs: 65000,
        status: 'RECORDED',
        participants: '',
        notesMarkdown: '',
      );
      final subtitle = sessionSubtitle(session);
      expect(subtitle, contains('RECORDED'));
      expect(subtitle, contains('2026-12-31 09:05'));
      expect(subtitle, contains('01:05'));
    });

    test('sessionSubtitle omits duration when zero', () {
      final session = Session(
        id: 2,
        title: 'No duration',
        createdAt: DateTime(2026, 12, 31, 9, 5).millisecondsSinceEpoch,
        durationMs: 0,
        status: 'RECORDED',
        participants: '',
        notesMarkdown: '',
      );
      expect(sessionSubtitle(session), isNot(contains('00:00')));
    });

    testWidgets('ScreenHeader art is decorative and excluded from semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: scribeGoblinLightTheme,
          home: const Scaffold(
            body: ScreenHeader(
              title: 'Your chronicles',
              art: GoblinArtAssets.mascot,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Scribe Goblin art'), findsNothing);
      expect(find.bySemanticsLabel('Your chronicles'), findsOneWidget);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });

    testWidgets('labelled GoblinArt keeps its semantics label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GoblinArt(
              asset: GoblinArtAssets.d20,
              semanticLabel: 'Recording flow',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Recording flow'), findsOneWidget);
      expect(find.byType(SvgPicture), findsOneWidget);
      handle.dispose();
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
