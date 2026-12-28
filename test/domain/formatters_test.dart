import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_vehicles/domain/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  test('currency symbol is euro', () {
    expect(currencySymbol, '€');
  });

  group('formatDate', () {
    test('zero-pads day and month', () {
      expect(formatDate(DateTime(2026, 4, 7)), '07/04/2026');
    });

    test('ignores the time of day', () {
      expect(formatDate(DateTime.utc(2024, 12, 31, 23, 59)), '31/12/2024');
    });
  });

  group('Formatters', () {
    final en = Formatters('en');
    final it = Formatters('it');

    test('date is dd/MM/yyyy in every locale', () {
      expect(en.date(DateTime(2024, 1, 15)), '15/01/2024');
      expect(it.date(DateTime(2024, 1, 15)), '15/01/2024');
    });

    test('decimal1 uses the locale separator', () {
      expect(en.decimal1(5.64), '5.6');
      expect(it.decimal1(5.64), '5,6');
    });

    test('decimal2 uses the locale separator without grouping', () {
      expect(en.decimal2(18), '18.00');
      expect(it.decimal2(1234.5), '1234,50');
    });

    test('decimal3 uses the locale separator', () {
      expect(en.decimal3(0.0857), '0.086');
      expect(it.decimal3(1.989), '1,989');
    });

    test('money glues the euro to two decimals without grouping', () {
      expect(en.money(1234.5), '€1234.50');
      expect(it.money(1234.5), '€1234,50');
      expect(en.money(74), '€74.00');
    });

    test('moneyUnit glues the euro to three decimals', () {
      expect(en.moneyUnit(1.85), '€1.850');
      expect(it.moneyUnit(1.85), '€1,850');
    });

    test('km groups thousands with the locale separator', () {
      expect(it.km(48210), '48.210 km');
      expect(en.km(48210), '48,210 km');
      expect(it.km(1234567), '1.234.567 km');
      expect(en.km(1234567), '1,234,567 km');
    });

    test('km leaves small and negative values readable', () {
      expect(it.km(0), '0 km');
      expect(it.km(999), '999 km');
      expect(it.km(1000), '1.000 km');
      expect(en.km(-210), '-210 km');
    });

    test('distance is the grouped number without the unit', () {
      expect(it.distance(15000), '15.000');
      expect(en.distance(15000), '15,000');
    });

    test('count is a grouped whole number', () {
      expect(it.count(0), '0');
      expect(it.count(1234), '1.234');
      expect(en.count(1234), '1,234');
    });

    test('monthName is the full localized month name', () {
      expect(it.monthName(1), 'gennaio');
      expect(en.monthName(1), 'January');
      expect(en.monthName(12), 'December');
    });

    test('monthName rejects months outside 1..12', () {
      expect(() => en.monthName(0), throwsRangeError);
      expect(() => en.monthName(13), throwsRangeError);
    });

    test('accepts underscore and hyphen language tags', () {
      expect(Formatters('it_IT').money(1.5), '€1,50');
      expect(Formatters('it-IT').money(1.5), '€1,50');
    });
  });
}
