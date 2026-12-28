import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/models/save_record_error.dart';
import 'package:my_vehicles/domain/odometer_guard.dart';

void main() {
  group('maxOdometerFor', () {
    test('is null when every source is null', () {
      expect(maxOdometerFor(), isNull);
    });

    test('picks the highest of purchase, refuel and service', () {
      expect(
        maxOdometerFor(
          purchaseOdometer: 50000,
          maxRefuelOdometer: 15000,
          maxServiceOdometer: 25000,
        ),
        50000,
      );
      expect(
        maxOdometerFor(purchaseOdometer: 1000, maxServiceOdometer: 25000),
        25000,
      );
      expect(maxOdometerFor(maxRefuelOdometer: 15000), 15000);
    });
  });

  group('checkOdometer', () {
    test('rejects a reading below the max, carrying the max', () {
      expect(
        checkOdometer(10000, maxOdometer: 15000),
        const OdometerTooLowError(15000),
      );
    });

    test('allows a reading equal to the max', () {
      expect(checkOdometer(15000, maxOdometer: 15000), isNull);
    });

    test('allows a reading above the max', () {
      expect(checkOdometer(20000, maxOdometer: 15000), isNull);
    });

    test('allows anything when there is no max', () {
      expect(checkOdometer(0, maxOdometer: null), isNull);
    });

    test('skips the check when the new record has no odometer', () {
      expect(checkOdometer(null, maxOdometer: 15000), isNull);
    });
  });
}
