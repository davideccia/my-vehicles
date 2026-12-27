/// The unit fuel quantities are measured in.
///
/// Stored in the database and in backup JSON as [wireName] (`LITERS`), the
/// enum name of the Kotlin app: changing it breaks restore compatibility.
enum FuelUnit {
  liters('LITERS', 'L');

  const FuelUnit(this.wireName, this.physicalUnit);

  /// The stored and serialised value.
  final String wireName;

  /// The symbol shown next to a quantity, e.g. `L`.
  final String physicalUnit;

  /// The [FuelUnit] whose [wireName] is [value].
  ///
  /// Throws an [ArgumentError] for an unknown value, like Kotlin's `valueOf`.
  static FuelUnit fromWireName(String value) => values.firstWhere(
    (e) => e.wireName == value,
    orElse: () => throw ArgumentError.value(value, 'value', 'Unknown FuelUnit'),
  );
}
