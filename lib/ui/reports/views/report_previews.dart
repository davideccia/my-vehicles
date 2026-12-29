/// Widget Previewer entries for the Reports building blocks
/// (`docs/07-design-system.md` §11), with sample data.
library;

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/report_section.dart';
import '../../core/previews/app_preview.dart';
import '../../core/themes/chart_colors.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/color_dot.dart';
import 'charts/chart_data.dart';
import 'charts/chart_table.dart';
import 'charts/spend_columns_chart.dart';
import 'charts/trend_line_chart.dart';
import 'report_icons.dart';
import 'widgets/consumption_help.dart';
import 'widgets/estimated_chip.dart';
import 'widgets/insufficient_value.dart';
import 'widgets/meter_bars.dart';
import 'widgets/report_figures.dart';
import 'widgets/report_row.dart';
import 'widgets/report_section_card.dart';
import 'widgets/series_keys.dart';

const _group = 'Reports';

const _months = [
  ChartBucket(label: 'ott', fullLabel: 'ottobre 2025', yearLabel: '2025'),
  ChartBucket(label: 'nov', fullLabel: 'novembre 2025'),
  ChartBucket(label: 'dic', fullLabel: 'dicembre 2025'),
  ChartBucket(label: 'gen', fullLabel: 'gennaio 2026', yearLabel: '2026'),
  ChartBucket(label: 'feb', fullLabel: 'febbraio 2026'),
  ChartBucket(label: 'mar', fullLabel: 'marzo 2026'),
];

String _eur(double v) => '€${v.toStringAsFixed(2).replaceAll('.', ',')}';

void _noop() {}

/// [SpendColumnsChart] in a section card with its legend.
@AppPreview(name: 'SpendColumnsChart', group: _group)
Widget spendColumnsChartPreview() => Builder(
  builder: (context) {
    final colors = ChartColors.of(context);
    return ReportSectionCard(
      icon: ReportIcons.trend,
      title: 'Andamento della spesa',
      actions: const [TableToggleButton(showingTable: false, onPressed: _noop)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChartLegend(
            items: [
              ChartLegendItem(
                marker: SeriesSwatch(colors.series1),
                label: 'Carburante',
              ),
              ChartLegendItem(
                marker: SeriesSwatch(colors.series2),
                label: 'Manutenzioni',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SpendColumnsChart(
            buckets: _months,
            series: [
              ChartBarSeries(
                name: 'Carburante',
                color: colors.series1,
                values: const [93.05, 120, 0, 88.4, 140.2, 101],
              ),
              ChartBarSeries(
                name: 'Manutenzioni',
                color: colors.series2,
                values: const [119.9, 0, 0, 420, 0, 35],
              ),
            ],
            formatValue: _eur,
            formatTick: (v) => '€${v.round()}',
            semanticsLabel: 'Carburante, Manutenzioni per mese',
          ),
        ],
      ),
    );
  },
);

/// [TrendLineChart] with a gap and the dashed period average.
@AppPreview(name: 'TrendLineChart', group: _group)
Widget trendLineChartPreview() => Builder(
  builder: (context) => ReportSectionCard(
    icon: ReportIcons.consumption,
    title: 'Consumo',
    actions: const [ConsumptionHelpButton()],
    child: TrendLineChart(
      buckets: _months,
      series: [
        ChartLineSeries(
          name: 'Consumo',
          color: ChartColors.of(context).series1,
          values: const [15.1, 14.6, null, 13.9, 15.8, 16.2],
        ),
      ],
      referenceValue: 15.2,
      formatValue: (v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} km/L',
      formatTick: (v) => v.toStringAsFixed(0),
      semanticsLabel: 'Consumo per mese',
    ),
  ),
);

/// [ChartTable] with its footer.
@AppPreview(name: 'ChartTable', group: _group)
Widget chartTablePreview() => const ChartTable(
  bucketHeader: 'Mese',
  columns: ['Carburante', 'Manutenzioni', 'Totale'],
  rows: [
    ['ottobre 2025', '€93,05', '€119,90', '€212,95'],
    ['novembre 2025', '€120,00', '€0,00', '€120,00'],
  ],
  footer: ['Totale', '€213,05', '€119,90', '€332,95'],
);

/// Spesa-like card: hero, segmented bar, legend rows and meter rows.
@AppPreview(name: 'Figures, bars and rows', group: _group)
Widget figuresPreview() => Builder(
  builder: (context) {
    final colors = ChartColors.of(context);
    return ReportSectionCard(
      icon: ReportIcons.spend,
      title: 'Spesa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const HeroFigure('€6.819,92'),
          const SizedBox(height: AppSpacing.md),
          SegmentedBar(
            segments: [
              MeterSegment(value: 4230, color: colors.series1),
              MeterSegment(value: 2589.92, color: colors.series2),
            ],
            semanticsLabel: 'Carburante 62%, Manutenzioni 38%',
          ),
          ReportRowList(
            children: [
              ReportRow(
                leading: SeriesSwatch(colors.series1),
                title: 'Carburante',
                subtitle: const Text('48 rifornimenti'),
                value: '€4.230,00',
                valueDetail: '62%',
              ),
              ReportRow(
                leading: SeriesSwatch(colors.series2),
                title: 'Manutenzioni',
                subtitle: const Text('7 manutenzioni'),
                value: '€2.589,92',
                valueDetail: '38%',
              ),
            ],
          ),
          const ReportSubheading('Per veicolo'),
          ReportRowList(
            children: [
              MeterRow(
                leading: const ColorDot(color: Color(0xFF0000FF)),
                label: 'Fiat Panda',
                value: '€4.120,00',
                segments: [
                  MeterSegment(value: 3000, color: colors.series1),
                  MeterSegment(value: 1120, color: colors.series2),
                ],
                scaleMax: 4120,
                caption: 'Carburante €3.000,00 · Manutenzioni €1.120,00',
              ),
              const MeterRow(
                leading: ColorDot(color: Color(0xFFFFFFFF)),
                label: 'Alfa Romeo Giulia',
                value: '–',
                segments: [],
                scaleMax: 4120,
                caption: 'Nessuna lettura del contachilometri nel periodo',
              ),
            ],
          ),
        ],
      ),
    );
  },
);

/// Stat tiles, an Insufficient value and the Stimato chip.
@AppPreview(name: 'Stat tiles and states', group: _group)
Widget statTilesPreview() => const Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    ReportGroupHeading('Spese'),
    StatTileGrid(
      tiles: [
        StatTile(label: 'Solo carburante', value: KeyFigure('€0,086/km')),
        StatTile(
          label: 'Carburante + manutenzioni',
          value: InsufficientFigure(),
        ),
      ],
    ),
    SizedBox(height: AppSpacing.md),
    InsufficientValue(InsufficientReason.singleReading),
    Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        EstimatedChip(onPressed: _noop),
        Text('15 coppie di rifornimenti'),
      ],
    ),
    ReportEmptyLine('Nessun rifornimento nel periodo'),
  ],
);
