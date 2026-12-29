/// Text, number and date fields of the entity forms, used inside an
/// `AdaptiveFormScaffold`.
///
/// The fields hold no validation: the form passes the text of its
/// validator's errors as [FormTextField.errorText] (see [fieldErrorText]).
/// Number fields keep the raw text the domain parsers read
/// (`parseDigits`, `parseDecimal`): never put display-formatted numbers in
/// them.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/forms/form_validation.dart';
import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/typography.dart';

/// The message of a validator [error], or null when the field is valid.
String? fieldErrorText(AppLocalizations l10n, FieldError? error) =>
    switch (error) {
      null => null,
      FieldError.required => l10n.errorRequiredField,
      FieldError.notPositive => l10n.errorNotPositive,
      FieldError.invalidYear => l10n.errorInvalidYear,
      FieldError.tooLarge => l10n.errorTooLarge,
    };

/// An outlined text field with a floating [label] and the error state while
/// [errorText] is set.
///
/// Uncontrolled by default: it starts from [initialValue] and reports edits
/// through [onChanged]. Pass a [controller] instead when the form rewrites
/// the text itself (e.g. the refuel quantity computed from the prices).
class FormTextField extends StatefulWidget {
  /// Creates a text field labelled [label].
  const FormTextField({
    required this.label,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.errorText,
    this.helperText,
    this.suffixText,
    this.keyboardType,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.textAlign = TextAlign.start,
    this.style,
    this.minLines,
    this.maxLines = 1,
    this.enabled = true,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'Pass either initialValue or controller',
       );

  /// The floating label, e.g. "Marca".
  final String label;

  /// Called with the new text on every edit.
  final ValueChanged<String>? onChanged;

  /// The starting text when no [controller] is given.
  final String? initialValue;

  /// Owns the text when the form must set it; see the class docs.
  final TextEditingController? controller;

  /// The error shown under the field; null for none.
  final String? errorText;

  /// Supporting text shown under the field while it has no error.
  final String? helperText;

  /// A unit after the text: `km`, `L`, `€`.
  final String? suffixText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// Rewrites the text while typing (digits only, upper case, ...).
  final List<TextInputFormatter>? inputFormatters;

  /// The keyboard's automatic capitalization.
  final TextCapitalization textCapitalization;

  /// The keyboard's action button: "next" except on multiline fields.
  final TextInputAction textInputAction;

  /// The text alignment: end for numbers.
  final TextAlign textAlign;

  /// The input text style; defaults to the theme's.
  final TextStyle? style;

  /// The minimum number of lines (multiline notes).
  final int? minLines;

  /// The maximum number of lines; null grows without limit.
  final int? maxLines;

  /// Whether the field accepts input.
  final bool enabled;

  @override
  State<FormTextField> createState() => _FormTextFieldState();
}

class _FormTextFieldState extends State<FormTextField> {
  TextEditingController? _ownController;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownController ??= TextEditingController(text: widget.initialValue));

  @override
  void dispose() {
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: widget.onChanged,
    enabled: widget.enabled,
    keyboardType: widget.keyboardType,
    inputFormatters: widget.inputFormatters,
    textCapitalization: widget.textCapitalization,
    textInputAction: widget.textInputAction,
    textAlign: widget.textAlign,
    style: widget.style,
    minLines: widget.minLines,
    maxLines: widget.maxLines,
    decoration: InputDecoration(
      labelText: widget.label,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      errorText: widget.errorText,
      helperText: widget.helperText,
      suffixText: widget.suffixText,
    ),
  );
}

TextStyle? _numberStyle(BuildContext context) {
  final base = Theme.of(context).textTheme.bodyLarge;
  return base == null ? null : AppTextStyles.tabular(base);
}

/// A whole-number field: digits only while typing, numeric keyboard,
/// end-aligned tabular figures and an optional unit [suffixText] (`km`).
///
/// For odometers, the vehicle year and the reminder interval; the text is
/// read back with `parseDigits`.
class IntegerFormField extends StatelessWidget {
  /// Creates a digits-only field labelled [label].
  const IntegerFormField({
    required this.label,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.errorText,
    this.helperText,
    this.suffixText,
    this.maxLength,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  /// See [FormTextField.label].
  final String label;

  /// See [FormTextField.onChanged].
  final ValueChanged<String>? onChanged;

  /// See [FormTextField.initialValue].
  final String? initialValue;

  /// See [FormTextField.controller].
  final TextEditingController? controller;

  /// See [FormTextField.errorText].
  final String? errorText;

  /// See [FormTextField.helperText].
  final String? helperText;

  /// See [FormTextField.suffixText].
  final String? suffixText;

  /// The maximum number of digits (4 for a year), or null for no limit.
  final int? maxLength;

  /// See [FormTextField.textInputAction].
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => FormTextField(
    label: label,
    onChanged: onChanged,
    initialValue: initialValue,
    controller: controller,
    errorText: errorText,
    helperText: helperText,
    suffixText: suffixText,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      if (maxLength case final max?) LengthLimitingTextInputFormatter(max),
    ],
    textInputAction: textInputAction,
    textAlign: TextAlign.end,
    style: _numberStyle(context),
  );
}

/// A decimal-number field accepting `,` or `.` as separator, with the
/// decimal keyboard, end-aligned tabular figures and an optional unit
/// [suffixText] (`€`, `L`).
///
/// For prices, quantities and amounts; the text is read back with
/// `parseDecimal` and edit forms prefill it with `formatDecimal`.
class DecimalFormField extends StatelessWidget {
  /// Creates a decimal field labelled [label].
  const DecimalFormField({
    required this.label,
    this.onChanged,
    this.initialValue,
    this.controller,
    this.errorText,
    this.helperText,
    this.suffixText,
    this.textInputAction = TextInputAction.next,
    super.key,
  });

  /// Digits and decimal separators only; signs and spaces are dropped.
  static final allowedCharacters = FilteringTextInputFormatter.allow(
    RegExp('[0-9.,]'),
  );

  /// See [FormTextField.label].
  final String label;

  /// See [FormTextField.onChanged].
  final ValueChanged<String>? onChanged;

  /// See [FormTextField.initialValue].
  final String? initialValue;

  /// See [FormTextField.controller].
  final TextEditingController? controller;

  /// See [FormTextField.errorText].
  final String? errorText;

  /// See [FormTextField.helperText].
  final String? helperText;

  /// See [FormTextField.suffixText].
  final String? suffixText;

  /// See [FormTextField.textInputAction].
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) => FormTextField(
    label: label,
    onChanged: onChanged,
    initialValue: initialValue,
    controller: controller,
    errorText: errorText,
    helperText: helperText,
    suffixText: suffixText,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [allowedCharacters],
    textInputAction: textInputAction,
    textAlign: TextAlign.end,
    style: _numberStyle(context),
  );
}

/// Upper-cases the text while typing (the plate field).
class UpperCaseTextFormatter extends TextInputFormatter {
  /// Creates the formatter.
  const UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// A read-only date field showing [value] as `dd/MM/yyyy` (decision 13);
/// tapping it or its calendar button opens the date picker.
///
/// Dates are calendar days: [value] and the picked date passed to
/// [onChanged] are UTC midnights, as the domain models store them. When
/// [clearable] and a date is set, a clear button sends null (optional
/// dates such as the purchase date).
class DateFormField extends StatefulWidget {
  /// Creates a date field labelled [label].
  const DateFormField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.clearable = false,
    this.errorText,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  /// See [FormTextField.label].
  final String label;

  /// The date shown, or null for an empty field.
  final DateTime? value;

  /// Called with the picked date (UTC midnight), or null when cleared.
  final ValueChanged<DateTime?> onChanged;

  /// Whether a set date can be cleared.
  final bool clearable;

  /// See [FormTextField.errorText].
  final String? errorText;

  /// The earliest pickable day; defaults to 1 January 1900.
  final DateTime? firstDate;

  /// The latest pickable day; defaults to 31 December 2100.
  final DateTime? lastDate;

  @override
  State<DateFormField> createState() => _DateFormFieldState();
}

class _DateFormFieldState extends State<DateFormField> {
  late final _controller = TextEditingController(text: _text(widget.value));

  static String _text(DateTime? date) => date == null ? '' : formatDate(date);

  @override
  void didUpdateWidget(DateFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _controller.text = _text(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final first = widget.firstDate ?? DateTime(1900);
    final last = widget.lastDate ?? DateTime(2100, 12, 31);
    final current = widget.value;
    var initial = current == null
        ? DateTime.now()
        : DateTime(current.year, current.month, current.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      widget.onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextField(
      controller: _controller,
      readOnly: true,
      onTap: _pick,
      style: _numberStyle(context),
      decoration: InputDecoration(
        labelText: widget.label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        errorText: widget.errorText,
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.clearable && widget.value != null)
              IconButton(
                icon: const Icon(AppIcons.clear),
                tooltip: l10n.cdClearDate,
                onPressed: () => widget.onChanged(null),
              ),
            IconButton(
              icon: const Icon(AppIcons.date),
              tooltip: l10n.cdPickDate,
              onPressed: _pick,
            ),
          ],
        ),
      ),
    );
  }
}
