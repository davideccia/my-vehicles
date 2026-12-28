import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../domain/forms/reminder_form.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/adaptive_form.dart';
import '../../core/widgets/form_fields.dart';
import '../../core/widgets/record_dropdowns.dart';

/// Shows the add/edit service reminder form; completes with the saved reminder,
/// or null when cancelled.
///
/// [reminder] null adds (the result has an empty id), otherwise edits it (the
/// result keeps its id); a new one starts on [vehicleId] when given. [vehicles]
/// and [serviceTypes] are the dropdown choices. See [ReminderForm.onSubmit] for
/// saving inside the form.
Future<VehicleServiceReminder?> showReminderForm(
  BuildContext context, {
  required List<Vehicle> vehicles,
  required List<VehicleServiceType> serviceTypes,
  VehicleServiceReminder? reminder,
  String? vehicleId,
  FormSubmitCallback<VehicleServiceReminder>? onSubmit,
}) => showAdaptiveForm<VehicleServiceReminder>(
  context,
  builder: (_) => ReminderForm(
    vehicles: vehicles,
    serviceTypes: serviceTypes,
    reminder: reminder,
    vehicleId: vehicleId,
    onSubmit: onSubmit,
  ),
);

/// The service reminder form (`docs/04-ui.md` §3.5): vehicle, service type
/// (with its icon) and the interval in km.
///
/// A new reminder starts on the first vehicle and the first service type.
/// Validation is [ReminderFormValidator]'s (the interval must be a whole
/// number greater than zero); errors show after the first submit. A save
/// failure from [onSubmit] shows in the form's error banner.
class ReminderForm extends StatefulWidget {
  /// Creates the form for [reminder], or for a new one when null.
  const ReminderForm({
    required this.vehicles,
    required this.serviceTypes,
    this.reminder,
    this.vehicleId,
    this.onSubmit,
    this.validator = const ReminderFormValidator(),
    super.key,
  });

  /// The vehicles to pick from, in menu order.
  final List<Vehicle> vehicles;

  /// The service types to pick from, in menu order.
  final List<VehicleServiceType> serviceTypes;

  /// The edited reminder, or null to add one.
  final VehicleServiceReminder? reminder;

  /// The vehicle a new reminder starts on (e.g. the screen's vehicle filter);
  /// ignored when editing or when not among [vehicles].
  final String? vehicleId;

  /// Saves the reminder with the form still open; null to close with it
  /// right away and let the caller save.
  final FormSubmitCallback<VehicleServiceReminder>? onSubmit;

  /// The validator.
  final ReminderFormValidator validator;

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm>
    with AdaptiveFormStateMixin<ReminderForm, VehicleServiceReminder> {
  late ReminderFormInput _input = switch (widget.reminder) {
    final reminder? => ReminderFormInput.fromReminder(reminder),
    null => ReminderFormInput(
      vehicleId: initialVehicleId(widget.vehicles, widget.vehicleId),
      vehicleServiceTypeId: widget.serviceTypes.firstOrNull?.id ?? '',
    ),
  };

  @override
  FormSubmitCallback<VehicleServiceReminder>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, VehicleServiceReminder> validate() =>
      widget.validator.validate(_input);

  void _edit(ReminderFormInput Function(ReminderFormInput input) change) =>
      updateForm(() => _input = change(_input));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.reminder != null;
    final errors = widget.validator.visibleErrors(
      _input,
      submitAttempted: submitAttempted,
    );
    return AdaptiveFormScaffold(
      title: editing
          ? l10n.actionEditServiceReminder
          : l10n.actionAddServiceReminder,
      submitLabel: editing ? l10n.actionSave : l10n.actionAdd,
      onSubmit: submitOrNull,
      submitting: submitting,
      formError: submitError == null ? null : l10n.errorUnknown,
      children: [
        VehicleDropdown(
          vehicles: widget.vehicles,
          selectedId: _input.vehicleId,
          errorText: fieldErrorText(l10n, errors.vehicleId),
          onSelected: (id) => _edit((i) => i.copyWith(vehicleId: id)),
        ),
        ServiceTypeDropdown(
          serviceTypes: widget.serviceTypes,
          selectedId: _input.vehicleServiceTypeId,
          errorText: fieldErrorText(l10n, errors.vehicleServiceTypeId),
          onSelected: (id) =>
              _edit((i) => i.copyWith(vehicleServiceTypeId: id)),
        ),
        IntegerFormField(
          label: l10n.labelEveryKm,
          initialValue: _input.every,
          suffixText: 'km',
          textInputAction: TextInputAction.done,
          errorText: fieldErrorText(l10n, errors.every),
          onChanged: (text) => _edit((i) => i.copyWith(every: text)),
        ),
      ],
    );
  }
}
