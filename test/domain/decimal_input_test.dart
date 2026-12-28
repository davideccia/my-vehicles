import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:my_vehicles/domain/decimal_input.dart';

void main() {
  group('formatDecimal', () {
    // Regression from the Kotlin app: with an it-IT default locale,
    // "%.2f" emitted "12,34", which the parser then rejected.
    test('round-trips under a comma-decimal locale', () {
      final previous = Intl.defaultLocale;
      Intl.defaultLocale = 'it';
      addTearDown(() => Intl.defaultLocale = previous);

      final formatted = formatDecimal(1.234 * 10, 2);

      expect(formatted, '12.34');
      expect(parseDecimal(formatted), closeTo(12.34, 1e-9));
    });

    test('pads to the requested decimals without grouping', () {
      expect(formatDecimal(1234.5, 2), '1234.50');
      expect(formatDecimal(1.85, 3), '1.850');
      expect(formatDecimal(40, 0), '40');
    });

    test('rounds half away from zero', () {
      expect(formatDecimal(0.125, 2), '0.13');
      expect(formatDecimal(2.5, 0), '3');
    });
  });

  group('parseDecimal', () {
    test('accepts both separators', () {
      expect(parseDecimal('12,34'), closeTo(12.34, 1e-9));
      expect(parseDecimal('12.34'), closeTo(12.34, 1e-9));
    });

    test('trims surrounding whitespace', () {
      expect(parseDecimal(' 12.34 '), closeTo(12.34, 1e-9));
    });

    test('rejects junk', () {
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
    });

    // Kotlin quirk kept: the comma becomes a second dot.
    test('rejects grouped input', () {
      expect(parseDecimal('1,234.5'), isNull);
    });

    // Kotlin quirk kept: no sign validation at this level.
    test('accepts negatives', () {
      expect(parseDecimal('-5'), -5);
    });

    test('accepts exponent notation', () {
      expect(parseDecimal('1e3'), 1000);
    });

    // Deliberate deviation from Kotlin's toDoubleOrNull.
    test('rejects non-finite values', () {
      expect(parseDecimal('NaN'), isNull);
      expect(parseDecimal('Infinity'), isNull);
      expect(parseDecimal('-Infinity'), isNull);
    });
  });
}
