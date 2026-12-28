import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/utils/result.dart';

String describe(SaveRecordError error) => switch (error) {
  OdometerTooLowError(:final maxOdometer) => 'too low, max $maxOdometer',
};

void main() {
  test('every case is matched by an exhaustive switch', () {
    expect(describe(const OdometerTooLowError(15000)), 'too low, max 15000');
  });

  test('OdometerTooLowError has value equality on the max', () {
    expect(const OdometerTooLowError(1), const OdometerTooLowError(1));
    expect(
      const OdometerTooLowError(1).hashCode,
      const OdometerTooLowError(1).hashCode,
    );
    expect(const OdometerTooLowError(1), isNot(const OdometerTooLowError(2)));
  });

  test('is an Exception that fits Result.error', () {
    const Result<void> result = Result.error(OdometerTooLowError(15000));
    expect((result as Error<void>).error, isA<SaveRecordError>());
  });
}
