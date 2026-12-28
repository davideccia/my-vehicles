import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// A small indeterminate spinner that stands in for an icon while an
/// action runs: inside a button, an icon button or a status row.
///
/// [size] is its side; the stroke is thinner than the default
/// [CircularProgressIndicator] so it reads at icon size.
class InlineSpinner extends StatelessWidget {
  /// Creates a spinner [size] dp square.
  const InlineSpinner({this.size = defaultSize, super.key});

  /// The default side, the dense icon size.
  static const double defaultSize = AppIconSize.dense;

  /// The stroke width at inline sizes.
  static const double strokeWidth = 2;

  /// The side of the spinner.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CircularProgressIndicator(strokeWidth: strokeWidth),
  );
}
