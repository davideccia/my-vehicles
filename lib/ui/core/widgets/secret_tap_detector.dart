import 'package:material_ui/material_ui.dart';

/// Calls [onTriggered] every [taps]-th tap on [child], then starts counting
/// again (`docs/04-ui.md` §2: the Settings title opens the demo-data dialog
/// after 5 taps).
///
/// It is a hidden gesture, not a control: it adds no semantics, so screen
/// readers do not announce [child] as an unnamed button. The count lives as
/// long as this widget's state (no timeout between taps, as in the Kotlin
/// app).
class SecretTapDetector extends StatefulWidget {
  const SecretTapDetector({
    super.key,
    this.taps = 5,
    required this.onTriggered,
    required this.child,
  }) : assert(taps > 0, 'taps must be positive');

  /// How many taps trigger [onTriggered].
  final int taps;

  /// Called on the [taps]-th tap.
  final VoidCallback onTriggered;

  /// The tappable content.
  final Widget child;

  @override
  State<SecretTapDetector> createState() => _SecretTapDetectorState();
}

class _SecretTapDetectorState extends State<SecretTapDetector> {
  int _count = 0;

  void _onTap() {
    _count++;
    if (_count >= widget.taps) {
      _count = 0;
      widget.onTriggered();
    }
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: _onTap,
    child: widget.child,
  );
}
