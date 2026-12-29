/// The state of one report section or one per-vehicle value
/// (`docs/06-reports.md` §3.4).
library;

/// Why a metric cannot be computed although records exist.
enum InsufficientReason {
  /// No odometer reading falls in the period.
  noReadingInPeriod,

  /// The period's only reading is also its start: no distance to measure.
  singleReading,

  /// The end reading is lower than the start reading.
  inconsistentOdometer,

  /// The distance driven in the period is 0 km.
  zeroKm,

  /// No full-to-full segment and no refuel pair with a positive distance.
  noConsumptionPair,

  /// Only one refuel in the period: no interval between refuels.
  oneRefuel,
}

/// A section's (or a per-vehicle value's) outcome: [SectionReady] with its
/// data, [SectionEmpty] when the scope has no records of the section's
/// kind, or [SectionInsufficient] when records exist but the metric needs
/// more.
sealed class ReportSection<T> {
  const ReportSection();

  /// The data when this is [SectionReady], else null.
  T? get dataOrNull => switch (this) {
    SectionReady<T>(:final data) => data,
    _ => null,
  };
}

/// A computed section.
final class SectionReady<T> extends ReportSection<T> {
  /// Wraps [data].
  const SectionReady(this.data);

  /// The section's values.
  final T data;

  @override
  bool operator ==(Object other) =>
      other is SectionReady<T> && other.data == data;

  @override
  int get hashCode => Object.hash(SectionReady, data);

  @override
  String toString() => 'SectionReady($data)';
}

/// No records of the section's kind in scope.
final class SectionEmpty<T> extends ReportSection<T> {
  /// The empty state.
  const SectionEmpty();

  @override
  bool operator ==(Object other) => other is SectionEmpty<T>;

  @override
  int get hashCode => (SectionEmpty).hashCode;

  @override
  String toString() => 'SectionEmpty()';
}

/// Records exist but the metric needs more; shown as "–" plus [reason].
final class SectionInsufficient<T> extends ReportSection<T> {
  /// The state for [reason].
  const SectionInsufficient(this.reason);

  /// Why the metric is undefined.
  final InsufficientReason reason;

  @override
  bool operator ==(Object other) =>
      other is SectionInsufficient<T> && other.reason == reason;

  @override
  int get hashCode => Object.hash(SectionInsufficient, reason);

  @override
  String toString() => 'SectionInsufficient($reason)';
}
