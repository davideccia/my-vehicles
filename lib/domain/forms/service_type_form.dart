import '../models/vehicle_service_type.dart';
import 'form_validation.dart';

/// The raw input of the service type form.
class const ServiceTypeFormInput({
  /// The icon key; the UI defaults it to the first icon option.
  required final String icon,

  /// The id of the edited service type, or empty for a new one.
  final String id = '',

  /// The label, as typed.
  final String label = '',
}) {
  /// The input prefilled from an [existing] service type, for editing it.
  factory ServiceTypeFormInput.fromServiceType(VehicleServiceType existing) =>
      ServiceTypeFormInput(
        id: existing.id,
        label: existing.label,
        icon: existing.icon,
      );

  /// Returns a copy of this input with the given fields replaced.
  ServiceTypeFormInput copyWith({String? label, String? icon}) =>
      ServiceTypeFormInput(
        id: id,
        label: label ?? this.label,
        icon: icon ?? this.icon,
      );
}

/// The per-field errors of the service type form; null means valid.
class const ServiceTypeFormErrors({
  /// The label is blank.
  final FieldError? label,
}) implements FormErrors {
  @override
  bool get hasErrors => label != null;

  @override
  bool operator ==(Object other) =>
      other is ServiceTypeFormErrors && other.label == label;

  @override
  int get hashCode => label.hashCode;

  @override
  String toString() => 'ServiceTypeFormErrors(label: $label)';
}

/// Validates the service type form: the label must not be blank and is
/// saved trimmed. Labels need not be unique.
final class ServiceTypeFormValidator
    extends
        FormValidator<
          ServiceTypeFormInput,
          ServiceTypeFormErrors,
          VehicleServiceType
        > {
  /// Creates the validator.
  const ServiceTypeFormValidator();

  @override
  ServiceTypeFormErrors get noErrors => const ServiceTypeFormErrors();

  @override
  FormValidation<ServiceTypeFormErrors, VehicleServiceType> validate(
    ServiceTypeFormInput input,
  ) => outcome(
    ServiceTypeFormErrors(label: requiredTextError(input.label)),
    () => VehicleServiceType(
      id: input.id,
      icon: input.icon,
      label: input.label.trim(),
    ),
  );
}

/// The icon [keys] matching the icon search [query]: those containing the
/// trimmed query, ignoring case; all of them when the query is blank.
List<String> iconKeysMatching(Iterable<String> keys, String query) {
  final needle = query.trim().toLowerCase();
  return [
    for (final key in keys)
      if (key.toLowerCase().contains(needle)) key,
  ];
}
