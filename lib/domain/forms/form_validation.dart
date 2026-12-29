/// Building blocks shared by the pure form validators.
///
/// A form keeps its raw field text in an immutable `*FormInput`; its
/// `*FormValidator` turns that input into a [FormValidation]: either a
/// [ValidForm] holding the built entity or an [InvalidForm] holding one
/// [FieldError] per invalid field. Errors are shown only after the first
/// submit tap ([FormValidator.visibleErrors]); a submit re-validates
/// everything and saves nothing unless the whole form is valid.
///
/// ```dart
/// switch (validator.validate(input)) {
///   case ValidForm(:final value):
///     save(value);
///   case InvalidForm():
///     return; // the view now shows the errors
/// }
/// ```
library;

/// Why a form field is invalid. The UI maps each value to a message.
enum FieldError {
  /// The field is empty or cannot be parsed ("Campo obbligatorio").
  required,

  /// The number parses but is zero or negative.
  ///
  /// A deliberate deviation from the Kotlin app (decision D4), which
  /// accepted any parsable number for prices, liters and amounts.
  notPositive,

  /// The vehicle year is empty, unparsable or out of range
  /// ("Anno non valido").
  invalidYear,

  /// The number is above the field's maximum (e.g. a reminder interval
  /// longer than its unit's `IntervalUnit.maxValue`); the form knows the
  /// limit to show.
  tooLarge,
}

/// The outcome of validating a form input: [ValidForm] or [InvalidForm].
///
/// [E] is the form's per-field error type, [T] the entity it builds.
sealed class FormValidation<E, T> {
  const FormValidation(this.errors);

  /// The per-field errors; none of them set for a [ValidForm].
  final E errors;
}

/// A valid form input and the entity built from it.
final class ValidForm<E, T> extends FormValidation<E, T> {
  /// Creates the outcome for [value]; [errors] must hold no error.
  const ValidForm(super.errors, this.value);

  /// The entity to save, its id empty for a new record.
  final T value;

  @override
  String toString() => 'ValidForm($value)';
}

/// An invalid form input: at least one field of [errors] is set.
final class InvalidForm<E, T> extends FormValidation<E, T> {
  /// Creates the outcome for [errors].
  const InvalidForm(super.errors);

  @override
  String toString() => 'InvalidForm($errors)';
}

/// Per-field errors of one form.
abstract interface class FormErrors {
  /// Whether at least one field has an error.
  bool get hasErrors;
}

/// Validates the raw input [I] of a form into errors [E] and an entity [T].
abstract base class FormValidator<I, E extends FormErrors, T> {
  /// Lets subclasses be const.
  const FormValidator();

  /// The errors value with no field set.
  E get noErrors;

  /// Validates every field of [input] and builds the entity when all pass.
  FormValidation<E, T> validate(I input);

  /// The errors the form shows for [input]: none until [submitAttempted],
  /// then those of [validate].
  E visibleErrors(I input, {required bool submitAttempted}) =>
      submitAttempted ? validate(input).errors : noErrors;

  /// Wraps [errors] and the lazily [build]-ed entity into a
  /// [FormValidation]; [build] runs only when [errors] has none.
  FormValidation<E, T> outcome(E errors, T Function() build) =>
      errors.hasErrors ? InvalidForm(errors) : ValidForm(errors, build());
}

final _digits = RegExp(r'^\d+$');
final _nonDigit = RegExp(r'\D');

/// [text] with every non-digit character removed, for the `onChanged` of
/// digit-only fields (odometers, year, reminder interval).
String digitsOnly(String text) => text.replaceAll(_nonDigit, '');

/// The integer in [text] when it is made of digits only, else null.
///
/// Empty text, signs, separators and spaces all give null, as does a
/// number too large for an `int`.
int? parseDigits(String text) =>
    _digits.hasMatch(text) ? int.tryParse(text) : null;

/// [text] trimmed, or null when nothing is left: optional text fields
/// (place, notes) are stored as null rather than blank.
String? trimToNull(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// The error of a required field that must hold a number greater than
/// zero: [FieldError.required] when [value] is null (empty or
/// unparsable), [FieldError.notPositive] when it is zero or negative.
FieldError? positiveNumberError(num? value) => switch (value) {
  null => FieldError.required,
  <= 0 => FieldError.notPositive,
  _ => null,
};

/// The error of a required, not blank text or id field.
FieldError? requiredTextError(String text) =>
    text.trim().isEmpty ? FieldError.required : null;
