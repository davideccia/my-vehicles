import 'package:material_ui/material_ui.dart';

/// Type scale of `docs/07-design-system.md` §3: Space Grotesk, weight 500
/// for every M3 role, 600 only for the key figures in [AppTextStyles].
///
/// The bundled font is the variable `SpaceGrotesk-var.ttf` (default instance
/// Light 300), so every style also sets the `wght` axis through
/// `fontVariations`: `fontWeight` alone is not mapped to the axis on every
/// backend.
abstract final class AppTypography {
  /// Font family declared in `pubspec.yaml`.
  static const fontFamily = 'SpaceGrotesk';

  /// Base weight of the whole scale.
  static const regular = FontWeight.w500;

  /// Weight of the key figures only.
  static const figure = FontWeight.w600;

  /// The variable-font axis of [regular]; set it with that weight.
  static const regularVariations = [FontVariation('wght', 500)];

  /// The variable-font axis of [figure]; set it with that weight.
  static const figureVariations = [FontVariation('wght', 600)];

  static TextStyle _style(double size, double line, double tracking) =>
      TextStyle(
        fontFamily: fontFamily,
        fontWeight: regular,
        fontVariations: regularVariations,
        fontSize: size,
        height: line / size,
        letterSpacing: tracking,
      );

  /// The M3 [TextTheme] (§3.2), without colours: [ThemeData] merges it onto
  /// the brightness-aware default so colours come from the scheme.
  static final TextTheme textTheme = TextTheme(
    displayLarge: _style(57, 64, -0.5),
    displayMedium: _style(45, 52, -0.25),
    displaySmall: _style(36, 44, 0),
    headlineLarge: _style(32, 40, 0),
    headlineMedium: _style(28, 36, 0),
    headlineSmall: _style(24, 32, 0),
    titleLarge: _style(22, 28, 0),
    titleMedium: _style(16, 24, 0.1),
    titleSmall: _style(14, 20, 0.1),
    bodyLarge: _style(16, 24, 0.1),
    bodyMedium: _style(14, 20, 0.15),
    bodySmall: _style(13, 18, 0.2),
    labelLarge: _style(14, 20, 0.1),
    labelMedium: _style(12, 16, 0.4),
    labelSmall: _style(11, 16, 0.5),
  );

  /// `NavigationBar`/`NavigationRail` labels: `labelSmall` with tracking 0
  /// (§3.2, §7).
  static final TextStyle navigationLabel = _style(11, 16, 0);

  static TextStyle _figure(TextStyle base) => base.copyWith(
    fontWeight: figure,
    fontVariations: figureVariations,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// Key figure styles (§3.2, §3.3), see [AppTextStyles].
  static final TextStyle _figureLarge = _figure(textTheme.displaySmall!);
  static final TextStyle _figureMedium = _figure(textTheme.titleMedium!);
  static final TextStyle _figureSmall = _figure(textTheme.titleSmall!);
  static final TextStyle _figureKey = _figure(textTheme.headlineSmall!);
  static final TextStyle _figureHero = _figureLarge.copyWith(
    fontFeatures: const [],
  );
}

/// Figure styles: weight 600 with tabular figures (OpenType `tnum`), for the
/// amounts, stat values and distances users scan and compare
/// (`docs/07-design-system.md` §3.2–3.3). They carry no colour, so a `Text`
/// inherits it from the surrounding `DefaultTextStyle`.
abstract final class AppTextStyles {
  /// Reports hero figure (36/44).
  static TextStyle get figureLarge => AppTypography._figureLarge;

  /// Reports hero total (36/44) with **proportional** figures: tabular
  /// digits look loose at display size (`docs/07-design-system.md` §11.6).
  static TextStyle get figureHero => AppTypography._figureHero;

  /// Reports section key figure (24/32), e.g. `11.237 km`, `15,38 km/L`.
  static TextStyle get figureKey => AppTypography._figureKey;

  /// Record-row amount (`€58,02`), vehicle stat values (16/24).
  static TextStyle get figureMedium => AppTypography._figureMedium;

  /// Reminder distance (`Mancano 1.460 km`), secondary figures (14/20).
  static TextStyle get figureSmall => AppTypography._figureSmall;

  /// [style] with tabular figures and its weight unchanged: for numbers that
  /// align but are not key figures (dates, `75%`, the version footer).
  static TextStyle tabular(TextStyle style) => style.copyWith(
    fontFeatures: [...?style.fontFeatures, const FontFeature.tabularFigures()],
  );
}

/// The muted (`onSurfaceVariant`) text roles of the current theme.
extension MutedTextStyles on ThemeData {
  /// `bodySmall onSurfaceVariant`: captions, notes, secondary lines.
  TextStyle get mutedCaption =>
      textTheme.bodySmall!.copyWith(color: colorScheme.onSurfaceVariant);

  /// `bodyMedium onSurfaceVariant`: empty lines, secondary figures.
  TextStyle get mutedBody =>
      textTheme.bodyMedium!.copyWith(color: colorScheme.onSurfaceVariant);
}
