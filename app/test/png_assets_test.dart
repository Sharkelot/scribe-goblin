import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scribegoblin_flutter/widgets/goblin_art.dart';

const List<String> kPngAssets = [
  'assets/png/goblin_mascot.png',
  'assets/png/empty_goblin.png',
  'assets/png/d20.png',
  'assets/png/quill_scroll.png',
];

void main() {
  group('png assets', () {
    test('all primary art files exist with an alpha channel', () {
      for (final path in kPngAssets) {
        final bytes = File(path).readAsBytesSync();
        expect(bytes.length, greaterThan(1000), reason: path);
        expect(bytes.sublist(1, 4), [80, 78, 71], reason: path);
      }
    });

    for (final path in kPngAssets) {
      testWidgets('$path renders through GoblinArt', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: GoblinArt(asset: path, width: 80, height: 96, decorative: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Image), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    test('GoblinArtAssets point at the PNG pack', () {
      expect(GoblinArtAssets.mascot, 'assets/png/goblin_mascot.png');
      expect(GoblinArtAssets.emptyGoblin, 'assets/png/empty_goblin.png');
      expect(GoblinArtAssets.d20, 'assets/png/d20.png');
      expect(GoblinArtAssets.quillScroll, 'assets/png/quill_scroll.png');
    });
  });
}