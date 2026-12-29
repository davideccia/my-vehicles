import 'package:drift/drift.dart';

import '../../../domain/models/fuel_type.dart';
import '../../../domain/models/fuel_unit.dart';
import '../../../domain/models/interval_unit.dart';

/// Stores a [FuelType] as its wire name (`PETROL`, `DIESEL`), in the column
/// and in drift's generated JSON alike.
class FuelTypeConverter extends TypeConverter<FuelType, String>
    with JsonTypeConverter<FuelType, String> {
  /// Creates the converter.
  const FuelTypeConverter();

  @override
  FuelType fromSql(String fromDb) => FuelType.fromWireName(fromDb);

  @override
  String toSql(FuelType value) => value.wireName;
}

/// Stores a [FuelUnit] as its wire name (`LITERS`), in the column and in
/// drift's generated JSON alike.
class FuelUnitConverter extends TypeConverter<FuelUnit, String>
    with JsonTypeConverter<FuelUnit, String> {
  /// Creates the converter.
  const FuelUnitConverter();

  @override
  FuelUnit fromSql(String fromDb) => FuelUnit.fromWireName(fromDb);

  @override
  String toSql(FuelUnit value) => value.wireName;
}

/// Stores an [IntervalUnit] as its wire name (`DAYS`, `MONTHS`, `YEARS`), in
/// the column and in drift's generated JSON alike.
class IntervalUnitConverter extends TypeConverter<IntervalUnit, String>
    with JsonTypeConverter<IntervalUnit, String> {
  /// Creates the converter.
  const IntervalUnitConverter();

  @override
  IntervalUnit fromSql(String fromDb) => IntervalUnit.fromWireName(fromDb);

  @override
  String toSql(IntervalUnit value) => value.wireName;
}
