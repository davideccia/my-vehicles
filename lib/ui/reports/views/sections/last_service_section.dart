import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../../domain/models/vehicle.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/service_icons.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import '../report_icons.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Ultima manutenzione per tipo (`docs/06-reports.md` §4.9,
/// `docs/07-design-system.md` §11.2): one row per service type with its
/// latest service, type icon · type over `date · km`, and how long ago at
/// the end ("41 giorni fa" over "1.082 km fa"). The period does not apply.
///
/// With [allVehicles] the rows are grouped under a sub-heading per vehicle
/// (ColorDot + name), in the order the rows come (by vehicle name).
///
/// Empty: "Nessuna manutenzione registrata".
class LastServiceSection extends StatelessWidget {
  /// Creates the section for [section].
  const LastServiceSection({
    required this.section,
    required this.allVehicles,
    super.key,
  });

  /// The latest service per (vehicle, type), grouped by vehicle and newest
  /// first.
  final ReportSection<List<LastServiceRow>> section;

  /// Whether the report covers every vehicle (sub-headed groups) or one.
  final bool allVehicles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.lastService,
      title: l10n.reportsLastServiceTitle,
      child: switch (section) {
        SectionReady(:final data) when data.isNotEmpty =>
          allVehicles ? _Groups(data) : _Rows(data),
        _ => ReportEmptyLine(l10n.reportsNoServicesRecorded),
      },
    );
  }
}

/// The rows grouped by vehicle, each group under its sub-heading.
class _Groups extends StatelessWidget {
  const _Groups(this.rows);

  final List<LastServiceRow> rows;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<LastServiceRow>>{};
    final vehicles = <String, Vehicle>{};
    for (final row in rows) {
      (groups[row.vehicle.id] ??= []).add(row);
      vehicles[row.vehicle.id] = row.vehicle;
    }
    final labels = VehicleFilterChips.labelsFor(
      context.l10n,
      vehicles.values.toList(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: id, value: group) in groups.entries) ...[
          _VehicleHeading(vehicle: vehicles[id]!, label: labels[id]!),
          _Rows(group),
        ],
      ],
    );
  }
}

/// A group's sub-heading: the vehicle's ColorDot and name in
/// `titleSmall`, announced as a heading.
class _VehicleHeading extends StatelessWidget {
  const _VehicleHeading({required this.vehicle, required this.label});

  final Vehicle vehicle;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: Semantics(
      container: true,
      header: true,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ColorDot(color: parseVehicleColor(vehicle.color)),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    ),
  );
}

class _Rows extends StatelessWidget {
  const _Rows(this.rows);

  final List<LastServiceRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final trailing = AppTextStyles.tabular(theme.textTheme.bodySmall!);
    return ReportRowList(
      children: [
        for (final row in rows)
          ReportRow(
            leading: ExcludeSemantics(
              child: Icon(
                serviceIconForKey(row.type?.icon),
                size: AppIconSize.dense,
                color: muted,
              ),
            ),
            title: row.type?.label ?? l10n.reportsUnknownType,
            subtitle: Text(
              [
                formatters.date(row.service.date),
                if (row.service.odometer case final odometer?)
                  formatters.km(odometer),
              ].join(' · '),
            ),
            value: l10n.reportsDaysAgo(row.daysSince),
            valueStyle: trailing.copyWith(color: theme.colorScheme.onSurface),
            valueDetail: switch (row.kmSince) {
              final km? => l10n.reportsKmAgo(formatters.km(km)),
              null => null,
            },
          ),
      ],
    );
  }
}
