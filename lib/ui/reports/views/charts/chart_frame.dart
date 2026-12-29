import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show BoxHitTestResult, BoxParentData, RenderProxyBox, RenderShiftedBox;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import 'chart_data.dart';

/// Fixed geometry of the report charts (`docs/07-design-system.md` §11.4).
abstract final class ChartMetrics {
  /// Plot height plus the x-axis band at text scale 1.
  static const double height = 196;

  /// Minimum height of the x-axis band under the plot; it grows with the
  /// text scale while the plot keeps its height.
  static const double axisBand = 30;

  /// Height of the plot (marks, grid, y labels).
  static const double plotHeight = height - axisBand;

  /// Room above the top gridline, so its tick label is never clipped.
  static const double topPadding = 8;

  /// Width of the y-axis label gutter, labels right-aligned in it.
  static const double gutter = 52;

  /// Room right of the plot.
  static const double rightPadding = 4;

  /// Minimum distance between two x-axis labels; closer labels are thinned.
  static const double minLabelSpacing = 30;

  /// The narrowest an x-axis label box gets, even when buckets are thinner.
  static const double minLabelWidth = 48;

  /// Gap between a y-axis label and the plot.
  static const double tickLabelGap = 6;

  /// Radius of the selected-bucket band and of the tooltip corners.
  static const double bandRadius = 4;
}

/// One row of a [ChartTooltip]: [marker] · [name] · [value].
@immutable
class ChartTooltipRow {
  /// Creates a row; [marker] is null for the "Totale" row.
  const ChartTooltipRow({required this.name, required this.value, this.marker});

  /// The series key (swatch or line key).
  final Widget? marker;

  /// The series name.
  final String name;

  /// The formatted value, `–` for a gap.
  final String value;
}

/// The tooltip box of a chart (§11.5): `surfaceContainerHigh`, radius 8,
/// elevation 2, the full bucket label over one row per series.
class ChartTooltip extends StatelessWidget {
  /// Creates a tooltip titled [title] with [rows].
  const ChartTooltip({required this.title, required this.rows, super.key});

  /// The full bucket label, e.g. `ottobre 2026`.
  final String title;

  /// The series rows (and an optional total row last).
  final List<ChartTooltipRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final valueStyle = AppTextStyles.tabular(theme.textTheme.labelLarge!)
        .copyWith(fontWeight: AppTypography.figure);
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      elevation: AppElevation.level2,
      borderRadius: AppRadius.smAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                for (final row in rows)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: row.marker ?? const SizedBox.shrink(),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: Text(row.name, style: theme.mutedCaption),
                      ),
                      Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: valueStyle,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Builds the plot of a chart for the [selected] bucket (null: none) with
/// buckets [slotWidth] dp wide.
typedef ChartPlotBuilder = Widget Function(
  BuildContext context,
  int? selected,
  double slotWidth,
);

/// The interactive frame both report charts share (§11.5, §11.8): the
/// plot, the x-axis band, one hit slot per bucket and the tooltip.
///
/// Holds the selection. A bucket is selected by tap, hover or ←/→ while the
/// chart has keyboard focus; tapping it again, tapping outside, scrolling
/// the enclosing scrollable or `Esc` clears it, and so does a change of
/// [dataKey] or of the enclosing [ChartSelectionReset] key (a filter
/// change). The tooltip sits above the plot, clamped inside the enclosing
/// [ChartTooltipBounds] (the section card). Each slot spans the full chart height and
/// is a `Semantics` button whose label reads every value of the bucket.
/// The plot, axis and tooltip are excluded from semantics: the slots and
/// the table view carry the values.
class ChartFrame extends StatefulWidget {
  /// Creates the frame for [buckets] (at least 2).
  const ChartFrame({
    required this.buckets,
    required this.semanticsLabel,
    required this.bucketSemanticsLabel,
    required this.tooltipRows,
    required this.plotBuilder,
    required this.dataKey,
    this.showSelectionBand = false,
    super.key,
  });

  /// The x-axis buckets.
  final List<ChartBucket> buckets;

  /// The chart's accessible name.
  final String semanticsLabel;

  /// The accessible label of bucket `index`.
  final String Function(int index) bucketSemanticsLabel;

  /// The tooltip rows of bucket `index`.
  final List<ChartTooltipRow> Function(int index) tooltipRows;

  /// Builds the plot.
  final ChartPlotBuilder plotBuilder;

  /// A value that changes when the charted data changes; a change clears
  /// the selection.
  final Object dataKey;

  /// Whether the selected bucket gets a `surfaceContainerHighest` band
  /// behind its slot (columns); lines draw a crosshair instead.
  final bool showSelectionBand;

  @override
  State<ChartFrame> createState() => _ChartFrameState();
}

class _ChartFrameState extends State<ChartFrame> {
  final _focusNode = FocusNode(debugLabel: 'ChartFrame');
  int? _selected;
  bool _fromHover = false;
  bool _focused = false;
  ScrollPosition? _scrollPosition;
  Object? _resetKey;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final resetKey = ChartSelectionReset.maybeKeyOf(context);
    if (resetKey != _resetKey) {
      _resetKey = resetKey;
      _selected = null;
    }
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scrollPosition) {
      _scrollPosition?.removeListener(_clear);
      _scrollPosition = position?..addListener(_clear);
    }
  }

  @override
  void didUpdateWidget(ChartFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataKey != widget.dataKey ||
        (_selected != null && _selected! >= widget.buckets.length)) {
      _selected = null;
    }
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_clear);
    _focusNode.dispose();
    super.dispose();
  }

  void _select(int index, {bool hover = false}) {
    if (_selected == index && _fromHover == hover) return;
    setState(() {
      _selected = index;
      _fromHover = hover;
    });
  }

  void _clear() {
    if (_selected == null || !mounted) return;
    setState(() => _selected = null);
  }

  void _tap(int index) {
    if (_selected == index && !_fromHover) {
      _clear();
    } else {
      _select(index);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final last = widget.buckets.length - 1;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight) {
      _select(_selected == null ? 0 : math.min(last, _selected! + 1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _select(_selected == null ? last : math.max(0, _selected! - 1));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _selected != null) {
      _clear();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _selected;
    final count = widget.buckets.length;
    final textScaler = MediaQuery.textScalerOf(context);
    final labelStyle = AppTextStyles.tabular(theme.textTheme.labelMedium!)
        .copyWith(color: scheme.onSurfaceVariant);
    final lineHeight = textScaler.scale(16);
    final hasYears = widget.buckets.any((b) => b.yearLabel != null);
    final bandHeight = math.max(
      ChartMetrics.axisBand,
      AppSpacing.xs + lineHeight * (hasYears ? 2 : 1) + AppSpacing.xxs,
    );

    return TapRegion(
      onTapOutside: (_) => _clear(),
      child: MouseRegion(
        onExit: (_) {
          if (_fromHover) _clear();
        },
        child: Focus(
          focusNode: _focusNode,
          onKeyEvent: _onKey,
          onFocusChange: (focused) => setState(() {
            _focused = focused;
            if (!focused) _selected = null;
          }),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            label: widget.semanticsLabel,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final plotWidth =
                    width - ChartMetrics.gutter - ChartMetrics.rightPadding;
                final slot = plotWidth / count;
                double centerOf(int i) =>
                    ChartMetrics.gutter + slot * (i + 0.5);
                final every = math.max(
                  1,
                  (ChartMetrics.minLabelSpacing / slot).ceil(),
                );
                final labelWidth = math.max(
                  slot * every,
                  ChartMetrics.minLabelWidth,
                );

                return Container(
                  foregroundDecoration:
                      _focused &&
                          FocusManager.instance.highlightMode ==
                              FocusHighlightMode.traditional
                      ? BoxDecoration(
                          border: Border.all(color: scheme.primary, width: 2),
                          borderRadius: AppRadius.smAll,
                        )
                      : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: ChartMetrics.plotHeight,
                            child: Stack(
                              children: [
                                if (widget.showSelectionBand &&
                                    selected != null)
                                  Positioned(
                                    left:
                                        ChartMetrics.gutter +
                                        slot * selected +
                                        AppSpacing.xxs,
                                    width: math.max(
                                      0,
                                      slot - 2 * AppSpacing.xxs,
                                    ),
                                    top: ChartMetrics.topPadding,
                                    bottom: 0,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: AppRadius.xsAll,
                                      ),
                                    ),
                                  ),
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      top: ChartMetrics.topPadding,
                                      right: ChartMetrics.rightPadding,
                                    ),
                                    child: ExcludeSemantics(
                                      child: widget.plotBuilder(
                                        context,
                                        selected,
                                        slot,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ExcludeSemantics(
                            child: SizedBox(
                              height: bandHeight,
                              width: width,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  for (final (i, bucket)
                                      in widget.buckets.indexed)
                                    if (i % every == 0 ||
                                        bucket.yearLabel != null)
                                      Positioned(
                                        left: centerOf(i) - labelWidth / 2,
                                        width: labelWidth,
                                        top: AppSpacing.xs,
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              i % every == 0
                                                  ? bucket.label
                                                  : '',
                                              style: labelStyle,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                            ),
                                            if (bucket.yearLabel != null)
                                              Text(
                                                bucket.yearLabel!,
                                                style: labelStyle,
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                              ),
                                          ],
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Positioned.fill(
                        left: ChartMetrics.gutter,
                        right: ChartMetrics.rightPadding,
                        child: Row(
                          children: [
                            for (var i = 0; i < count; i++)
                              Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: selected == i,
                                  label: widget.bucketSemanticsLabel(i),
                                  onTap: () => _tap(i),
                                  child: MouseRegion(
                                    onEnter: (_) => _select(i, hover: true),
                                    child: GestureDetector(
                                      key: ValueKey('chart-slot-$i'),
                                      behavior: HitTestBehavior.opaque,
                                      excludeFromSemantics: true,
                                      onTap: () => _tap(i),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (selected != null)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: ExcludeSemantics(
                              child: _TooltipAnchor(
                                centerX: centerOf(selected),
                                child: ChartTooltip(
                                  title: widget.buckets[selected].fullLabel,
                                  rows: widget.tooltipRows(selected),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Clears the selection of every [ChartFrame] below it when [resetKey]
/// changes: the Report screen passes its filter, so changing a filter
/// clears the selection even when the charted data stays the same (§11.5).
class ChartSelectionReset extends InheritedWidget {
  /// Creates the scope for [resetKey].
  const ChartSelectionReset({
    required this.resetKey,
    required super.child,
    super.key,
  });

  /// The value whose change clears the selection.
  final Object? resetKey;

  /// The [resetKey] of the nearest scope, null when there is none.
  static Object? maybeKeyOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ChartSelectionReset>()
      ?.resetKey;

  @override
  bool updateShouldNotify(ChartSelectionReset oldWidget) =>
      oldWidget.resetKey != resetKey;
}

/// The box a [ChartFrame] tooltip stays inside (§11.5): the section card
/// wraps its content in one. Without it the tooltip stays inside the
/// chart itself.
class ChartTooltipBounds extends SingleChildRenderObjectWidget {
  /// Marks [child] as the tooltip bounds.
  const ChartTooltipBounds({super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderChartTooltipBounds();
}

class _RenderChartTooltipBounds extends RenderProxyBox {}

/// Places the tooltip above the plot, its bottom on the chart's top edge,
/// centred on the selected bucket and clamped inside the chart's width;
/// moved down only as far as needed to stay inside the nearest
/// [ChartTooltipBounds] (inset by `_RenderTooltipAnchor._inset`).
class _TooltipAnchor extends SingleChildRenderObjectWidget {
  const _TooltipAnchor({required this.centerX, required super.child});

  final double centerX;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTooltipAnchor(centerX);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTooltipAnchor renderObject,
  ) => renderObject.centerX = centerX;
}

class _RenderTooltipAnchor extends RenderShiftedBox {
  _RenderTooltipAnchor(this._centerX) : super(null);

  /// The tooltip's distance from the bounds' edges.
  static const double _inset = AppSpacing.sm;

  double _centerX;
  set centerX(double value) {
    if (value == _centerX) return;
    _centerX = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    child?.layout(BoxConstraints(maxWidth: size.width), parentUsesSize: true);
  }

  /// The offset of the tooltip, which depends on where the chart sits in
  /// its bounds: known only once every ancestor is laid out, so computed
  /// at paint time.
  Offset _childOffset(RenderBox child) {
    final childSize = child.size;
    final maxLeft = math.max(0.0, size.width - childSize.width);
    final left = (_centerX - childSize.width / 2).clamp(0.0, maxLeft);
    var minTop = 0.0;
    for (var node = parent; node != null; node = node.parent) {
      if (node is _RenderChartTooltipBounds) {
        final top = MatrixUtils.transformPoint(
          getTransformTo(node),
          Offset.zero,
        ).dy;
        minTop = _inset - top;
        break;
      }
    }
    return Offset(left, math.max(-childSize.height, minTop));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    final childOffset = _childOffset(child);
    (child.parentData! as BoxParentData).offset = childOffset;
    context.paintChild(child, offset + childOffset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      false;
}
