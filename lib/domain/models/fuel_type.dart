/// The fuel a vehicle runs on.
///
/// Stored in the database and in backup JSON as [wireName] (`PETROL`,
/// `DIESEL`), the enum names of the Kotlin app: changing them breaks
/// restore compatibility.
enum FuelType {
  petrol('PETROL'),
  diesel('DIESEL');

  const FuelType(this.wireName);

  /// The stored and serialised value.
  final String wireName;

  /// The [FuelType] whose [wireName] is [value].
  ///
  /// Throws an [ArgumentError] for an unknown value, like Kotlin's `valueOf`.
  static FuelType fromWireName(String value) => values.firstWhere(
    (e) => e.wireName == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown FuelType'),
  );
}
