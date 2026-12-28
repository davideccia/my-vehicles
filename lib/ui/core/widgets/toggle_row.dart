import 'package:material_ui/material_ui.dart';

/// A full-width row with a label and a trailing switch where the whole row
/// toggles (the refuel form's "Livello serbatoio", `docs/07-design-system.md`
/// §6.3).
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      value: value,
      onChanged: enabled ? onChanged : null,
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: enabled ? null : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
