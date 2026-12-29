import 'package:material_ui/material_ui.dart';

import '../../../../domain/formatters.dart';
import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../report_icons.dart';
import '../widgets/meter_bars.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Spesa per tipo (`docs/06-reports.md` §4.8, `docs/07-design-system.md`
/// §11.2): a ranked meter list, largest first, one row per service type
/// (type · share % · amount) with a bar in the services colour on a scale
/// shared by every row. A type id without a type row shows Tipo
/// sconosciuto.
///
/// Empty: "Nessuna manutenzione nel periodo".
class ServiceTypeSpendSection extends StatelessWidget {
  /// Creates the section for [section].
  const ServiceTypeSpendSection({required this.section, super.key});

  /// The spend per service type, already sorted by total desc.
  final ReportSection<List<ServiceTypeSpend>> section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.byType,
      title: l10n.reportsByTypeTitle,
      child: switch (section) {
        SectionReady(:final data) when data.isNotEmpty => _Rows(data),
        _ => ReportEmptyLine(l10n.reportsNoServicesInPeriod),
      },
    );
  }
}

class _Rows extends StatelessWidget {
  const _Rows(this.rows);

  final List<ServiceTypeSpend> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    final color = ChartColors.of(context).series2;
    final scaleMax = rows
        .map((r) => r.total)
        .fold<double>(0, (max, t) => t > max ? t : max);
    return ReportRowList(
      children: [
        for (final row in rows)
          _row(l10n, formatters, row, color: color, scaleMax: scaleMax),
      ],
    );
  }

  static MeterRow _row(
    AppLocalizations l10n,
    Formatters formatters,
    ServiceTypeSpend row, {
    required Color color,
    required double scaleMax,
  }) {
    final label = row.type?.label ?? l10n.reportsUnknownType;
    final amount = formatters.moneyGrouped(row.total);
    final share = formatters.percent(row.share);
    return MeterRow(
      label: label,
      value: amount,
      valueDetail: share,
      segments: [MeterSegment(value: row.total, color: color)],
      scaleMax: scaleMax,
      semanticsLabel:
          '$label: $amount, $share, ${l10n.reportsServiceCount(row.count)}',
    );
  }
}
