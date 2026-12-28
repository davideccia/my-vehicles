import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The M-tornante brand symbol, tinted with the theme's `onSurface` (Ink on
/// light, Cream on dark: the approved pairs, `docs/07-design-system.md` §8).
///
/// The asset is `brand/kit/symbol/m-tornante-ink.svg` unchanged; the dashes
/// are holes in the path, so the tint never redraws them. Decorative by
/// default: pass [semanticLabel] where the mark names the app.
class BrandSymbol extends StatelessWidget {
  /// Creates the brand symbol, [size] logical pixels square.
  const BrandSymbol({this.size = 32, this.semanticLabel, super.key});

  /// The asset path of the symbol.
  static const asset = 'assets/brand/symbol.svg';

  /// The side of the square symbol (minimum 24, `brand/guidelines.md`).
  final double size;

  /// The accessibility label; null hides the mark from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: size,
    height: size,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
    colorFilter: ColorFilter.mode(
      Theme.of(context).colorScheme.onSurface,
      BlendMode.srcIn,
    ),
  );
}

/// The horizontal brand lockup (symbol + outlined wordmark), tinted with the
/// theme's `onSurface` (`docs/07-design-system.md` §8).
///
/// The asset is `brand/kit/lockups/lockup-horizontal-ink.svg` unchanged:
/// never rebuild the lockup from live text.
class BrandLockup extends StatelessWidget {
  /// Creates the horizontal lockup, [height] logical pixels high.
  const BrandLockup({this.height = 32, this.semanticLabel, super.key});

  /// The asset path of the lockup.
  static const asset = 'assets/brand/lockup_horizontal.svg';

  /// The lockup height (minimum 24, `brand/guidelines.md`).
  final double height;

  /// The accessibility label; null hides the mark from semantics.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    height: height,
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
    colorFilter: ColorFilter.mode(
      Theme.of(context).colorScheme.onSurface,
      BlendMode.srcIn,
    ),
  );
}
