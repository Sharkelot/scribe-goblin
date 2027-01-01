import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Primary art: generated raster PNGs (see `test/png_assets_test.dart`).
/// SVG remains for the class-glyph set in `assets/svg/`.
abstract final class GoblinArtAssets {
  static const String mascot = 'assets/png/goblin_mascot.png';
  static const String emptyGoblin = 'assets/png/empty_goblin.png';
  static const String quillScroll = 'assets/png/quill_scroll.png';
  static const String d20 = 'assets/png/d20.png';
  static const String potion = 'assets/svg/potion.svg';
}

/// One art asset. Decorative art is hidden from screen readers;
/// meaningful art must provide a [semanticLabel]. PNGs are drawn with
/// [BoxFit.contain] so a portrait mascot never gets stretched.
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
  Widget build(BuildContext context) {
    if (asset.toLowerCase().endsWith('.svg')) {
      return _SvgArt(
        asset: asset,
        width: width,
        height: height,
        decorative: decorative,
        semanticLabel: semanticLabel,
      );
    }
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: decorative ? null : semanticLabel,
      excludeFromSemantics: decorative,
    );
  }
}

class _SvgArt extends StatelessWidget {
  const _SvgArt({
    required this.asset,
    required this.width,
    required this.height,
    required this.decorative,
    this.semanticLabel,
  });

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
    // Dark banner: the quill/scroll PNG is light parchment on transparent,
    // so a light primaryContainer washes it out in both themes.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      color: scheme.primary,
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
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: (title == null
                            ? Theme.of(context).textTheme.bodyLarge
                            : Theme.of(context).textTheme.bodyMedium)
                        ?.copyWith(color: scheme.onPrimary),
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
            width: 240,
            height: 160,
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
