/// Rows <-> backup JSON, in the wire format of the Kotlin app's Gson.
///
/// The keys are the SQL column names (drift's `use_sql_column_name_as_json_key`
/// in build.yaml), dates are epoch-day ints and enums their wire names (the
/// columns' `JsonTypeConverter`s). On top of drift's generated
/// `toJson`/`fromJson` these mappers:
/// - omit null fields on write, as Gson does without `serializeNulls`;
/// - read a missing key as null;
/// - read numbers as leniently as Gson: an integral number for a double
///   (`74` -> `74.0`), an integral double for an int (`10000.0` -> `10000`);
/// - throw a [FormatException] naming the table and row for any invalid row
///   (missing or null required value, wrong type, unknown enum name).
///
/// `vehicle_service_reminders` rows follow the v7 contract instead: every
/// field is written, nulls included, and a missing or null `created_at` is
/// read as today.
library;

import 'package:drift/drift.dart';

import 'app_database.dart';

/// The backup JSON of [row], keyed by SQL column name: its non-null columns,
/// or every column for a [VehicleServiceReminderRow] (v7 writes nulls).
Map<String, Object?> toBackupJson(DataClass row) {
  final json = row.toJson(serializer: _serializer);
  if (row is! VehicleServiceReminderRow) {
    json.removeWhere((_, value) => value == null);
  }
  return json;
}

/// Reads a `vehicles` backup row.
VehicleRow vehicleFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicles', json, VehicleRow.fromJson);

/// Reads a `vehicle_refuels` backup row.
VehicleRefuelRow refuelFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_refuels', json, VehicleRefuelRow.fromJson);

/// Reads a `vehicle_service_types` backup row.
VehicleServiceTypeRow serviceTypeFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_service_types', json, VehicleServiceTypeRow.fromJson);

/// Reads a `vehicle_services` backup row.
VehicleServiceRow serviceFromBackupJson(Map<String, Object?> json) =>
    _parse('vehicle_services', json, VehicleServiceRow.fromJson);

/// Reads a `vehicle_service_reminders` backup row, v6 or v7.
///
/// A missing or null `created_at` (every v6 row) reads as epoch day [today].
/// Besides the checks of every table, throws a [FormatException] when
/// `interval_value` and `interval_unit` are not both set or both null, or
/// when neither `every` nor the interval is set.
VehicleServiceReminderRow reminderFromBackupJson(
  Map<String, Object?> json, {
  required int today,
}) {
  const table = 'vehicle_service_reminders';
  final row = _parse(table, {
    ...json,
    'created_at': json['created_at'] ?? today,
  }, VehicleServiceReminderRow.fromJson);
  final hasValue = row.intervalValue != null;
  if (hasValue != (row.intervalUnit != null)) {
    throw FormatException(
      'Invalid $table row ${row.id}: interval_value and interval_unit must '
      'be both set or both null',
    );
  }
  if (row.every == null && !hasValue) {
    throw FormatException(
      'Invalid $table row ${row.id}: every or interval_value/interval_unit '
      'is required',
    );
  }
  return row;
}

const _serializer = _BackupValueSerializer();

T _parse<T>(
  String table,
  Map<String, Object?> json,
  T Function(Map<String, dynamic> json, {ValueSerializer? serializer}) fromJson,
) {
  try {
    return fromJson(json, serializer: _serializer);
  } on FormatException catch (e) {
    throw FormatException('Invalid $table row ${json['id']}: ${e.message}');
  } on ArgumentError catch (e) {
    // Unknown enum wire name, from the column's JsonTypeConverter.
    throw FormatException('Invalid $table row ${json['id']}: ${e.message}');
  }
}

/// Type-checks every JSON value instead of drift's default unchecked casts,
/// with Gson's numeric leniency.
class _BackupValueSerializer extends ValueSerializer {
  const _BackupValueSerializer();

  @override
  T fromJson<T>(dynamic json) {
    if (json == null) {
      if (null is T) return null as T;
      throw FormatException('missing required $T value');
    }
    // Type tests on T itself would not see through nullability.
    final probe = <T>[];
    if (probe is List<double?>) {
      if (json is num) return json.toDouble() as T;
    } else if (probe is List<int?>) {
      if (json is int) return json as T;
      if (json is double && json.isFinite && json == json.truncateToDouble()) {
        return json.toInt() as T;
      }
    } else if (json is T) {
      return json;
    }
    throw FormatException('expected $T, got ${json.runtimeType} $json');
  }

  @override
  dynamic toJson<T>(T value) => value;
}
