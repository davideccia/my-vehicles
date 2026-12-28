import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../domain/forms/service_form.dart';
import '../../../domain/models/save_record_error.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/adaptive_form.dart';
import '../../core/widgets/form_fields.dart';
import '../../core/widgets/record_dropdowns.dart';

/// Shows the add/edit service form; completes with the saved service, or null
/// when cancelled.
///
/// [service] null adds (the result has an empty id), otherwise edits it (the
/// result keeps its id); a new one starts on [vehicleId] when given. [vehicles]
/// and [serviceTypes] are the dropdown choices. See [ServiceForm.onSubmit] for
/// saving inside the form.
Future<VehicleService?> showServiceForm(
  BuildContext context, {
  required List<Vehicle> vehicles,
  required List<VehicleServiceType> serviceTypes,
  VehicleService? service,
  String? vehicleId,
  FormSubmitCallback<VehicleService>? onSubmit,
}) => showAdaptiveForm<VehicleService>(
  context,
  builder: (_) => ServiceForm(
    vehicles: vehicles,
    serviceTypes: serviceTypes,
    service: service,
    vehicleId: vehicleId,
    onSubmit: onSubmit,
  ),
);

/// The service form (`docs/04-ui.md` §3.3): vehicle, service type (with its
/// icon), date (today by default), amount, odometer, and optional place and
/// notes.
///
/// A new service starts on the first vehicle and the first service type.
/// Validation is [ServiceFormValidator]'s; errors show after the first
/// submit. An [OdometerTooLowError] from [onSubmit] shows under the
/// odometer, any other save failure in the form's error banner.
class ServiceForm extends StatefulWidget {
  /// Creates the form for [service], or for a new one when null.
  const ServiceForm({
    required this.vehicles,
    required this.serviceTypes,
    this.service,
    this.vehicleId,
    this.onSubmit,
    this.validator = const ServiceFormValidator(),
    this.clock = DateTime.now,
    super.key,
  });

  /// The vehicles to pick from, in menu order.
  final List<Vehicle> vehicles;

  /// The service types to pick from, in menu order.
  final List<VehicleServiceType> serviceTypes;

  /// The edited service, or null to add one.
  final VehicleService? service;

  /// The vehicle a new service starts on (e.g. the screen's vehicle filter);
  /// ignored when editing or when not among [vehicles].
  final String? vehicleId;

  /// Saves the service with the form still open; null to close with it
  /// right away and let the caller save.
  final FormSubmitCallback<VehicleService>? onSubmit;

  /// The validator.
  final ServiceFormValidator validator;

  /// The clock giving a new service's default date; tests fix it.
  final DateTime Function() clock;

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm>
    with AdaptiveFormStateMixin<ServiceForm, VehicleService> {
  late ServiceFormInput _input = switch (widget.service) {
    final service? => ServiceFormInput.fromService(service),
    null => ServiceFormInput(
      date: _today(widget.clock()),
      vehicleId: initialVehicleId(widget.vehicles, widget.vehicleId),
      vehicleServiceTypeId: widget.serviceTypes.firstOrNull?.id ?? '',
    ),
  };

  static DateTime _today(DateTime now) =>
      DateTime.utc(now.year, now.month, now.day);

  @override
  FormSubmitCallback<VehicleService>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, VehicleService> validate() =>
      widget.validator.validate(_input);

  void _edit(ServiceFormInput Function(ServiceFormInput input) change) =>
      updateForm(() => _input = change(_input));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.service != null;
    final errors = widget.validator.visibleErrors(
      _input,
      submitAttempted: submitAttempted,
    );
    final error = submitError;
    return AdaptiveFormScaffold(
      title: editing ? l10n.actionEditService : l10n.actionAddService,
      submitLabel: editing ? l10n.actionSave : l10n.actionAdd,
      onSubmit: submitOrNull,
      submitting: submitting,
      formError: error == null || error is OdometerTooLowError
          ? null
          : l10n.errorUnknown,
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
        DateFormField(
          label: l10n.labelDate,
          value: _input.date,
          onChanged: (date) {
            if (date != null) _edit((i) => i.copyWith(date: date));
          },
        ),
        DecimalFormField(
          label: l10n.labelAmount,
          initialValue: _input.amount,
          errorText: fieldErrorText(l10n, errors.amount),
          onChanged: (text) => _edit((i) => i.copyWith(amount: text)),
        ),
        IntegerFormField(
          label: l10n.labelOdometer,
          initialValue: _input.odometer,
          suffixText: 'km',
          errorText:
              fieldErrorText(l10n, errors.odometer) ??
              switch (error) {
                OdometerTooLowError(:final maxOdometer) =>
                  l10n.errorOdometerTooLow(maxOdometer),
                _ => null,
              },
          onChanged: (text) => _edit((i) => i.copyWith(odometer: text)),
        ),
        FormTextField(
          label: l10n.labelPlace,
          initialValue: _input.place,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (text) => _edit((i) => i.copyWith(place: text)),
        ),
        FormTextField(
          label: l10n.labelNotes,
          initialValue: _input.notes,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.newline,
          minLines: 3,
          maxLines: 6,
          onChanged: (text) => _edit((i) => i.copyWith(notes: text)),
        ),
      ],
    );
  }
}
