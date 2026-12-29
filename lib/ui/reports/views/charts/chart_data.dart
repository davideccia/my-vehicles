/// Plain inputs of the report charts (`SpendColumnsChart`, `TrendLineChart`):
/// bucket labels, series and the y-axis scale. They hold no domain types
/// beyond the bucket factory, so the chart package stays behind one seam
/// (`docs/07-design-system.md` §11.9).
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/formatters.dart';
import '../../../../domain/models/report_results.dart';
import '../../../core/l10n/l10n.dart';

/// One x-axis bucket: a calendar month or year (`06` §2.3).
@immutable
class ChartBucket {
  /// Creates a bucket; build a report's buckets with [ChartBucket.listFor].
  const ChartBucket({
    required this.label,
    required this.fullLabel,
    this.yearLabel,
  });

  /// The axis label: `gen`, `feb` … (monthly) or `2021` (yearly).
  final String label;

  /// The label in tooltips, tables and semantics: `ottobre 2026` or `2021`.
  final String fullLabel;

  /// The year printed under [label], or null. Set on the first bucket and
  /// on each January when a monthly range crosses years.
  final String? yearLabel;

  /// The chart buckets of [buckets], labelled in the locale of [formatters]
  /// (`docs/07-design-system.md` §11.4).
  static List<ChartBucket> listFor(
    List<ReportBucket> buckets,
    BucketGranularity granularity,
    Formatters formatters,
  ) {
    final monthly = granularity == BucketGranularity.month;
    final crossesYears =
        monthly &&
        buckets.isNotEmpty &&
        buckets.first.year != buckets.last.year;
    return [
      for (final (i, b) in buckets.indexed)
        if (monthly && b.month != null)
          ChartBucket(
            label: formatters.monthShort(b.month!),
            fullLabel: formatters.monthYear(b.year, b.month!),
            yearLabel: crossesYears && (i == 0 || b.month == 1)
                ? '${b.year}'
                : null,
          )
        else
          ChartBucket(label: '${b.year}', fullLabel: '${b.year}'),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is ChartBucket &&
      other.label == label &&
      other.fullLabel == fullLabel &&
      other.yearLabel == yearLabel;

  @override
  int get hashCode => Object.hash(label, fullLabel, yearLabel);
}

/// Labels that depend on the bucket size.
extension BucketGranularityLabels on BucketGranularity {
  /// The first column header of a chart table: Mese / Anno.
  String tableHeader(AppLocalizations l10n) => switch (this) {
    BucketGranularity.month => l10n.reportsTableMonth,
    BucketGranularity.year => l10n.reportsTableYear,
  };

  /// The caption above a chart: Per mese / Per anno.
  String caption(AppLocalizations l10n) => switch (this) {
    BucketGranularity.month => l10n.reportsPerMonth,
    BucketGranularity.year => l10n.reportsPerYear,
  };

  /// The chart's accessible name, e.g. "Carburante, Manutenzioni per mese"
  /// (`reportsChartSemantics`).
  String chartSemanticsLabel(AppLocalizations l10n, List<String> seriesNames) =>
      l10n.reportsChartSemantics(
        seriesNames.join(', '),
        tableHeader(l10n).toLowerCase(),
      );
}

/// One stacked series of a `SpendColumnsChart`.
@immutable
class ChartBarSeries {
  /// Creates a series named [name] drawn in [color] (a `ChartColors`
  /// series colour: colour follows the entity, never the rank).
  const ChartBarSeries({
    required this.name,
    required this.color,
    required this.values,
  });

  /// The legend/tooltip name, e.g. Carburante.
  final String name;

  /// The fill colour.
  final Color color;

  /// One value per bucket, 0 for an empty bucket.
  final List<double> values;
}

/// One line of a `TrendLineChart`.
@immutable
class ChartLineSeries {
  /// Creates a line named [name] drawn in [color] (a `ChartColors` series
  /// colour).
  const ChartLineSeries({
    required this.name,
    required this.color,
    required this.values,
  });

  /// The legend/tooltip name, e.g. Benzina.
  final String name;

  /// The line colour.
  final Color color;

  /// One value per bucket; null is a gap ("no data", never 0).
  final List<double?> values;
}

/// A y-axis with 3–4 "nice" ticks (1, 2, 2.5, 5 × 10ⁿ steps).
@immutable
class NiceScale {
  const NiceScale._(this._first, this._last, this._nice, this._exponent);

  /// A scale covering [min]..[max] in about [ticks] steps. [zeroBased]
  /// starts it at 0 (spend); otherwise it is fitted to the data (km/L,
  /// €/L).
  factory NiceScale.fit(
    double min,
    double max, {
    int ticks = 3,
    bool zeroBased = false,
  }) {
    if (zeroBased) min = 0;
    if (max <= min) {
      final room = zeroBased ? ticks.toDouble() : min.abs() * 0.1;
      max = min + (room == 0 ? 1 : room);
    }
    final raw = (max - min) / ticks;
    final exponent = (math.log(raw) / math.ln10).floor();
    final f = raw / math.pow(10, exponent);
    final nice = f <= 1
        ? 1.0
        : f <= 2
        ? 2.0
        : f <= 2.5
        ? 2.5
        : f <= 5
        ? 5.0
        : 10.0;
    final step = _value(1, nice, exponent);
    // Small epsilons keep values already on a tick from moving a step out.
    final first = zeroBased ? 0 : (min / step + 1e-9).floor();
    var last = (max / step - 1e-9).ceil();
    if (last <= first) last = first + 1;
    return NiceScale._(first, last, nice, exponent);
  }

  final int _first;
  final int _last;
  final double _nice;
  final int _exponent;

  /// `k` steps of `nice × 10^exponent`, computed so decimal steps stay
  /// exact (17 × 0.1 is 1.7, not 1.7000000000000002).
  static double _value(int k, double nice, int exponent) => exponent >= 0
      ? k * nice * math.pow(10, exponent)
      : k * nice / math.pow(10, -exponent);

  /// The bottom of the axis.
  double get lo => _value(_first, _nice, _exponent);

  /// The top of the axis.
  double get hi => _value(_last, _nice, _exponent);

  /// The distance between ticks.
  double get step => _value(1, _nice, _exponent);

  /// The tick values from [lo] to [hi].
  List<double> get ticks => [
    for (var k = _first; k <= _last; k++) _value(k, _nice, _exponent),
  ];

  @override
  String toString() => 'NiceScale($lo..$hi step $step)';
}
