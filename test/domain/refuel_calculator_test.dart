import 'package:flutter_test/flutter_test.dart';
import 'package:my_vehicles/domain/refuel_calculator.dart';

void main() {
  group('litersFromTotal', () {
    test('divides total by unit price', () {
      // Pinned from the Kotlin formula ceil(tp / up * 100) / 100.
      expect(litersFromTotal(totalPrice: 74, unitPrice: 1.85), 40.0);
      expect(litersFromTotal(totalPrice: 60, unitPrice: 1.5), 40.0);
    });

    test('rounds up to two decimals', () {
      expect(litersFromTotal(totalPrice: 50, unitPrice: 1.999), 25.02);
      expect(litersFromTotal(totalPrice: 10, unitPrice: 3), 3.34);
      expect(litersFromTotal(totalPrice: 100, unitPrice: 1.659), 60.28);
    });

    test('keeps the double result of the formula, ULP included', () {
      // 33 / 1.1 * 100 == 2999.9999999999995, so ceil gives exactly 30.
      expect(litersFromTotal(totalPrice: 33, unitPrice: 1.1), 30.0);
    });

    test('is null when the unit price is missing or zero', () {
      expect(litersFromTotal(totalPrice: 74, unitPrice: null), isNull);
      expect(litersFromTotal(totalPrice: 74, unitPrice: 0), isNull);
      expect(litersFromTotal(totalPrice: 74, unitPrice: -0.0), isNull);
    });

    test('is null when the total is missing', () {
      expect(litersFromTotal(totalPrice: null, unitPrice: 1.85), isNull);
    });

    test('is null when the result is not finite', () {
      expect(
        litersFromTotal(totalPrice: double.infinity, unitPrice: 1.85),
        isNull,
      );
      expect(litersFromTotal(totalPrice: double.nan, unitPrice: 1.85), isNull);
    });

    test('accepts a zero total', () {
      expect(litersFromTotal(totalPrice: 0, unitPrice: 1.85), 0.0);
    });
  });
}
