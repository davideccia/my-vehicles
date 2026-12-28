import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../domain/forms/vehicle_form.dart';
import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/save_vehicle_error.dart';
import '../../../domain/models/vehicle.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/adaptive_form.dart';
import '../../core/widgets/form_fields.dart';
import '../../core/widgets/labeled_dropdown.dart';
import '../../core/widgets/vehicle_color_picker.dart';

/// Shows the add/edit vehicle form; completes with the saved vehicle, or
/// null when cancelled.
///
/// [vehicle] null adds (the result has an empty id), otherwise edits it
/// (the result keeps its id). See [VehicleForm.onSubmit] for saving inside
/// the form.
Future<Vehicle?> showVehicleForm(
  BuildContext context, {
  Vehicle? vehicle,
  FormSubmitCallback<Vehicle>? onSubmit,
}) => showAdaptiveForm<Vehicle>(
  context,
  builder: (_) => VehicleForm(vehicle: vehicle, onSubmit: onSubmit),
);

/// The vehicle form (`docs/04-ui.md` §3.1): colour, plate (upper case while
/// typing), brand, model, fuel type and unit, year, purchase odometer and
/// an optional, clearable purchase date.
///
/// Validation is [VehicleFormValidator]'s; errors show after the first
/// submit. A [DuplicatePlateError] from [onSubmit] shows under the plate,
/// any other save failure in the form's error banner.
class VehicleForm extends StatefulWidget {
  /// Creates the form for [vehicle], or for a new one when null.
  const VehicleForm({
    this.vehicle,
    this.onSubmit,
    this.validator = const VehicleFormValidator(),
    super.key,
  });

  /// The edited vehicle, or null to add one.
  final Vehicle? vehicle;

  /// Saves the vehicle with the form still open; null to close with it
  /// right away and let the caller save.
  final FormSubmitCallback<Vehicle>? onSubmit;

  /// The validator; tests inject one with a fixed clock.
  final VehicleFormValidator validator;

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm>
    with AdaptiveFormStateMixin<VehicleForm, Vehicle> {
  late VehicleFormInput _input = switch (widget.vehicle) {
    final vehicle? => VehicleFormInput.fromVehicle(vehicle),
    null => const VehicleFormInput(),
  };

  @override
  FormSubmitCallback<Vehicle>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, Vehicle> validate() =>
      widget.validator.validate(_input);

  void _edit(VehicleFormInput Function(VehicleFormInput input) change) =>
      updateForm(() => _input = change(_input));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.vehicle != null;
    final errors = widget.validator.visibleErrors(
      _input,
      submitAttempted: submitAttempted,
    );
    final error = submitError;
    return AdaptiveFormScaffold(
      title: editing ? l10n.actionEditVehicle : l10n.actionAddVehicle,
      submitLabel: editing ? l10n.actionSave : l10n.actionAdd,
      onSubmit: submitOrNull,
      submitting: submitting,
      formError: error == null || error is DuplicatePlateError
          ? null
          : l10n.errorUnknown,
      children: [
        VehicleColorPicker(
          selected: _input.color,
          onChanged: (color) => _edit((i) => i.copyWith(color: color)),
        ),
        FormTextField(
          label: l10n.labelPlateNumber,
          initialValue: _input.plateNumber,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: const [UpperCaseTextFormatter()],
          errorText:
              fieldErrorText(l10n, errors.plateNumber) ??
              (error is DuplicatePlateError
                  ? l10n.errorVehicleDuplicatePlate
                  : null),
          onChanged: (text) => _edit((i) => i.copyWith(plateNumber: text)),
        ),
        FormFieldRow(
          first: FormTextField(
            label: l10n.labelBrand,
            initialValue: _input.brand,
            textCapitalization: TextCapitalization.words,
            errorText: fieldErrorText(l10n, errors.brand),
            onChanged: (text) => _edit((i) => i.copyWith(brand: text)),
          ),
          second: FormTextField(
            label: l10n.labelModel,
            initialValue: _input.model,
            textCapitalization: TextCapitalization.words,
            errorText: fieldErrorText(l10n, errors.model),
            onChanged: (text) => _edit((i) => i.copyWith(model: text)),
          ),
        ),
        FormFieldRow(
          first: LabeledDropdown<FuelType>(
            label: l10n.labelFuelType,
            selected: _input.fuelType,
            options: [
              for (final type in FuelType.values)
                DropdownOption(value: type, label: fuelTypeLabel(l10n, type)),
            ],
            onSelected: (type) => _edit((i) => i.copyWith(fuelType: type)),
          ),
          second: LabeledDropdown<FuelUnit>(
            label: l10n.labelFuelUnit,
            selected: _input.fuelUnit,
            options: [
              for (final unit in FuelUnit.values)
                DropdownOption(value: unit, label: _fuelUnitLabel(l10n, unit)),
            ],
            onSelected: (unit) => _edit((i) => i.copyWith(fuelUnit: unit)),
          ),
        ),
        IntegerFormField(
          label: l10n.labelYear,
          initialValue: _input.year,
          maxLength: 4,
          errorText: fieldErrorText(l10n, errors.year),
          onChanged: (text) => _edit((i) => i.copyWith(year: text)),
        ),
        IntegerFormField(
          label: l10n.labelPurchaseOdometer,
          initialValue: _input.purchaseOdometer,
          suffixText: 'km',
          textInputAction: TextInputAction.done,
          errorText: fieldErrorText(l10n, errors.purchaseOdometer),
          onChanged: (text) => _edit((i) => i.copyWith(purchaseOdometer: text)),
        ),
        DateFormField(
          label: l10n.labelPurchaseDate,
          value: _input.purchaseDate,
          clearable: true,
          onChanged: (date) =>
              _edit((i) => i.copyWith(purchaseDate: () => date)),
        ),
      ],
    );
  }
}

/// The localized name of [type], e.g. "Benzina".
String fuelTypeLabel(AppLocalizations l10n, FuelType type) => switch (type) {
  FuelType.petrol => l10n.fuelTypePetrol,
  FuelType.diesel => l10n.fuelTypeDiesel,
};

String _fuelUnitLabel(AppLocalizations l10n, FuelUnit unit) => switch (unit) {
  FuelUnit.liters => l10n.fuelUnitLiters,
};
