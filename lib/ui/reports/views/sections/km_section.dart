import 'package:material_ui/material_ui.dart';

import '../../../../domain/epoch_day.dart';
import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/meter_bars.dart';
import '../widgets/report_figures.dart';
import '../widgets/report_labels.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Km percorsi (`docs/06-reports.md` §4.3, `docs/07-design-system.md`
/// §11.2): the km driven as a key figure with the km per month beside it.
///
/// For one vehicle a line says which readings the distance spans; with
/// [allVehicles] a meter row per vehicle on a shared scale follows, and a
/// vehicle whose km are undefined shows its reason instead of the bar; the
/// total shows "–" when no vehicle has defined km. An undefined single
/// vehicle shows "–" and the reason.
class KmSection extends StatelessWidget {
  /// Creates the section for [section].
  const KmSection({
    required this.section,
    required this.allVehicles,
    super.key,
  });

  /// The km report.
  final ReportSection<KmReport> section;

  /// Whether the report covers every vehicle (rows per vehicle) or one.
  final bool allVehicles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.km,
      title: l10n.reportsKmTitle,
      child: switch (section) {
        SectionReady(:final data) => _ready(context, data),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionEmpty() => ReportEmptyLine(l10n.reportsNoRecordInPeriod),
      },
    );
  }

  Widget _ready(BuildContext context, KmReport data) {
    if (!allVehicles) {
      return switch (data.rows.single.km) {
        SectionReady(:final data) => _SingleKm(data),
        SectionInsufficient(:final reason) => InsufficientValue(reason),
        SectionEmpty() => ReportEmptyLine(context.l10n.reportsNoRecordInPeriod),
      };
    }
    return _FleetKm(data);
  }
}

/// The km as the key figure ("–" when null) with the km per month beside
/// it.
class _KmFigure extends StatelessWidget {
  const _KmFigure({required this.km, required this.kmPerMonth});

  final int? km;
  final double? kmPerMonth;

  @override
  Widget build(BuildContext context) {
    final formatters = context.formatters;
    return KeyFigureLine(
      figure: switch (km) {
        final km? => KeyFigure(formatters.km(km)),
        null => const InsufficientFigure(),
      },
      detail: switch (kmPerMonth) {
        final perMonth? => context.l10n.reportsKmPerMonth(
          formatters.km(perMonth),
        ),
        null => null,
      },
    );
  }
}

class _SingleKm extends StatelessWidget {
  const _SingleKm(this.km);

  final KmDriven km;

  @override
  Widget build(BuildContext context) {
    final f = context.formatters;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _KmFigure(km: km.km, kmPerMonth: km.kmPerMonth),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.l10n.reportsKmRange(
            f.km(km.start.odometer),
            f.date(fromEpochDay(km.start.date)),
            f.km(km.end.odometer),
            f.date(fromEpochDay(km.end.date)),
          ),
          style: Theme.of(context).mutedCaption,
        ),
      ],
    );
  }
}

class _FleetKm extends StatelessWidget {
  const _FleetKm(this.data);

  final KmReport data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = context.formatters;
    final color = ChartColors.of(context).series1;
    final scaleMax = MeterRow.scaleOf(
      data.rows.map((r) => (r.km.dataOrNull?.km ?? 0).toDouble()),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _KmFigure(km: data.fleetKm, kmPerMonth: data.fleetKmPerMonth),
        ReportSubheading(l10n.reportsPerVehicle),
        ReportRowList(
          children: [
            for (final row in data.rows)
              Builder(
                builder: (context) {
                  final name = ReportVehicleLabels.of(context, row.vehicle);
                  final km = row.km.dataOrNull?.km;
                  return MeterRow(
                    leading: VehicleDot(row.vehicle),
                    label: name,
                    value: row.km.valueOrDash((d) => formatters.km(d.km)),
                    segments: [
                      if (km != null)
                        MeterSegment(value: km.toDouble(), color: color),
                    ],
                    scaleMax: scaleMax,
                    caption: row.km.reasonOrNull(l10n),
                    semanticsLabel: km == null
                        ? null
                        : '$name: ${formatters.km(km)}',
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}
