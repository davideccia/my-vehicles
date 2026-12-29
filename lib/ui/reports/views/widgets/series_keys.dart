import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';

/// The 12dp rounded square that names a bar series next to its text
/// (`docs/07-design-system.md` §11.4): identity never by colour alone.
class SeriesSwatch extends StatelessWidget {
  /// Creates a swatch of [color].
  const SeriesSwatch(this.color, {super.key});

  /// Side of the swatch.
  static const double size = 12;

  /// The series colour.
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
    ),
  );
}

/// The 16×3 key that names a line series; [dashed] draws the 2dp dashed
/// reference-line key (dash 6/3) instead.
class SeriesLineKey extends StatelessWidget {
  /// Creates a line key of [color].
  const SeriesLineKey(this.color, {this.dashed = false, super.key});

  /// Width of the key.
  static const double width = 16;

  /// The line colour.
  final Color color;

  /// Whether this is the dashed reference-line key.
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    if (!dashed) {
      return Container(
        width: width,
        height: 3,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.all(Radius.circular(2)),
        ),
      );
    }
    return SizedBox(
      width: width,
      height: 2,
      child: Row(
        children: [
          Container(width: 6, color: color),
          const SizedBox(width: 3),
          Container(width: 6, color: color),
        ],
      ),
    );
  }
}

/// One entry of a [ChartLegend]: a [marker] ([SeriesSwatch] or
/// [SeriesLineKey]) and a [label].
@immutable
class ChartLegendItem {
  /// Creates a legend entry.
  const ChartLegendItem({required this.marker, required this.label});

  /// The series key.
  final Widget marker;

  /// The series name, e.g. Carburante or "Media del periodo".
  final String label;
}

/// The legend row above a chart: keys with their names in `bodySmall`,
/// wrapping (gap 4 × 16).
class ChartLegend extends StatelessWidget {
  /// Creates a legend of [items].
  const ChartLegend({required this.items, super.key});

  /// The entries, in series order.
  final List<ChartLegendItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.xs,
      children: [
        for (final item in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              item.marker,
              const SizedBox(width: 6),
              Text(
                item.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
