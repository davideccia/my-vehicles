import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../domain/forms/refuel_form.dart';
import '../../../domain/models/save_record_error.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_refuel.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/adaptive_form.dart';
import '../../core/widgets/form_fields.dart';
import '../../core/widgets/record_dropdowns.dart';
import '../../core/widgets/tank_gauge.dart';
import '../../core/widgets/toggle_row.dart';

/// Shows the add/edit refuel form; completes with the saved refuel, or null
/// when cancelled.
///
/// [refuel] null adds (the result has an empty id), otherwise edits it (the
/// result keeps its id); a new one starts on [vehicleId] when given. [vehicles]
/// are the choices of the vehicle field. See [RefuelForm.onSubmit] for saving
/// inside the form.
Future<VehicleRefuel?> showRefuelForm(
  BuildContext context, {
  required List<Vehicle> vehicles,
  VehicleRefuel? refuel,
  String? vehicleId,
  FormSubmitCallback<VehicleRefuel>? onSubmit,
}) => showAdaptiveForm<VehicleRefuel>(
  context,
  builder: (_) => RefuelForm(
    vehicles: vehicles,
    refuel: refuel,
    vehicleId: vehicleId,
    onSubmit: onSubmit,
  ),
);

/// The refuel form (`docs/04-ui.md` §3.2): vehicle, date, unit and total
/// price, quantity, odometer, optional place and optional tank level.
///
/// The quantity is computed from the prices until the user types in it
/// ([RefuelFormInput]'s auto-compute). The tank level is a 0–100 slider in
/// steps of 5 with a [TankGauge] preview, shown while its switch is on.
/// Validation is [RefuelFormValidator]'s; errors show after the first
/// submit. An [OdometerTooLowError] from [onSubmit] shows under the
/// odometer, any other save failure in the form's error banner.
class RefuelForm extends StatefulWidget {
  /// Creates the form for [refuel], or for a new one when null.
  const RefuelForm({
    required this.vehicles,
    this.refuel,
    this.vehicleId,
    this.onSubmit,
    this.validator = const RefuelFormValidator(),
    this.now = DateTime.now,
    super.key,
  });

  /// The vehicles to choose from; a new refuel starts on the first one.
  final List<Vehicle> vehicles;

  /// The edited refuel, or null to add one.
  final VehicleRefuel? refuel;

  /// The vehicle a new refuel starts on (e.g. the screen's vehicle filter);
  /// ignored when editing or when not among [vehicles].
  final String? vehicleId;

  /// Saves the refuel with the form still open; null to close with it
  /// right away and let the caller save.
  final FormSubmitCallback<VehicleRefuel>? onSubmit;

  /// The validator.
  final RefuelFormValidator validator;

  /// The clock giving a new refuel's default date; tests fix it.
  final DateTime Function() now;

  /// The tank slider's step count: 20 steps of 5% (design decision 12).
  static const int tankDivisions = 20;

  @override
  State<RefuelForm> createState() => _RefuelFormState();
}

class _RefuelFormState extends State<RefuelForm>
    with AdaptiveFormStateMixin<RefuelForm, VehicleRefuel> {
  late RefuelFormInput _input = switch (widget.refuel) {
    final refuel? => RefuelFormInput.fromRefuel(refuel),
    null => RefuelFormInput(
      date: _today(widget.now()),
      vehicleId: initialVehicleId(widget.vehicles, widget.vehicleId),
    ),
  };

  // Controlled: the form rewrites the quantity when the prices change.
  late final _litersController = TextEditingController(text: _input.liters);

  static DateTime _today(DateTime now) =>
      DateTime.utc(now.year, now.month, now.day);

  @override
  void dispose() {
    _litersController.dispose();
    super.dispose();
  }

  @override
  FormSubmitCallback<VehicleRefuel>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, VehicleRefuel> validate() =>
      widget.validator.validate(_input);

  void _edit(RefuelFormInput Function(RefuelFormInput input) change) =>
      updateForm(() {
        _input = change(_input);
        if (_litersController.text != _input.liters) {
          _litersController.text = _input.liters;
        }
      });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.refuel != null;
    final errors = widget.validator.visibleErrors(
      _input,
      submitAttempted: submitAttempted,
    );
    final error = submitError;
    return AdaptiveFormScaffold(
      title: editing ? l10n.actionEditRefuel : l10n.actionAddRefuel,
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
        DateFormField(
          label: l10n.labelDate,
          value: _input.date,
          onChanged: (date) {
            if (date != null) _edit((i) => i.copyWith(date: date));
          },
        ),
        FormFieldRow(
          first: DecimalFormField(
            label: l10n.labelUnitPrice,
            initialValue: _input.unitPrice,
            errorText: fieldErrorText(l10n, errors.unitPrice),
            onChanged: (text) => _edit((i) => i.withUnitPrice(text)),
          ),
          second: DecimalFormField(
            label: l10n.labelTotalPrice,
            initialValue: _input.totalPrice,
            errorText: fieldErrorText(l10n, errors.totalPrice),
            onChanged: (text) => _edit((i) => i.withTotalPrice(text)),
          ),
        ),
        DecimalFormField(
          label: l10n.labelLiters,
          controller: _litersController,
          suffixText: 'L',
          helperText: _input.userEditedLiters
              ? null
              : l10n.helperLitersComputed,
          errorText: fieldErrorText(l10n, errors.liters),
          onChanged: (text) => _edit((i) => i.withLiters(text)),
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
          textInputAction: TextInputAction.done,
          onChanged: (text) => _edit((i) => i.copyWith(place: text)),
        ),
        _TankLevelSection(
          enabled: _input.tankStatusEnabled,
          level: _input.tankStatus,
          onEnabledChanged: (on) =>
              _edit((i) => i.copyWith(tankStatusEnabled: on)),
          onLevelChanged: (level) =>
              _edit((i) => i.copyWith(tankStatus: level)),
        ),
      ],
    );
  }
}

/// The tank level switch and, while on, the slider with the gauge preview
/// (`docs/07-design-system.md` §6.3).
class _TankLevelSection extends StatelessWidget {
  const _TankLevelSection({
    required this.enabled,
    required this.level,
    required this.onEnabledChanged,
    required this.onLevelChanged,
  });

  final bool enabled;
  final double level;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<double> onLevelChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final percent = level.toInt();
    return AnimatedSize(
      duration: AppMotion.durationOf(context, AppMotion.medium),
      curve: AppMotion.standard,
      alignment: AlignmentDirectional.topStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToggleRow(
            label: l10n.labelTankStatus,
            value: enabled,
            onChanged: onEnabledChanged,
          ),
          if (enabled) ...[
            Semantics(
              label: l10n.labelTankStatus,
              child: Slider(
                value: level.clamp(0, 100),
                max: 100,
                divisions: RefuelForm.tankDivisions,
                label: '$percent%',
                semanticFormatterCallback: (value) => '${value.toInt()}%',
                onChanged: onLevelChanged,
              ),
            ),
            // The slider already announces the level.
            ExcludeSemantics(child: TankGauge(level: percent)),
          ],
        ],
      ),
    );
  }
}
