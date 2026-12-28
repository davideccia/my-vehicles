import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/themes/dimens.dart';

/// Content width and margins of a record list per window size class
/// (`docs/07-design-system.md` §7), shared by Manutenzioni and its
/// Tipologie / Promemoria sub-screens.
///
/// Compact: full width, margin 16. Medium: max 640, margin 24. Expanded:
/// max 720, margin 24. Large: max 840, gutters 32.
@immutable
class ListLayout {
  const ListLayout._({required this.maxWidth, required this.margin});

  /// The layout for a window [windowWidth] dp wide.
  factory ListLayout.forWindow(double windowWidth) {
    if (windowWidth >= AppBreakpoints.large) {
      return const ListLayout._(maxWidth: 840, margin: AppSpacing.xxl);
    }
    if (windowWidth >= AppBreakpoints.expanded) {
      return const ListLayout._(maxWidth: 720, margin: AppSpacing.xl);
    }
    if (windowWidth >= AppBreakpoints.medium) {
      return const ListLayout._(maxWidth: 640, margin: AppSpacing.xl);
    }
    return const ListLayout._(maxWidth: double.infinity, margin: AppSpacing.lg);
  }

  /// The layout of [context]'s window.
  factory ListLayout.of(BuildContext context) =>
      ListLayout.forWindow(MediaQuery.sizeOf(context).width);

  /// The widest the list content gets.
  final double maxWidth;

  /// The minimum space at each side of the content.
  final double margin;

  /// The horizontal inset that centres content of at most [maxWidth] in an
  /// area [availableWidth] wide, never less than [margin].
  double insetFor(double availableWidth) =>
      math.max(margin, (availableWidth - maxWidth) / 2);
}
