/// Where an [OdometerReading] comes from.
enum OdometerReadingSource {
  /// A refuel's odometer.
  refuel,

  /// A service's odometer.
  service,

  /// The vehicle's purchase date and odometer.
  purchase,
}

/// One known odometer value of a vehicle on a day
/// (`docs/06-reports.md` §3.3).
class const OdometerReading({
  /// The epoch day of the reading.
  required final int date,

  /// The reading in km.
  required final int odometer,

  /// The kind of record it comes from.
  required final OdometerReadingSource source,

  /// The id of the refuel or service, or the vehicle's id for the purchase
  /// reading.
  required final String sourceId,
}) {
  /// Orders readings by `(date, odometer, sourceId)` ascending.
  static int compare(OdometerReading a, OdometerReading b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    final byOdometer = a.odometer.compareTo(b.odometer);
    if (byOdometer != 0) return byOdometer;
    return a.sourceId.compareTo(b.sourceId);
  }

  @override
  bool operator ==(Object other) =>
      other is OdometerReading &&
      other.date == date &&
      other.odometer == odometer &&
      other.source == source &&
      other.sourceId == sourceId;

  @override
  int get hashCode => Object.hash(date, odometer, source, sourceId);

  @override
  String toString() =>
      'OdometerReading(date: $date, odometer: $odometer, source: $source, '
      'sourceId: $sourceId)';
}
