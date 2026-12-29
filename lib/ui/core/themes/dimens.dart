import 'package:material_ui/material_ui.dart';

/// Spacing tokens on a 4dp grid (`docs/07-design-system.md` §4.1). Widgets
/// use these, never literals.
abstract final class AppSpacing {
  /// Icon ↔ badge, gauge internal.
  static const double xxs = 2;

  /// Gauge segment gap, label ↔ value inside a stat.
  static const double xs = 4;

  /// Chip gap, icon ↔ text, button-row gap.
  static const double sm = 8;

  /// Gap between cards in a list, avatar ↔ text.
  static const double md = 12;

  /// Card padding, screen horizontal margin (compact).
  static const double lg = 16;

  /// Screen margin (medium+), section gap in Settings, dialog padding.
  static const double xl = 24;

  /// Empty-state blocks, pane gutter (expanded).
  static const double xxl = 32;

  /// List bottom padding so the last card clears the FAB (56 + 16 + 24).
  static const double fabClearance = 96;

  /// Minimum touch target side.
  static const double minTouchTarget = 48;
}

/// Corner radius tokens (§4.2).
abstract final class AppRadius {
  /// Gauge segments, progress bar ends, tooltips.
  static const double xs = 4;

  /// Chips, plate tag, icon-grid cells, small badges.
  static const double sm = 8;

  /// Text fields, snackbar, stat strip inside a card, menus.
  static const double md = 12;

  /// Cards, FAB, list-item tiles.
  static const double lg = 16;

  /// Dialogs, bottom sheets.
  static const double xl = 28;

  /// [xs] as a [BorderRadius].
  static const xsAll = BorderRadius.all(Radius.circular(xs));

  /// [sm] as a [BorderRadius].
  static const smAll = BorderRadius.all(Radius.circular(sm));

  /// [md] as a [BorderRadius].
  static const mdAll = BorderRadius.all(Radius.circular(md));

  /// [lg] as a [BorderRadius].
  static const lgAll = BorderRadius.all(Radius.circular(lg));

  /// [xl] as a [BorderRadius].
  static const xlAll = BorderRadius.all(Radius.circular(xl));

  /// Stadium (`full`): buttons, segmented buttons, nav indicator, avatars.
  static const full = StadiumBorder();
}

/// Elevation levels in dp (§4.3): flat by default, shadows only on things
/// that float.
abstract final class AppElevation {
  /// Page, cards, app bar at rest, navigation bar/rail.
  static const double level0 = 0;

  /// Dragged/pressed card.
  static const double level1 = 1;

  /// Menus, dropdown overlays.
  static const double level2 = 3;

  /// FAB, dialogs, snackbars.
  static const double level3 = 6;
}

/// Motion tokens (§4.4). Honour `MediaQuery.disableAnimationsOf(context)`
/// with [durationOf].
abstract final class AppMotion {
  /// Small state changes: switch, checkbox.
  static const short = Duration(milliseconds: 100);

  /// Enter: dialogs, menus, snackbar, chip select.
  static const medium = Duration(milliseconds: 250);

  /// Exit (exits are faster than enters).
  static const mediumExit = Duration(milliseconds: 200);

  /// Route push, full-screen dialog, list ↔ pane transitions.
  static const long = Duration(milliseconds: 400);

  /// Tank gauge / reminder progress fill changes.
  static const gauge = Duration(milliseconds: 300);

  /// Tab switch cross-fade.
  static const tabFade = Duration(milliseconds: 150);

  /// How long a full-screen load stays blank before its spinner appears,
  /// so near-instant local loads never flash one (§6.7).
  static const loadingDelay = Duration(milliseconds: 300);

  /// M3 standard easing.
  static const standard = Cubic(0.2, 0, 0, 1);

  /// M3 emphasized easing (single-curve approximation).
  static const emphasized = Cubic(0.2, 0, 0, 1);

  /// M3 emphasized decelerate, for enters.
  static const emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// M3 emphasized accelerate, for exits.
  static const emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  /// [duration], or zero when the platform asks to reduce motion.
  static Duration durationOf(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Window-width breakpoints, the M3 window size classes
/// (`docs/07-design-system.md` §7). Measure the window with
/// `MediaQuery.sizeOf(context).width`, never the device type or orientation.
abstract final class AppBreakpoints {
  /// From here up the window is medium: navigation rail, dialog forms, the
  /// primary action in the rail instead of a floating FAB.
  static const double medium = 600;

  /// From here up the window is expanded: supporting panes and grids.
  static const double expanded = 840;

  /// From here up the window is large: extended navigation rail with the
  /// brand lockup.
  static const double large = 1200;
}

/// Maximum content widths per window size class (§7). Compact windows use
/// the full width.
abstract final class AppContentWidth {
  /// Medium windows: lists and the one-column Settings.
  static const double medium = 640;

  /// Expanded windows: lists.
  static const double expanded = 720;

  /// Large windows: lists.
  static const double large = 840;

  /// Two-column layouts (Settings from expanded).
  static const double twoColumn = 1080;

  /// The two-column Reports grid (expanded and wider, §11.3).
  static const double reportsGrid = 1200;
}

/// Icon sizes (§5). Icons default to [standard] through the theme.
abstract final class AppIconSize {
  /// Default glyph size.
  static const double standard = 24;

  /// Inside buttons and dense rows (status lines, stat tiles).
  static const double dense = 20;

  /// Inside chips.
  static const double chip = 18;

  /// Detail-row glyphs on cards (place, tank, notes).
  static const double small = 16;
}

/// Fixed component sizes.
abstract final class AppComponentSize {
  /// The side of a standard FAB.
  static const double fab = 56;
}
