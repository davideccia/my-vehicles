import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'chart_colors.dart';
import 'colors.dart';
import 'dimens.dart';
import 'status_colors.dart';
import 'typography.dart';

/// The app [ThemeData]s built from the design tokens of
/// `docs/07-design-system.md` (§2–§6, component list in §9).
///
/// Brand palette on every platform (decision D7): there is no dynamic
/// colour, both themes come from the hand-tuned schemes in [AppColors].
abstract final class AppTheme {
  /// Light theme: cream paper, ink type, amber accent.
  static ThemeData light() => _light;

  /// Dark theme: ink paper, cream type, amber accent.
  static ThemeData dark() => _dark;

  // Built once: the component themes hold closures, so two builds are never
  // `==` and a rebuilt app root would animate between identical themes.
  static final _light = _build(
    AppColors.light,
    StatusColors.light,
    ChartColors.light,
    Brightness.light,
  );
  static final _dark = _build(
    AppColors.dark,
    StatusColors.dark,
    ChartColors.dark,
    Brightness.dark,
  );

  /// Edge-to-edge system bars for a theme of [brightness]: transparent bars,
  /// icons contrasting with the page (§7).
  static SystemUiOverlayStyle systemOverlayStyle(Brightness brightness) {
    final darkIcons = brightness == Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: const Color(0x00000000),
      statusBarIconBrightness: darkIcons ? Brightness.dark : Brightness.light,
      statusBarBrightness: brightness, // iOS: brightness of the background.
      systemNavigationBarColor: const Color(0x00000000),
      systemNavigationBarDividerColor: const Color(0x00000000),
      systemNavigationBarIconBrightness: darkIcons
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    StatusColors status,
    ChartColors chart,
    Brightness brightness,
  ) {
    final text = AppTypography.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    const stadium = AppRadius.full;
    const buttonMinSize = Size(64, AppSpacing.minTouchTarget);

    final fieldBorder = OutlineInputBorder(
      borderRadius: AppRadius.mdAll,
      borderSide: BorderSide(color: scheme.outline),
    );
    final inputDecoration = InputDecorationThemeData(
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      disabledBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: scheme.onSurface.withValues(alpha: .12)),
      ),
      labelStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      floatingLabelStyle: text.bodySmall,
      hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      helperStyle: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      errorStyle: text.bodySmall?.copyWith(color: scheme.error),
      prefixIconColor: scheme.onSurfaceVariant,
      suffixIconColor: scheme.onSurfaceVariant,
    );
    final menuStyle = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
      elevation: const WidgetStatePropertyAll(AppElevation.level2),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
    );
    final navigationIcons = WidgetStateProperty.resolveWith<IconThemeData>(
      (states) => states.contains(WidgetState.selected)
          ? IconThemeData(
              color: scheme.onTertiaryContainer,
              fill: 1,
              size: AppIconSize.standard,
            )
          : IconThemeData(
              color: scheme.onSurfaceVariant,
              fill: 0,
              size: AppIconSize.standard,
            ),
    );
    final navigationLabels = WidgetStateProperty.resolveWith<TextStyle>(
      (states) => AppTypography.navigationLabel.copyWith(
        color: states.contains(WidgetState.selected)
            ? scheme.onSurface
            : scheme.onSurfaceVariant,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: AppTypography.textTheme,
      extensions: [status, chart],
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      pageTransitionsTheme: _pageTransitions,
      appBarTheme: AppBarThemeData(
        // Scrolled-under content tints the bar by colour, never by shadow.
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? scheme.surfaceContainer
              : scheme.surface,
        ),
        foregroundColor: scheme.onSurface,
        elevation: AppElevation.level0,
        scrolledUnderElevation: AppElevation.level0,
        surfaceTintColor: const Color(0x00000000),
        iconTheme: IconThemeData(color: scheme.onSurface),
        actionsIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: systemOverlayStyle(brightness),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: const Color(0x00000000),
        elevation: AppElevation.level0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: const Color(0x00000000),
        elevation: AppElevation.level0,
        indicatorColor: scheme.tertiaryContainer,
        indicatorShape: stadium,
        iconTheme: navigationIcons,
        labelTextStyle: navigationLabels,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        elevation: AppElevation.level0,
        indicatorColor: scheme.tertiaryContainer,
        indicatorShape: stadium,
        selectedIconTheme: navigationIcons.resolve({WidgetState.selected}),
        unselectedIconTheme: navigationIcons.resolve(const {}),
        selectedLabelTextStyle: navigationLabels.resolve({
          WidgetState.selected,
        }),
        unselectedLabelTextStyle: navigationLabels.resolve(const {}),
        labelType: NavigationRailLabelType.all,
        minWidth: 80,
        minExtendedWidth: 256,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.tertiaryContainer,
        foregroundColor: scheme.onTertiaryContainer,
        elevation: AppElevation.level3,
        focusElevation: AppElevation.level3,
        hoverElevation: AppElevation.level3 + 2,
        highlightElevation: AppElevation.level3,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
        extendedTextStyle: text.labelLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: stadium,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: stadium,
          textStyle: text.labelLarge,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: stadium,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: inputDecoration,
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: text.bodyLarge,
        inputDecorationTheme: inputDecoration,
        menuStyle: menuStyle,
      ),
      menuTheme: MenuThemeData(style: menuStyle),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        labelStyle: text.labelLarge,
        iconTheme: const IconThemeData(size: AppIconSize.chip),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: buttonMinSize,
          shape: stadium,
          textStyle: text.labelLarge,
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: const Color(0x00000000),
        elevation: AppElevation.level3,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        actionTextColor: scheme.inversePrimary,
        elevation: AppElevation.level3,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: 6,
        borderRadius: const BorderRadius.all(Radius.circular(3)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: text.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minTileHeight: 56,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Color(0x00000000)
              : scheme.outline,
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
        thumbColor: scheme.primary,
        activeTickMarkColor: scheme.onPrimary,
        inactiveTickMarkColor: scheme.onSurfaceVariant,
        valueIndicatorColor: scheme.inverseSurface,
        valueIndicatorTextStyle: AppTextStyles.tabular(
          text.labelLarge!.copyWith(color: scheme.onInverseSurface),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: AppRadius.xsAll,
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }

  /// Platform default sub-screen transitions (predictive back on Android,
  /// Cupertino on iOS/macOS) with fade-forwards instead of zoom on desktop.
  static final PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: {
      ...const PageTransitionsTheme().builders,
      TargetPlatform.windows: const FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: const FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.fuchsia: const FadeForwardsPageTransitionsBuilder(),
    },
  );
}
