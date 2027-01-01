import 'package:material_ui/material_ui.dart';

/// M3 palette derived from the A2 goblin SVG art pack
/// (`assets/svg/goblin_mascot.svg`, `goblin_icon_background.svg`, gold eyes).
///
/// Source art colours: goblin green `#7A9A6E` / `#A8C495`, deep green
/// `#2F3F31` / `#4E6650`, gold `#C9A227`, parchment `#F2E6C9`, ink
/// `#1E1A16`. The shipped text/button colours are darkened/lightened
/// versions of those so every foreground/background pair used for text
/// passes WCAG AA (>= 4.5:1) in both themes — verified by
/// `test/app_theme_test.dart`, not by eye.
abstract final class ScribeGoblinColors {
  static const Color ink = Color(0xFF1E1A16);
  static const Color parchment = Color(0xFFF2E6C9);
  static const Color lightSurface = Color(0xFFFDF9EE);
  static const Color darkSurface = Color(0xFF2F3F31);
  static const Color greenMid = Color(0xFF7A9A6E);
  static const Color greenLight = Color(0xFFA8C495);
  static const Color greenDeep = Color(0xFF4E6650);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldDark = Color(0xFF8A6D1B);
  static const Color lightOnSurface = Color(0xFF1E1A16);
  static const Color darkOnSurface = Color(0xFFDDE5D8);
}

ColorScheme _lightScheme() => const ColorScheme(
  brightness: Brightness.light,
  primary: ScribeGoblinColors.greenDeep, // white text: 6.29:1
  onPrimary: Colors.white,
  primaryContainer: ScribeGoblinColors.greenLight,
  onPrimaryContainer: ScribeGoblinColors.ink, // 9.05:1
  secondary: ScribeGoblinColors.goldDark, // white text: 4.90:1
  onSecondary: Colors.white,
  secondaryContainer: ScribeGoblinColors.parchment,
  onSecondaryContainer: ScribeGoblinColors.ink, // 13.95:1
  tertiary: Color(0xFF3D5541), // white text: 8.16:1
  onTertiary: Colors.white,
  tertiaryContainer: ScribeGoblinColors.greenLight,
  onTertiaryContainer: ScribeGoblinColors.ink,
  error: Color(0xFFB3261E),
  onError: Colors.white,
  surface: ScribeGoblinColors.lightSurface,
  onSurface: ScribeGoblinColors.lightOnSurface, // 16.44:1
  surfaceContainerHighest: Color(0xFFE7DFC8),
  onSurfaceVariant: Color(0xFF4A4238), // 9.38:1 on lightSurface
  outline: Color(0xFF6E6A5E),
  inverseSurface: ScribeGoblinColors.ink,
  onInverseSurface: ScribeGoblinColors.parchment,
  inversePrimary: ScribeGoblinColors.greenLight,
);

ColorScheme _darkScheme() => const ColorScheme(
  brightness: Brightness.dark,
  primary: ScribeGoblinColors.greenLight, // onPrimary text: 7.82:1
  onPrimary: Color(0xFF1E2A1E), // 7.82:1
  primaryContainer: ScribeGoblinColors.greenDeep,
  onPrimaryContainer: Color(0xFFE8EDE6), // 5.30:1
  secondary: Color(0xFFE9D489), // ink text: 11.73:1
  onSecondary: ScribeGoblinColors.ink,
  secondaryContainer: Color(0xFF6B5512),
  onSecondaryContainer: Color(0xFFF2E6C9),
  tertiary: Color(0xFFA8C495),
  onTertiary: Color(0xFF1E2A1E),
  tertiaryContainer: Color(0xFF3D5541),
  onTertiaryContainer: Color(0xFFDDE5D8),
  error: Color(0xFFF2B8B5),
  onError: Color(0xFF601410),
  surface: ScribeGoblinColors.darkSurface,
  onSurface: ScribeGoblinColors.darkOnSurface, // 8.67:1
  surfaceContainerHighest: Color(0xFF4E6650),
  onSurfaceVariant: Color(0xFFDDE5D8),
  outline: Color(0xFF8FA08E),
  inverseSurface: ScribeGoblinColors.parchment,
  onInverseSurface: ScribeGoblinColors.ink,
  inversePrimary: ScribeGoblinColors.greenDeep,
);

ThemeData _base(ColorScheme scheme) => ThemeData(
  useMaterial3: true,
  colorScheme: scheme,
  scaffoldBackgroundColor: scheme.surface,
  appBarTheme: AppBarTheme(
    backgroundColor: scheme.surface,
    foregroundColor: scheme.onSurface,
    elevation: 0,
    centerTitle: false,
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: scheme.surfaceContainerHighest,
    indicatorColor: scheme.secondaryContainer,
    labelTextStyle: WidgetStatePropertyAll(
      TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
    ),
    iconTheme: WidgetStatePropertyAll(IconThemeData(color: scheme.onSurface)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      minimumSize: const Size(48, 48),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: scheme.primary,
      minimumSize: const Size(48, 48),
    ),
  ),
  iconButtonTheme: const IconButtonThemeData(
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, 48)),
      tapTargetSize: MaterialTapTargetSize.padded,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: const OutlineInputBorder(),
    filled: true,
    fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
  ),
  listTileTheme: ListTileThemeData(
    textColor: scheme.onSurface,
    iconColor: scheme.onSurface,
  ),
);

/// Light M3 theme: parchment surface, deep-green primary, dark gold secondary.
ThemeData get scribeGoblinLightTheme => _base(_lightScheme());

/// Dark M3 theme: deep-green surface, light-green primary, pale-gold secondary.
ThemeData get scribeGoblinDarkTheme => _base(_darkScheme());
