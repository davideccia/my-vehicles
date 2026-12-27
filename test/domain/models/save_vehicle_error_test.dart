import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/save_vehicle_error.dart';
import 'package:my_vehicles/utils/result.dart';

String describe(SaveVehicleError error) => switch (error) {
  DuplicatePlateError() => 'duplicate',
  UnknownSaveVehicleError(:final cause) => 'unknown: $cause',
};

void main() {
  test('every case is matched by an exhaustive switch', () {
    expect(describe(const DuplicatePlateError()), 'duplicate');
    expect(describe(const UnknownSaveVehicleError('boom')), 'unknown: boom');
  });

  test('UnknownSaveVehicleError keeps the cause and stack trace', () {
    final cause = StateError('db closed');
    final stackTrace = StackTrace.current;
    final error = UnknownSaveVehicleError(cause, stackTrace);
    expect(error.cause, same(cause));
    expect(error.stackTrace, same(stackTrace));
  });

  test('is an Exception that fits Result.error', () {
    const Result<void> result = Result.error(DuplicatePlateError());
    expect((result as Error<void>).error, isA<SaveVehicleError>());
  });
}
