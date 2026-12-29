import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import 'insufficient_value.dart';

/// One coloured part of a [MeterRow] bar or a [SegmentedBar].
@immutable
class MeterSegment {
  /// Creates a segment of [value] drawn in [color] (a `ChartColors` series
  /// colour, never a vehicle colour).
  const MeterSegment({required this.value, required this.color});

  /// The magnitude, ≥ 0.
  final double value;

  /// The fill colour.
  final Color color;
}

/// Bar thickness of meters and the segmented bar.
const double _barHeight = 8;

/// Gap between two segments, in the card colour.
const double _segmentGap = 2;

/// A meter-list row (`docs/07-design-system.md` §11.4): [leading] (a
/// 12dp ColorDot or `SeriesSwatch`) · [label] · end-aligned [value]
/// (`titleSmall` 600 tabular, optionally preceded by a muted
/// [valueDetail], e.g. a share), then an 8dp horizontal bar of [segments]
/// on a scale shared by every row ([scaleMax]: the largest row total),
/// square at the start and rounded at the end, then an optional
/// [caption] (`bodySmall onSurfaceVariant`, e.g. "Carburante € ·
/// Manutenzioni €" or an Insufficient reason). With no positive segment
/// the bar is omitted. The bar is announced with [semanticsLabel].
class MeterRow extends StatelessWidget {
  /// Creates a meter row.
  const MeterRow({
    required this.label,
    required this.value,
    required this.segments,
    required this.scaleMax,
    this.leading,
    this.valueDetail,
    this.caption,
    this.semanticsLabel,
    super.key,
  });

  /// The [scaleMax] of rows with these [totals]: the largest, 0 for none.
  static double scaleOf(Iterable<double> totals) => totals.fold(0, math.max);

  /// The row key.
  final Widget? leading;

  /// The row name, e.g. a vehicle or a service type.
  final String label;

  /// The formatted row value, `–` when undefined.
  final String value;

  /// A muted figure before [value], e.g. `34%`.
  final String? valueDetail;

  /// The bar parts, stacked from the start.
  final List<MeterSegment> segments;

  /// The value that fills the whole width, shared by every row.
  final double scaleMax;

  /// A line under the bar.
  final String? caption;

  /// The bar's accessible label (names, amounts and shares).
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = AppTextStyles.tabular(theme.mutedCaption);
    final hasBar = segments.any((s) => s.value > 0) && scaleMax > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (valueDetail case final detail?) ...[
                const SizedBox(width: AppSpacing.sm),
                ReportFigureText(detail, style: small),
              ],
              const SizedBox(width: AppSpacing.sm),
              ReportFigureText(value, style: AppTextStyles.figureSmall),
            ],
          ),
          if (hasBar)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Semantics(
                label: semanticsLabel,
                container: semanticsLabel != null,
                child: _Bar(
                  segments: segments,
                  scaleMax: scaleMax,
                  roundStart: false,
                ),
              ),
            ),
          if (caption case final caption?)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(caption, style: small),
            ),
        ],
      ),
    );
  }
}

/// The thin 8dp bar splitting one whole into [segments] (Spesa: fuel vs
/// services; §11.4), rounded at both ends, no text: the legend rows beside
/// it carry the figures. Builds nothing when the total is 0. Announced
/// with [semanticsLabel] (names and shares).
class SegmentedBar extends StatelessWidget {
  /// Creates the bar.
  const SegmentedBar({
    required this.segments,
    required this.semanticsLabel,
    super.key,
  });

  /// The parts, in series order.
  final List<MeterSegment> segments;

  /// The accessible label, e.g. "Carburante 62%, Manutenzioni 38%".
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<double>(
      0,
      (sum, s) => sum + math.max(0, s.value),
    );
    if (total <= 0) return const SizedBox.shrink();
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: _Bar(segments: segments, scaleMax: total, roundStart: true),
    );
  }
}

/// Draws positive [segments] left to right, each `value / scaleMax` of the
/// width (at least 2dp), with a 2dp gap between them.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.segments,
    required this.scaleMax,
    required this.roundStart,
  });

  final List<MeterSegment> segments;
  final double scaleMax;
  final bool roundStart;

  @override
  Widget build(BuildContext context) {
    final parts = [
      for (final s in segments)
        if (s.value > 0) s,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final available = math.max(
          0.0,
          width - _segmentGap * (parts.length - 1),
        );
        final widths = [
          for (final part in parts)
            math.max(
              _segmentGap,
              available * math.min(1, part.value / scaleMax),
            ),
        ];
        // Minimum widths may push the sum past the width: take the excess
        // from the widest part.
        final excess = widths.fold<double>(0, (a, b) => a + b) - available;
        if (excess > 0 && widths.isNotEmpty) {
          final widest = widths.indexOf(widths.reduce(math.max));
          widths[widest] = math.max(0, widths[widest] - excess);
        }
        return SizedBox(
          height: _barHeight,
          child: Row(
            children: [
              for (final (i, part) in parts.indexed) ...[
                if (i > 0) const SizedBox(width: _segmentGap),
                Container(
                  width: widths[i],
                  decoration: BoxDecoration(
                    color: part.color,
                    borderRadius: BorderRadius.horizontal(
                      left: roundStart && i == 0
                          ? const Radius.circular(AppRadius.xs)
                          : Radius.zero,
                      right: i == parts.length - 1
                          ? const Radius.circular(AppRadius.xs)
                          : Radius.zero,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
