import 'package:material_ui/material_ui.dart';

import '../../../../domain/epoch_day.dart';
import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/themes/chart_colors.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/vehicle_colors.dart';
import '../../../core/widgets/color_dot.dart';
import '../../../core/widgets/vehicle_filter_chips.dart';
import '../report_icons.dart';
import '../widgets/insufficient_value.dart';
import '../widgets/meter_bars.dart';
import '../widgets/report_figures.dart';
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

/// The key figure with the km per month beside it, baseline-aligned; a
/// null [km] shows "–".
class _KmFigure extends StatelessWidget {
  const _KmFigure({required this.km, required this.kmPerMonth});

  final int? km;
  final double? kmPerMonth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatters = context.formatters;
    // A Wrap, so km/month moves under the figure when the line is too
    // narrow; the padding lines the smaller text up with its baseline.
    return Wrap(
      spacing: AppSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        switch (km) {
          final km? => KeyFigure(formatters.km(km)),
          null => const InsufficientFigure(),
        },
        if (kmPerMonth case final perMonth?)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              context.l10n.reportsKmPerMonth(formatters.km(perMonth)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _SingleKm extends StatelessWidget {
  const _SingleKm(this.km);

  final KmDriven km;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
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
    final colors = ChartColors.of(context);
    final labels = VehicleFilterChips.labelsFor(l10n, [
      for (final r in data.rows) r.vehicle,
    ]);
    final scaleMax = data.rows
        .map((r) => r.km.dataOrNull?.km ?? 0)
        .fold<int>(0, (a, b) => a > b ? a : b)
        .toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _KmFigure(km: data.fleetKm, kmPerMonth: data.fleetKmPerMonth),
        ReportSubheading(l10n.reportsPerVehicle),
        ReportRowList(
          children: [
            for (final row in data.rows)
              _row(context, row, labels[row.vehicle.id]!, scaleMax, colors),
          ],
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    VehicleKmRow row,
    String name,
    double scaleMax,
    ChartColors colors,
  ) {
    final l10n = context.l10n;
    final dot = ColorDot(color: parseVehicleColor(row.vehicle.color));
    return switch (row.km) {
      SectionReady(:final data) => MeterRow(
        leading: dot,
        label: name,
        value: context.formatters.km(data.km),
        segments: [
          MeterSegment(value: data.km.toDouble(), color: colors.series1),
        ],
        scaleMax: scaleMax,
        semanticsLabel: '$name: ${context.formatters.km(data.km)}',
      ),
      SectionInsufficient(:final reason) => MeterRow(
        leading: dot,
        label: name,
        value: InsufficientFigure.dash,
        segments: const [],
        scaleMax: scaleMax,
        caption: reason.label(l10n),
      ),
      SectionEmpty() => MeterRow(
        leading: dot,
        label: name,
        value: InsufficientFigure.dash,
        segments: const [],
        scaleMax: scaleMax,
      ),
    };
  }
}
