import '../../../../domain/epoch_day.dart';
import '../../../../domain/formatters.dart';
import '../../../../domain/models/report_period.dart';
import '../../../core/l10n/l10n.dart';

/// The display names of the report periods (`docs/07-design-system.md`
/// §11.1).
extension ReportPeriodLabels on ReportPeriod {
  /// The period's name, e.g. Ultimi 12 mesi; Personalizzato for a
  /// [CustomPeriod].
  String label(AppLocalizations l10n) => switch (this) {
    ThisMonthPeriod() => l10n.reportsPeriodThisMonth,
    Last12MonthsPeriod() => l10n.reportsPeriodLast12Months,
    ThisYearPeriod() => l10n.reportsPeriodYearToDate,
    LastYearPeriod() => l10n.reportsPeriodLastYear,
    AllTimePeriod() => l10n.reportsPeriodAllTime,
    CustomPeriod() => l10n.reportsPeriodCustomShort,
  };
}

/// [bounds] as `dd/MM/yyyy – dd/MM/yyyy`, or Nessun dato when they are
/// null or open on either side (All time without records).
String periodRangeLabel(
  AppLocalizations l10n,
  Formatters formatters,
  PeriodBounds? bounds,
) {
  if (bounds case PeriodBounds(:final int from, :final int to)) {
    return l10n.reportsPeriodRange(
      formatters.date(fromEpochDay(from)),
      formatters.date(fromEpochDay(to)),
    );
  }
  return l10n.reportsPeriodNoData;
}
