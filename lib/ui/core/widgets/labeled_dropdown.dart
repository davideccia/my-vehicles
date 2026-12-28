import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// One choice of a [LabeledDropdown].
@immutable
class DropdownOption<T> {
  /// Creates an option showing [label] for [value].
  const DropdownOption({
    required this.value,
    required this.label,
    this.leading,
  });

  /// The value passed to [LabeledDropdown.onSelected].
  final T value;

  /// The text shown in the menu and, once selected, in the field.
  final String label;

  /// A widget before the label in the menu: a 12dp `ColorDot` for vehicles,
  /// the type icon for service types.
  final Widget? leading;
}

/// A full-width, read-only select field over a fixed list of options
/// (`docs/07-design-system.md` §6.6): the form dropdowns for vehicle,
/// service type, fuel type and language.
///
/// A thin [DropdownMenu] with the design's settings: full width
/// (`expandedInsets: EdgeInsets.zero`), no typing, optional leading widgets
/// per entry, and the error state with [errorText] only while [isError]
/// (forms show errors after the first submit).
class LabeledDropdown<T> extends StatelessWidget {
  /// Creates a dropdown over [options] with [selected] chosen.
  const LabeledDropdown({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.label,
    this.isError = false,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  /// The choices, in menu order.
  final List<DropdownOption<T>> options;

  /// The selected value, or null for none. Must be the value of one of
  /// [options] to be shown.
  final T? selected;

  /// Called with the value of the chosen option.
  final ValueChanged<T> onSelected;

  /// The field label, e.g. "Veicolo".
  final String? label;

  /// Whether to show the field in its error state.
  final bool isError;

  /// The supporting text shown under the field while [isError].
  final String? errorText;

  /// Whether the field can be opened.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.value == selected).firstOrNull;
    return DropdownMenu<T>(
      // Rebuild the field's text when the selection changes from outside.
      key: ValueKey<Object?>(selected),
      initialSelection: current?.value,
      enabled: enabled,
      requestFocusOnTap: false,
      enableFilter: false,
      enableSearch: false,
      expandedInsets: EdgeInsets.zero,
      label: switch (label) {
        final text? => Text(text),
        null => null,
      },
      leadingIcon: switch (current?.leading) {
        final leading? => Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.md,
            end: AppSpacing.sm,
          ),
          child: leading,
        ),
        null => null,
      },
      errorText: isError ? errorText : null,
      onSelected: (value) {
        if (value is T) onSelected(value);
      },
      dropdownMenuEntries: [
        for (final option in options)
          DropdownMenuEntry<T>(
            value: option.value,
            label: option.label,
            leadingIcon: option.leading,
          ),
      ],
    );
  }
}
