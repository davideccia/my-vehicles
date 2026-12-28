import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// Content width and margins per window size class
/// (`docs/07-design-system.md` §7), shared by every list screen.
///
/// Compact: full width, margin 16. Medium: max 640, margin 24. Expanded:
/// max 720, margin 24. Large: max 840, gutters 32. Grids (Vehicles from
/// expanded) use only [margin].
///
/// Edge to edge (`07` §7), the margin grows by [sideInset], so content
/// never sits under a display cutout or a side navigation bar (landscape
/// phones).
@immutable
class ContentLayout {
  /// The layout for a window [windowWidth] dp wide whose content area has
  /// a system inset of [sideInset] on its widest side.
  const ContentLayout.forWindow(this.windowWidth, {this.sideInset = 0});

  /// The layout of [context]'s window and system insets.
  factory ContentLayout.of(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return ContentLayout.forWindow(
      MediaQuery.sizeOf(context).width,
      sideInset: math.max(padding.left, padding.right),
    );
  }

  /// The window width the layout is for.
  final double windowWidth;

  /// The larger of the left and right system insets, applied to both sides
  /// so centred content stays centred.
  final double sideInset;

  /// Whether the window is compact: the FAB floats over the content
  /// instead of sitting in the navigation rail.
  bool get compact => windowWidth < AppBreakpoints.medium;

  /// Whether the window is expanded or wider: room for grids and
  /// supporting panes.
  bool get expanded => windowWidth >= AppBreakpoints.expanded;

  /// The widest the content gets.
  double get maxWidth => switch (windowWidth) {
    < AppBreakpoints.medium => double.infinity,
    < AppBreakpoints.expanded => AppContentWidth.medium,
    < AppBreakpoints.large => AppContentWidth.expanded,
    _ => AppContentWidth.large,
  };

  /// The minimum space at each side of the content, [sideInset]
  /// included.
  double get margin =>
      sideInset +
      switch (windowWidth) {
        < AppBreakpoints.medium => AppSpacing.lg,
        < AppBreakpoints.large => AppSpacing.xl,
        _ => AppSpacing.xxl,
      };

  /// The horizontal inset that centres content of at most [maxWidth] in an
  /// area [availableWidth] wide, never less than [margin].
  double insetFor(double availableWidth) =>
      math.max(margin, (availableWidth - maxWidth) / 2);

  /// The bottom padding of a scrolling list in [context]: the system inset
  /// plus room for the floating FAB on compact windows, or [margin] from
  /// medium up (the FAB is in the rail).
  double listBottom(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom +
      (compact ? AppSpacing.fabClearance : margin);
}

/// Builds its child with the [ContentLayout.insetFor] of the space it gets,
/// so a list centres at the content width of the window class.
class ContentInset extends StatelessWidget {
  /// Creates a builder of content with the window's horizontal inset.
  const ContentInset({required this.builder, super.key});

  /// Builds the content with its horizontal inset on each side.
  final Widget Function(BuildContext context, double inset) builder;

  @override
  Widget build(BuildContext context) {
    final layout = ContentLayout.of(context);
    return LayoutBuilder(
      builder: (context, constraints) =>
          builder(context, layout.insetFor(constraints.maxWidth)),
    );
  }
}
