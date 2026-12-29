import 'package:material_ui/material_ui.dart';

import '../../../domain/models/fuel_type.dart';
import 'colors.dart';

/// Series and chart-chrome colours for the Reports charts and bars
/// (`docs/07-design-system.md` §11.4).
///
/// Two series hues only, validated against the card surface
/// (`surfaceContainerLow`) in both modes. Colour follows the entity, never
/// the rank: [series1] is fuel (and the first fuel group, Benzina, any
/// single-series chart about fuel or distance), [series2] is services (and
/// the second fuel group, Diesel). Text never wears a series colour: an
/// adjacent swatch or line key carries identity. Read it with
/// `ChartColors.of(context)`.
@immutable
class ChartColors extends ThemeExtension<ChartColors> {
  /// Creates a chart palette; prefer [light] and [dark].
  const ChartColors({
    required this.series1,
    required this.series2,
    required this.grid,
    required this.axis,
    required this.reference,
  });

  /// Light theme values.
  static final light = ChartColors(
    series1: const Color(0xFF2F6FA8),
    series2: const Color(0xFFC4622D),
    grid: AppColors.light.outlineVariant,
    axis: AppColors.light.outline,
    reference: AppColors.light.onSurfaceVariant,
  );

  /// Dark theme values.
  static final dark = ChartColors(
    series1: const Color(0xFF5D9BD6),
    series2: const Color(0xFFE07A45),
    grid: AppColors.dark.outlineVariant,
    axis: AppColors.dark.outline,
    reference: AppColors.dark.onSurfaceVariant,
  );

  /// Fuel; the first fuel group; any single-series fuel/distance chart.
  final Color series1;

  /// Services; the second fuel group.
  final Color series2;

  /// Gridlines, 1dp solid.
  final Color grid;

  /// The baseline, 1dp.
  final Color axis;

  /// The period-average reference line, 1.5dp dashed 6/4.
  final Color reference;

  /// The series colours in fixed order: index 0 is [series1].
  List<Color> get series => [series1, series2];

  /// The series colour of a fuel group: petrol is always [series1], diesel
  /// [series2], whatever groups are present.
  Color forFuelType(FuelType type) => switch (type) {
    FuelType.petrol => series1,
    FuelType.diesel => series2,
  };

  /// The chart colours of the nearest [Theme]; falls back to the palette
  /// matching its brightness when the theme has no extension.
  static ChartColors of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ChartColors>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  @override
  ChartColors copyWith({
    Color? series1,
    Color? series2,
    Color? grid,
    Color? axis,
    Color? reference,
  }) => ChartColors(
    series1: series1 ?? this.series1,
    series2: series2 ?? this.series2,
    grid: grid ?? this.grid,
    axis: axis ?? this.axis,
    reference: reference ?? this.reference,
  );

  @override
  ChartColors lerp(ChartColors? other, double t) {
    if (other == null) return this;
    return ChartColors(
      series1: Color.lerp(series1, other.series1, t)!,
      series2: Color.lerp(series2, other.series2, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      axis: Color.lerp(axis, other.axis, t)!,
      reference: Color.lerp(reference, other.reference, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ChartColors &&
      other.series1 == series1 &&
      other.series2 == series2 &&
      other.grid == grid &&
      other.axis == axis &&
      other.reference == reference;

  @override
  int get hashCode => Object.hash(series1, series2, grid, axis, reference);
}
