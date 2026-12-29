import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:my_vehicles/domain/decimal_input.dart';

void main() {
  group('formatDecimal', () {
    // Regression guard: with an it-IT default locale, a locale-aware
    // format would emit "12,34", which the parser then rejects.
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

    // The comma becomes a second dot, so grouped input is invalid.
    test('rejects grouped input', () {
      expect(parseDecimal('1,234.5'), isNull);
    });

    // No sign validation at this level: the form validators reject negatives.
    test('accepts negatives', () {
      expect(parseDecimal('-5'), -5);
    });

    test('accepts exponent notation', () {
      expect(parseDecimal('1e3'), 1000);
    });

    test('rejects non-finite values', () {
      expect(parseDecimal('NaN'), isNull);
      expect(parseDecimal('Infinity'), isNull);
      expect(parseDecimal('-Infinity'), isNull);
    });
  });
}
