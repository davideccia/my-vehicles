import 'report_period.dart';

/// The Reports tab's filters (`docs/06-reports.md` §2): a vehicle (null
/// for all vehicles) and a period.
class const ReportFilter({
  /// The selected vehicle's id, or null for all vehicles.
  final String? vehicleId,

  /// The selected period.
  final ReportPeriod period = ReportPeriod.defaultPeriod,
}) {
  /// Returns a copy with the given fields replaced; [vehicleId] takes a
  /// function so it can be cleared: `vehicleId: () => null`.
  ReportFilter copyWith({
    String? Function()? vehicleId,
    ReportPeriod? period,
  }) => ReportFilter(
    vehicleId: vehicleId != null ? vehicleId() : this.vehicleId,
    period: period ?? this.period,
  );

  @override
  bool operator ==(Object other) =>
      other is ReportFilter &&
      other.vehicleId == vehicleId &&
      other.period == period;

  @override
  int get hashCode => Object.hash(vehicleId, period);

  @override
  String toString() => 'ReportFilter(vehicleId: $vehicleId, period: $period)';
}
