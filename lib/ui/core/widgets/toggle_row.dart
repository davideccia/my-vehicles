import 'package:material_ui/material_ui.dart';

/// A full-width row with a label and a trailing switch where the whole row
/// toggles (the refuel form's "Livello serbatoio", the Settings
/// notifications switch).
///
/// A thin [SwitchListTile] with the form's insets: one tap target of at
/// least 48dp, switch semantics with the label, and no reaction at all
/// while disabled.
class ToggleRow extends StatelessWidget {
  /// Creates a row labelled [label] whose switch shows [value].
  const ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.subtitle,
    this.icon,
    this.contentPadding = EdgeInsets.zero,
    super.key,
  });

  /// The row's label.
  final String label;

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value when the row or the switch is tapped.
  final ValueChanged<bool> onChanged;

  /// Whether the row reacts to taps.
  final bool enabled;

  /// A one-line explanation under [label], if any.
  final String? subtitle;

  /// A decorative icon before [label], if any (Settings rows, like the
  /// Lingua field's globe); not announced by screen readers.
  final IconData? icon;

  /// The space around the label and the switch; none by default, to line
  /// up with the form fields.
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      value: value,
      onChanged: enabled ? onChanged : null,
      contentPadding: contentPadding,
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: enabled ? null : theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: switch (subtitle) {
        final subtitle? => Text(subtitle),
        null => null,
      },
      secondary: switch (icon) {
        final icon? => Icon(icon),
        null => null,
      },
    );
  }
}
