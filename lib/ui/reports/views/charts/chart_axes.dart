/// Grid, baseline and y-axis titles shared by the fl_chart plots of the
/// report charts (`docs/07-design-system.md` §11.4).
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/typography.dart';
import 'chart_data.dart';
import 'chart_frame.dart';

/// Horizontal gridlines in `ChartColors.grid` at every tick but the
/// baseline.
FlGridData chartGrid(NiceScale scale, ChartColors colors) => FlGridData(
  drawVerticalLine: false,
  horizontalInterval: scale.step,
  checkToShowHorizontalLine: (value) =>
      (value - scale.lo).abs() > scale.step / 1000,
  getDrawingHorizontalLine: (_) => FlLine(color: colors.grid, strokeWidth: 1),
);

/// The 1dp baseline in `ChartColors.axis`.
FlBorderData chartBaseline(ChartColors colors) => FlBorderData(
  border: Border(bottom: BorderSide(color: colors.axis)),
);

/// Y-axis labels (`labelMedium onSurfaceVariant tnum`) right-aligned in the
/// 52dp gutter; no other titles (the x-axis band is drawn by
/// [ChartFrame]).
FlTitlesData chartTitles(
  NiceScale scale,
  ThemeData theme,
  String Function(double value) formatTick,
) {
  final style = AppTextStyles.tabular(theme.textTheme.labelMedium!)
      .copyWith(color: theme.colorScheme.onSurfaceVariant);
  const none = AxisTitles();
  return FlTitlesData(
    topTitles: none,
    rightTitles: none,
    bottomTitles: none,
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: ChartMetrics.gutter,
        interval: scale.step,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          space: ChartMetrics.tickLabelGap,
          child: Text(
            formatTick(value),
            style: style,
            maxLines: 1,
            textAlign: TextAlign.end,
          ),
        ),
      ),
    ),
  );
}
