/// The calendar unit of a time-based reminder interval.
///
/// Stored in the database and in backup JSON as [wireName] (`DAYS`,
/// `MONTHS`, `YEARS`), like the other enums: changing it breaks restore
/// compatibility.
enum IntervalUnit {
  days('DAYS', 3650),
  months('MONTHS', 120),
  years('YEARS', 10);

  const IntervalUnit(this.wireName, this.maxValue);

  /// The stored and serialised value.
  final String wireName;

  /// The largest interval accepted by the form in this unit (10 years).
  final int maxValue;

  /// The [IntervalUnit] whose [wireName] is [value].
  ///
  /// Throws an [ArgumentError] for an unknown value.
  static IntervalUnit fromWireName(String value) => values.firstWhere(
    (e) => e.wireName == value,
    orElse: () =>
        throw ArgumentError.value(value, 'value', 'Unknown IntervalUnit'),
  );
}
