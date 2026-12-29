/// Widget Previewer entries for the shared components in
/// `lib/ui/core/widgets/`, with sample data.
library;

import 'package:material_ui/material_ui.dart';

import '../../../domain/epoch_day.dart';
import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service_reminder.dart';
import '../../../domain/reminder_progress.dart';
import '../app_icons.dart';
import '../themes/dimens.dart';
import '../vehicle_colors.dart';
import '../widgets/color_dot.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/labeled_dropdown.dart';
import '../widgets/loading_state.dart';
import '../widgets/overdue_banner.dart';
import '../widgets/record_card.dart';
import '../widgets/reminder_progress_bar.dart';
import '../widgets/reminder_status_chip.dart';
import '../widgets/section_title.dart';
import '../widgets/service_type_icon_tile.dart';
import '../widgets/status_step_row.dart';
import '../widgets/step_progress.dart';
import '../widgets/tank_gauge.dart';
import '../widgets/toggle_row.dart';
import '../widgets/vehicle_avatar.dart';
import '../widgets/vehicle_filter_chips.dart';
import 'app_preview.dart';

const _vehicles = [
  Vehicle(
    id: 'v1',
    plateNumber: 'AB123CD',
    brand: 'Fiat',
    model: 'Panda',
    year: 2019,
    fuelType: FuelType.petrol,
    fuelUnit: FuelUnit.liters,
    color: '#FFFFFF',
  ),
  Vehicle(
    id: 'v2',
    plateNumber: 'EF456GH',
    brand: 'Fiat',
    model: 'Panda',
    year: 2022,
    fuelType: FuelType.diesel,
    fuelUnit: FuelUnit.liters,
    color: '#0000FF',
  ),
  Vehicle(
    id: 'v3',
    plateNumber: 'IL789MN',
    brand: 'Alfa Romeo',
    model: 'Giulia',
    year: 2021,
    fuelType: FuelType.diesel,
    fuelUnit: FuelUnit.liters,
    color: '#FF0000',
  ),
];

void _noop() {}

/// [SectionTitle].
@AppPreview(name: 'SectionTitle')
Widget sectionTitlePreview() => const SectionTitle('Backup');

/// [ColorDot] sizes and the selected ring.
@AppPreview(name: 'ColorDot')
Widget colorDotPreview() => const Row(
  mainAxisSize: MainAxisSize.min,
  spacing: AppSpacing.lg,
  children: [
    ColorDot(color: Color(0xFFFFFFFF)),
    ColorDot(color: Color(0xFFFFFF00), size: 36),
    ColorDot(color: Color(0xFF800080), size: 36, selected: true),
    VehicleAvatar(colorHex: '#FFA500'),
    ServiceTypeIconTile(iconKey: 'oil_barrel'),
  ],
);

/// [EmptyState] with its add action.
@AppPreview(name: 'EmptyState')
Widget emptyStatePreview() => const EmptyState(
  icon: AppIcons.refuels,
  message: 'Nessun rifornimento aggiunto',
  actionLabel: 'Aggiungi rifornimento',
  onAction: _noop,
);

/// [LoadingState] (after its delay) and [ErrorState].
@AppPreview(name: 'Loading and error')
Widget loadingErrorPreview() => const Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    SizedBox(height: 80, child: LoadingState(delay: Duration.zero)),
    ErrorState(message: 'Errore nel caricamento dei rifornimenti'),
  ],
);

/// [ToggleRow] on, off and disabled.
@AppPreview(name: 'ToggleRow')
Widget toggleRowPreview() => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    ToggleRow(label: 'Livello serbatoio', value: true, onChanged: (_) {}),
    ToggleRow(label: 'Livello serbatoio', value: false, onChanged: (_) {}),
    ToggleRow(
      label: 'Livello serbatoio',
      value: false,
      onChanged: (_) {},
      enabled: false,
    ),
  ],
);

/// [LabeledDropdown], plain and in its error state.
@AppPreview(name: 'LabeledDropdown')
Widget labeledDropdownPreview() => Column(
  mainAxisSize: MainAxisSize.min,
  spacing: AppSpacing.lg,
  children: [
    LabeledDropdown<String>(
      label: 'Veicolo',
      selected: 'v3',
      onSelected: (_) {},
      options: [
        for (final v in _vehicles)
          DropdownOption(
            value: v.id,
            label: '${v.brand} ${v.model} (${v.plateNumber})',
            leading: ColorDot(color: parseVehicleColor(v.color)),
          ),
      ],
    ),
    LabeledDropdown<String>(
      label: 'Tipologia',
      selected: null,
      onSelected: (_) {},
      isError: true,
      errorText: 'Campo obbligatorio',
      options: const [DropdownOption(value: 't1', label: 'Tagliando')],
    ),
  ],
);

/// [TankGauge] at several levels.
@AppPreview(name: 'TankGauge')
Widget tankGaugePreview() => const Column(
  mainAxisSize: MainAxisSize.min,
  spacing: AppSpacing.lg,
  children: [TankGauge(level: 10), TankGauge(level: 60), TankGauge(level: 100)],
);

/// [StatusStepRow] in its three states.
@AppPreview(name: 'StatusStepRow')
Widget statusStepRowPreview() => const Column(
  mainAxisSize: MainAxisSize.min,
  spacing: AppSpacing.lg,
  children: [
    StatusStepRow(
      label: 'Verifica connessione al server',
      status: StepSuccess(),
    ),
    StatusStepRow(
      label: 'Caricamento dati',
      status: StepRunning(),
      detail: '87 record aggiornati',
    ),
    StatusStepRow(
      label: 'Download e importazione dati',
      status: StepError('Timeout'),
    ),
  ],
);

/// [VehicleFilterChips] with two vehicles of the same model.
@AppPreview(name: 'VehicleFilterChips')
Widget vehicleFilterChipsPreview() => VehicleFilterChips(
  vehicles: _vehicles,
  selectedVehicleId: 'v3',
  onSelected: (_) {},
);

/// A refuel-shaped [RecordCard] with a tank gauge.
@AppPreview(name: 'RecordCard')
Widget recordCardPreview() => const RecordCard(
  leading: VehicleAvatar(colorHex: '#FF0000'),
  title: Text('Alfa Romeo Giulia'),
  subtitle: Text('21/12/2026 · 48.210 km'),
  figure: '€58,02',
  secondaryFigure: '32,40 L',
  editLabel: 'Modifica rifornimento',
  onEdit: _noop,
  onDelete: _noop,
  children: [TankGauge(level: 75)],
);

final _reminder = VehicleServiceReminder(
  id: 'r1',
  vehicleId: 'v1',
  vehicleServiceTypeId: 't1',
  every: 15000,
  interval: const ReminderInterval(value: 1, unit: IntervalUnit.years),
  createdAt: DateTime.utc(2025),
);

/// The km threshold at [current] km and a yearly time threshold [daysGone]
/// days into its year (1 July 2025 due date).
ReminderProgress _progress(int current, int daysGone) => ReminderProgress(
  km: KmProgress.compute(
    currentOdometer: current,
    lastServiceOdometer: 10000,
    every: 15000,
  ),
  time: TimeProgress.compute(
    anchorDate: DateTime.utc(2024, 7),
    interval: _reminder.interval!,
    today: toEpochDay(DateTime.utc(2024, 7)) + daysGone,
  ),
);

/// Reminder cards with km and time thresholds in the OK, due-soon and
/// overdue states, under the [OverdueBanner].
@AppPreview(name: 'Reminder progress')
Widget reminderPreview() => SingleChildScrollView(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.md,
    children: [
      const OverdueBanner(),
      for (final (current, daysGone) in [
        (18000, 120),
        (19000, 340),
        (25210, 380),
      ])
        Builder(
          builder: (context) {
            final progress = _progress(current, daysGone);
            final status = progress.status;
            return RecordCard(
              leading: const ServiceTypeIconTile(iconKey: 'oil_barrel'),
              title: Row(
                spacing: AppSpacing.sm,
                children: [
                  const Flexible(child: Text('Tagliando')),
                  ReminderStatusChip(status: status),
                ],
              ),
              subtitle: const Text('Fiat Panda (AB123CD)'),
              editLabel: 'Modifica promemoria',
              onEdit: _noop,
              onDelete: _noop,
              borderColor: status == ReminderStatus.overdue
                  ? Theme.of(context).colorScheme.error
                  : null,
              children: [
                ReminderThresholds(reminder: _reminder, progress: progress),
                Text(
                  'Ultima manutenzione: 10/03/2026',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
    ],
  ),
);
