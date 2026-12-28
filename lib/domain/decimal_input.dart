/// Locale-independent decimal text for numeric form fields.
///
/// Form fields always hold `.`-separated text, whatever the app locale, so a
/// value written by [formatDecimal] can always be read back by
/// [parseDecimal]. For locale-aware display text use `Formatters` instead,
/// and never feed its output back into [parseDecimal].
library;

/// Formats [value] with exactly [decimals] fraction digits, a `.` separator
/// and no grouping, e.g. `formatDecimal(1234.5, 2) == '1234.50'`.
///
/// Rounds half away from zero on the binary value of [value], as
/// [num.toStringAsFixed] does. Used to prefill edit forms.
String formatDecimal(num value, int decimals) =>
    value.toStringAsFixed(decimals);

/// Parses user input that uses either `,` or `.` as decimal separator.
///
/// Trims surrounding whitespace first. Returns null for text that is not a
/// number, including grouped input such as `1,234.5`, and for non-finite
/// results (`NaN`, `Infinity`). Negative numbers and exponent notation
/// (`1e3`) are accepted: sign rules belong to the form validators.
double? parseDecimal(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}
