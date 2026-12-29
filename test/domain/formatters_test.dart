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

    group('report formats (06 §3.5)', () {
      test('moneyGrouped groups thousands, also with four digits', () {
        expect(it.moneyGrouped(6819.92), '€6.819,92');
        expect(en.moneyGrouped(6819.92), '€6,819.92');
        expect(it.moneyGrouped(1712.4), '€1.712,40');
        expect(it.moneyGrouped(0), '€0,00');
        expect(it.moneyGrouped(1234567.891), '€1.234.567,89');
      });

      test('costPerKm has three decimals and the /km unit', () {
        expect(it.costPerKm(0.11234), '€0,112/km');
        expect(en.costPerKm(0.11234), '€0.112/km');
      });

      test('pricePerUnit has three decimals and the fuel unit', () {
        expect(it.pricePerUnit(1.7241, 'L'), '€1,724/L');
        expect(en.pricePerUnit(1.7241, 'L'), '€1.724/L');
      });

      test('quantity has two decimals, grouping and the unit', () {
        expect(it.quantity(1234.5, 'L'), '1.234,50 L');
        expect(en.quantity(42, 'L'), '42.00 L');
      });

      test('kmPerUnit has two decimals', () {
        expect(it.kmPerUnit(15.3846, 'L'), '15,38 km/L');
        expect(en.kmPerUnit(15.3846, 'L'), '15.38 km/L');
      });

      test('unitsPer100Km has one decimal', () {
        expect(it.unitsPer100Km(6.5, 'L'), '6,5 L/100 km');
        expect(en.unitsPer100Km(6.4999, 'L'), '6.5 L/100 km');
      });

      test('unit labels for table headers and legends', () {
        expect(it.pricePerUnitLabel('L'), '€/L');
        expect(it.kmPerUnitLabel('L'), 'km/L');
        expect(en.unitsPer100KmLabel('L'), 'L/100 km');
      });

      test('km and distance round fractional values, grouped', () {
        expect(it.km(921.6), '922 km');
        expect(it.km(4920), '4.920 km');
        expect(en.km(11237.4), '11,237 km');
        expect(it.distance(1460.5), '1.461');
      });

      test('days has one decimal', () {
        expect(it.days(14.25), '14,3');
        expect(en.days(14.2), '14.2');
        expect(it.days(1200), '1.200,0');
      });

      test('percent turns a share into a whole percentage', () {
        expect(it.percent(0.5), '50%');
        expect(en.percent(0.666), '67%');
        expect(it.percent(0), '0%');
        expect(it.percent(1), '100%');
      });

      test('monthShort is the abbreviated month for chart axes', () {
        expect(it.monthShort(1), 'gen');
        expect(it.monthShort(10), 'ott');
        expect(en.monthShort(1), 'Jan');
        expect(() => it.monthShort(13), throwsRangeError);
      });

      test('monthYear is the full month and year', () {
        expect(it.monthYear(2026, 10), 'ottobre 2026');
        expect(en.monthYear(2026, 10), 'October 2026');
        expect(() => en.monthYear(2026, 0), throwsRangeError);
      });
    });

    test('accepts underscore and hyphen language tags', () {
      expect(Formatters('it_IT').money(1.5), '€1,50');
      expect(Formatters('it-IT').money(1.5), '€1,50');
    });
  });
}
