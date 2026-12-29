import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/service_icons.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';
import '../widgets/report_labels.dart';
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

/// The rows grouped by vehicle, each group under its sub-heading (the
/// vehicle's dot and name).
class _Groups extends StatelessWidget {
  const _Groups(this.rows);

  final List<LastServiceRow> rows;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<LastServiceRow>>{};
    for (final row in rows) {
      (groups[row.vehicle.id] ??= []).add(row);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups.values) ...[
          ReportSubheading(
            ReportVehicleLabels.of(context, group.first.vehicle),
            leading: VehicleDot(group.first.vehicle),
            spaceAbove: AppSpacing.md,
          ),
          _Rows(group),
        ],
      ],
    );
  }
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
            title: serviceTypeName(l10n, row.type),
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
