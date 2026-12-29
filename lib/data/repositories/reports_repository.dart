import '../../domain/models/report_data.dart';

/// The rows the Reports tab aggregates (`docs/06-reports.md` §3.1).
abstract class ReportsRepository {
  /// Every vehicle, refuel, service, service type and reminder as one
  /// [ReportData] snapshot; re-emits whenever any of them changes.
  ///
  /// Refuels and services come in chronological order, but the report
  /// calculations do not rely on it.
  Stream<ReportData> watchReportData();
}
