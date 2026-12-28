import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';

/// An outlined text field with a leading [icon] and a trailing clear button
/// while it holds text (the backup URL and API key fields,
/// `docs/07-design-system.md` §6.11).
///
/// Uncontrolled: it starts from [initialValue] and reports every edit,
/// clearing included, through [onChanged]. A new [initialValue] that
/// differs from the text (a value set from outside) replaces it.
class ClearableTextField extends StatefulWidget {
  /// Creates a field labelled [label].
  const ClearableTextField({
    required this.label,
    required this.icon,
    required this.clearTooltip,
    required this.onChanged,
    this.initialValue = '',
    this.hintText,
    this.errorText,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  /// The floating label.
  final String label;

  /// The leading icon.
  final IconData icon;

  /// The clear button's tooltip and semantics label.
  final String clearTooltip;

  /// Called with the new text on every edit.
  final ValueChanged<String> onChanged;

  /// The starting text.
  final String initialValue;

  /// The placeholder shown while the field is empty.
  final String? hintText;

  /// The error under the field; null for none.
  final String? errorText;

  /// Whether to hide the text (API key).
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction textInputAction;

  @override
  State<ClearableTextField> createState() => _ClearableTextFieldState();
}

class _ClearableTextFieldState extends State<ClearableTextField> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void didUpdateWidget(ClearableTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A value set from outside (e.g. the stored settings arriving late);
    // the user's own edits come back equal to the text and change nothing.
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _changed(String text) {
    setState(() {});
    widget.onChanged(text);
  }

  void _clear() {
    _controller.clear();
    _changed('');
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: _changed,
    enabled: widget.enabled,
    obscureText: widget.obscureText,
    autocorrect: !widget.obscureText,
    enableSuggestions: !widget.obscureText,
    keyboardType: widget.keyboardType,
    textInputAction: widget.textInputAction,
    maxLines: 1,
    decoration: InputDecoration(
      labelText: widget.label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      hintText: widget.hintText,
      errorText: widget.errorText,
      prefixIcon: Icon(widget.icon),
      suffixIcon: _controller.text.isEmpty || !widget.enabled
          ? null
          : IconButton(
              icon: const Icon(AppIcons.close),
              tooltip: widget.clearTooltip,
              onPressed: _clear,
            ),
    ),
  );
}
