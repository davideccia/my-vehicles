import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../domain/forms/service_type_form.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../core/l10n/l10n.dart';
import '../../core/service_icons.dart';
import '../../core/widgets/adaptive_form.dart';
import '../../core/widgets/form_fields.dart';
import 'service_icon_picker.dart';

/// Shows the add/edit service type form; completes with the saved type, or
/// null when cancelled.
///
/// [serviceType] null adds (the result has an empty id), otherwise edits it
/// (the result keeps its id). See [ServiceTypeForm.onSubmit] for saving
/// inside the form.
Future<VehicleServiceType?> showServiceTypeForm(
  BuildContext context, {
  VehicleServiceType? serviceType,
  FormSubmitCallback<VehicleServiceType>? onSubmit,
}) => showAdaptiveForm<VehicleServiceType>(
  context,
  builder: (_) => ServiceTypeForm(serviceType: serviceType, onSubmit: onSubmit),
);

/// The service type form (`docs/04-ui.md` §3.4): a required name, saved
/// trimmed, and the icon from a [ServiceIconPicker] (search, grid, scrolled
/// to the current icon on open).
///
/// A new type starts with the [defaultServiceIconKey] icon. An edited type
/// keeps its stored icon key, even one the registry doesn't know, until the
/// user picks another icon, so editing the name never changes stored data.
/// Any save failure shows in the form's error banner.
class ServiceTypeForm extends StatefulWidget {
  /// Creates the form for [serviceType], or for a new one when null.
  const ServiceTypeForm({
    this.serviceType,
    this.onSubmit,
    this.validator = const ServiceTypeFormValidator(),
    super.key,
  });

  /// The edited service type, or null to add one.
  final VehicleServiceType? serviceType;

  /// Saves the type with the form still open; null to close with it right
  /// away and let the caller save.
  final FormSubmitCallback<VehicleServiceType>? onSubmit;

  /// The validator.
  final ServiceTypeFormValidator validator;

  @override
  State<ServiceTypeForm> createState() => _ServiceTypeFormState();
}

class _ServiceTypeFormState extends State<ServiceTypeForm>
    with AdaptiveFormStateMixin<ServiceTypeForm, VehicleServiceType> {
  late ServiceTypeFormInput _input = switch (widget.serviceType) {
    final type? => ServiceTypeFormInput.fromServiceType(type),
    null => const ServiceTypeFormInput(icon: defaultServiceIconKey),
  };

  @override
  FormSubmitCallback<VehicleServiceType>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, VehicleServiceType> validate() =>
      widget.validator.validate(_input);

  void _edit(
    ServiceTypeFormInput Function(ServiceTypeFormInput input) change,
  ) => updateForm(() => _input = change(_input));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.serviceType != null;
    final errors = widget.validator.visibleErrors(
      _input,
      submitAttempted: submitAttempted,
    );
    return AdaptiveFormScaffold(
      title: editing ? l10n.actionEditServiceType : l10n.actionAddServiceType,
      submitLabel: editing ? l10n.actionSave : l10n.actionAdd,
      onSubmit: submitOrNull,
      submitting: submitting,
      formError: submitError == null ? null : l10n.errorUnknown,
      children: [
        FormTextField(
          label: l10n.labelServiceTypeLabel,
          initialValue: _input.label,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          errorText: fieldErrorText(l10n, errors.label),
          onChanged: (text) => _edit((i) => i.copyWith(label: text)),
        ),
        ServiceIconPicker(
          selected: _input.icon,
          onChanged: (key) => _edit((i) => i.copyWith(icon: key)),
        ),
      ],
    );
  }
}
