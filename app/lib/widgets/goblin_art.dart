import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Assets from the A2 SVG art pack. All are hand-authored vector art
/// (see `test/svg_assets_test.dart`).
abstract final class GoblinArtAssets {
  static const String mascot = 'assets/svg/goblin_mascot.svg';
  static const String emptyGoblin = 'assets/svg/empty_goblin.svg';
  static const String quillScroll = 'assets/svg/quill_scroll.svg';
  static const String d20 = 'assets/svg/d20.svg';
  static const String potion = 'assets/svg/potion.svg';
}

/// One SVG from the A2 pack. Decorative art is hidden from screen readers;
/// meaningful art must provide a [semanticLabel].
class GoblinArt extends StatelessWidget {
  const GoblinArt({
    super.key,
    required this.asset,
    this.width = 48,
    this.height = 48,
    this.decorative = false,
    this.semanticLabel,
  }) : assert(
         decorative || semanticLabel != null,
         'Provide a semanticLabel or set decorative: true',
       );

  final String asset;
  final double width;
  final double height;
  final bool decorative;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: width,
    height: height,
    semanticsLabel: decorative ? null : semanticLabel,
    excludeFromSemantics: decorative,
  );
}

/// Compact header banner for a screen: art on the left, title and
/// optional subtitle on the right, on the theme's primary container.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    this.title,
    required this.art,
    this.subtitle,
  });

  final String? title;
  final String art;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: scheme.primaryContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GoblinArt(
            asset: art,
            width: 80,
            height: 96,
            decorative: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: (title == null
                            ? Theme.of(context).textTheme.bodyLarge
                            : Theme.of(context).textTheme.bodyMedium)
                        ?.copyWith(color: scheme.onPrimaryContainer),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty-state illustration + copy, used when a list has no entries.
/// Replaces bare centred text so the state reads in both themes.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.art = GoblinArtAssets.emptyGoblin,
    this.action,
    this.alignTop = false,
  });

  final String title;
  final String message;
  final String art;
  final Widget? action;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: alignTop
          ? const EdgeInsets.fromLTRB(24, 16, 24, 96)
          : const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GoblinArt(
            asset: art,
            width: 120,
            height: 120,
            decorative: true,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight
                ? constraints.maxHeight
                : 0,
          ),
          child: alignTop
              ? Align(alignment: Alignment.topCenter, child: content)
              : Center(child: content),
        ),
      ),
    );
  }
}
