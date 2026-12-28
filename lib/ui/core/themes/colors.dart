import 'package:material_ui/material_ui.dart';

/// Brand colours and the two hand-tuned [ColorScheme]s of
/// `docs/07-design-system.md` §2.
///
/// Brand palette always, on every platform (decision D7): no dynamic colour
/// and no `ColorScheme.fromSeed`. Every role is set explicitly so no role
/// falls back to another one.
abstract final class AppColors {
  /// Ink, the brand dark: `primary` in light, `surfaceContainer` in dark.
  static const ink = Color(0xFF1E2A30);

  /// Cream, the brand paper: `surface` in light, `onSurface` in dark.
  static const cream = Color(0xFFF1EEE8);

  /// Amber, the brand accent: `tertiaryContainer` in both schemes. Never
  /// text or a thin graphic on light surfaces (1.9:1 on cream).
  static const amber = Color(0xFFF2A93B);

  /// Light scheme (§2.2).
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: ink,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD7E4EC),
    onPrimaryContainer: Color(0xFF111D23),
    primaryFixed: Color(0xFFD7E4EC),
    primaryFixedDim: Color(0xFFBBC8D0),
    onPrimaryFixed: Color(0xFF111D23),
    onPrimaryFixedVariant: Color(0xFF3C494F),
    secondary: Color(0xFF595F63),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDEE3E7),
    onSecondaryContainer: Color(0xFF171C20),
    secondaryFixed: Color(0xFFDEE3E7),
    secondaryFixedDim: Color(0xFFC2C7CB),
    onSecondaryFixed: Color(0xFF171C20),
    onSecondaryFixedVariant: Color(0xFF42484B),
    tertiary: Color(0xFF835400),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: amber,
    onTertiaryContainer: ink,
    tertiaryFixed: Color(0xFFFFDDB5),
    tertiaryFixedDim: Color(0xFFFFB956),
    onTertiaryFixed: Color(0xFF2A1800),
    onTertiaryFixedVariant: Color(0xFF633F00),
    // Brand error #B3402F one step darker, for 4.5:1 also on dialogs and
    // menus (surfaceContainerHigh: 4.39 -> 4.82).
    error: Color(0xFFAB3A29),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD4),
    onErrorContainer: Color(0xFF731308),
    surface: cream,
    onSurface: ink,
    onSurfaceVariant: Color(0xFF4D575C),
    surfaceDim: Color(0xFFD9D6CE),
    surfaceBright: Color(0xFFF8F6F1),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFAF8F4),
    surfaceContainer: Color(0xFFEBE8E1),
    surfaceContainerHigh: Color(0xFFE5E2DA),
    surfaceContainerHighest: Color(0xFFDFDCD4),
    outline: Color(0xFF737B80),
    outlineVariant: Color(0xFFD6D2C8),
    inverseSurface: ink,
    onInverseSurface: cream,
    inversePrimary: amber,
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );

  /// Dark scheme (§2.3). Fixed roles are the same as in [light].
  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFBBC8D0),
    onPrimary: Color(0xFF263238),
    primaryContainer: Color(0xFF3C494F),
    onPrimaryContainer: Color(0xFFD7E4EC),
    primaryFixed: Color(0xFFD7E4EC),
    primaryFixedDim: Color(0xFFBBC8D0),
    onPrimaryFixed: Color(0xFF111D23),
    onPrimaryFixedVariant: Color(0xFF3C494F),
    secondary: Color(0xFFC2C7CB),
    onSecondary: Color(0xFF2B3135),
    secondaryContainer: Color(0xFF42484B),
    onSecondaryContainer: Color(0xFFDEE3E7),
    secondaryFixed: Color(0xFFDEE3E7),
    secondaryFixedDim: Color(0xFFC2C7CB),
    onSecondaryFixed: Color(0xFF171C20),
    onSecondaryFixedVariant: Color(0xFF42484B),
    tertiary: Color(0xFFFFB956),
    onTertiary: Color(0xFF452B00),
    tertiaryContainer: amber,
    onTertiaryContainer: ink,
    tertiaryFixed: Color(0xFFFFDDB5),
    tertiaryFixedDim: Color(0xFFFFB956),
    onTertiaryFixed: Color(0xFF2A1800),
    onTertiaryFixedVariant: Color(0xFF633F00),
    error: Color(0xFFFFB4A7),
    onError: Color(0xFF660802),
    errorContainer: Color(0xFF862114),
    onErrorContainer: Color(0xFFFFDAD4),
    surface: Color(0xFF0F1A1F),
    onSurface: cream,
    onSurfaceVariant: Color(0xFFC2C7CB),
    surfaceDim: Color(0xFF0F1A1F),
    surfaceBright: Color(0xFF333F45),
    surfaceContainerLowest: Color(0xFF09151B),
    surfaceContainerLow: Color(0xFF172328),
    surfaceContainer: ink,
    surfaceContainerHigh: Color(0xFF263238),
    surfaceContainerHighest: Color(0xFF2F3B41),
    outline: Color(0xFF8C9195),
    outlineVariant: Color(0xFF3A464C),
    inverseSurface: cream,
    onInverseSurface: ink,
    inversePrimary: Color(0xFF835400),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Color(0x00000000),
  );
}
