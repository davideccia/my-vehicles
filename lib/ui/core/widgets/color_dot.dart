import 'package:material_ui/material_ui.dart';

/// A filled circle in a vehicle's colour (`docs/07-design-system.md` §2.6).
///
/// Always drawn with a 1dp hairline ring in `onSurface` at 16% opacity so
/// white and yellow vehicles stay visible on cream and on dark. When
/// [selected] (colour picker swatches) it adds a 2dp `primary` ring outside
/// a 2dp gap. An optional [child] is centred on the fill (the avatar glyph,
/// the picker's check mark).
class ColorDot extends StatelessWidget {
  /// Creates a dot of [color], [size] dp wide.
  const ColorDot({
    required this.color,
    this.size = defaultSize,
    this.selected = false,
    this.child,
    super.key,
  });

  /// The dot size used in filters and record rows.
  static const double defaultSize = 12;

  /// Width of the hairline ring around every dot.
  static const double hairlineWidth = 1;

  /// Width of the selection ring.
  static const double selectedRingWidth = 2;

  /// Gap between the fill and the selection ring.
  static const double selectedRingGap = 2;

  /// The fill colour.
  final Color color;

  /// The diameter of the fill, in dp. The selection ring is drawn outside
  /// it, so a selected dot takes `size + 8` dp.
  final double size;

  /// Whether to draw the selection ring.
  final bool selected;

  /// Content centred on the fill.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget dot = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: scheme.onSurface.withValues(alpha: 0.16),
          width: hairlineWidth,
        ),
      ),
      child: child,
    );
    if (selected) {
      dot = Container(
        padding: const EdgeInsets.all(selectedRingGap),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: scheme.primary, width: selectedRingWidth),
        ),
        child: dot,
      );
    }
    return dot;
  }
}
