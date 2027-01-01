import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> kSvgAssets = [
  'assets/svg/goblin_mascot.svg',
  'assets/svg/goblin_head.svg',
  'assets/svg/goblin_icon_background.svg',
  'assets/svg/d20.svg',
  'assets/svg/quill_scroll.svg',
  'assets/svg/potion.svg',
  'assets/svg/shield.svg',
  'assets/svg/sword.svg',
  'assets/svg/empty_goblin.svg',
  'assets/svg/glyph_rogue.svg',
  'assets/svg/glyph_warlock.svg',
  'assets/svg/glyph_bard.svg',
  'assets/svg/glyph_cleric.svg',
];

void main() {
  group('svg assets render', () {
    for (final path in kSvgAssets) {
      testWidgets('$path renders without exception', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SvgPicture.asset(path, width: 48, height: 48),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SvgPicture), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('svg assets are plain hand-authored vector art', () {
    for (final path in kSvgAssets) {
      final source = File(path).readAsStringSync();
      final lower = source.toLowerCase();
      expect(source, contains('<svg'), reason: path);
      expect(source, isNot(contains('<image')), reason: path);
      expect(source, isNot(contains('<text')), reason: path);
      expect(source, isNot(contains('<style')), reason: path);
      expect(lower, isNot(contains('wizards')), reason: path);
      expect(lower, isNot(contains('wotc')), reason: path);
    }
  });
}