import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';

/// The one hero figure of the screen, the period's total spend
/// (`docs/07-design-system.md` §11.6): `displaySmall` 36/44 weight 600 with
/// proportional figures.
class HeroFigure extends StatelessWidget {
  /// Creates the hero showing [text], e.g. `€6.819,92`.
  const HeroFigure(this.text, {super.key});

  /// The formatted figure.
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.figureHero);
}

/// A section key figure (§11.6): 24/32 weight 600, tabular, e.g.
/// `11.237 km` or `15,38 km/L`. Units stay in the same style.
class KeyFigure extends StatelessWidget {
  /// Creates a key figure showing [text].
  const KeyFigure(this.text, {super.key});

  /// The formatted figure.
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.figureKey);
}

/// A key figure ([KeyFigure] or `InsufficientFigure`) with a smaller,
/// muted [detail] beside it (km per month, L/100 km), baseline-aligned. A
/// [Wrap], so [detail] moves under the figure when the line is too narrow.
class KeyFigureLine extends StatelessWidget {
  /// Creates the line of [figure] and [detail].
  const KeyFigureLine({required this.figure, this.detail, super.key});

  /// Lifts [detail] from the line's bottom onto the figure's baseline
  /// (`figureKey` 24/32 beside `bodyMedium` 14/20).
  static const double detailBaselineOffset = 3;

  /// The key figure.
  final Widget figure;

  /// The muted secondary figure, or null for none.
  final String? detail;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.md,
    crossAxisAlignment: WrapCrossAlignment.end,
    children: [
      figure,
      if (detail case final detail?)
        Padding(
          padding: const EdgeInsets.only(bottom: detailBaselineOffset),
          child: Text(detail, style: Theme.of(context).mutedBody),
        ),
    ],
  );
}

/// A stat tile inside a section (Costo per km, Rifornimenti): a
/// `surfaceContainer` box, radius 12, with a `labelMedium onSurfaceVariant`
/// [label] over its [value] (usually a [KeyFigure], a `titleMedium` 600
/// figure or an `InsufficientFigure`) and an optional `bodySmall` [caption].
/// Labels wrap at large text scales: no fixed height.
class StatTile extends StatelessWidget {
  /// Creates a tile.
  const StatTile({
    required this.label,
    required this.value,
    this.caption,
    super.key,
  });

  /// What the value is, e.g. "Solo carburante".
  final String label;

  /// The value widget.
  final Widget value;

  /// A line under the value, e.g. the amount per refuel.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: AppRadius.mdAll,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + AppSpacing.xxs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xxs),
          value,
          if (caption case final caption?)
            Text(caption, style: AppTextStyles.tabular(theme.mutedCaption)),
        ],
      ),
    );
  }
}

/// Lays [tiles] out [columns] per row with an 8dp gap; tiles in a row
/// share the tallest one's height.
class StatTileGrid extends StatelessWidget {
  /// Creates the grid.
  const StatTileGrid({required this.tiles, this.columns = 2, super.key});

  /// The tiles, row by row.
  final List<Widget> tiles;

  /// Tiles per row: 2 (a 2×2 grid) or 3 (three in a row when wide).
  final int columns;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var start = 0; start < tiles.length; start += columns) ...[
        if (start > 0) const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = start; i < start + columns; i++) ...[
                if (i > start) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: i < tiles.length ? tiles[i] : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}
