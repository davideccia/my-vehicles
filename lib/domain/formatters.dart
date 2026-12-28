/// Display formatting for prices, numbers, dates and month names.
///
/// Prices are always in euro and dates always `dd/MM/yyyy`; only the decimal
/// separator and the month names follow the app locale. These strings are
/// for display only: form fields use `decimal_input.dart` instead.
library;

import 'package:intl/intl.dart';

/// The only currency the app shows, glued in front of amounts (`€74.00`).
const String currencySymbol = '€';

/// Formats the calendar date of [date] as `dd/MM/yyyy`, e.g. `07/04/2026`.
///
/// Uses the date's own fields, so the time of day and the timezone are
/// ignored, and the digits are always Latin whatever the locale.
String formatDate(DateTime date) {
  String twoDigits(int n) => n.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/'
      '${date.year.toString().padLeft(4, '0')}';
}

/// Locale-aware display formats for one app locale.
///
/// Decimal numbers use the locale's decimal separator with a fixed number
/// of fraction digits and no thousands grouping, e.g. `1234,50` in Italian
/// and `1234.50` in English. Distances in km are whole numbers with the
/// locale's thousands separator, e.g. `48.210 km` in Italian and
/// `48,210 km` in English.
///
/// [monthName] needs the locale's date symbols: call
/// `initializeDateFormatting` from `package:intl/date_symbol_data_local.dart`
/// (or set up `flutter_localizations`) before using it.
final class Formatters {
  /// Creates the formats for [locale], a language tag such as `it`,
  /// `it_IT` or `it-IT`.
  ///
  /// Throws an [ArgumentError] when `intl` has no number symbols for
  /// [locale].
  Formatters(String locale)
    : locale = Intl.canonicalizedLocale(locale),
      _n1 = NumberFormat('0.0', locale),
      _n2 = NumberFormat('0.00', locale),
      _n3 = NumberFormat('0.000', locale),
      _grouped = NumberFormat('#,##0', locale);

  /// The canonical language tag these formats were built for, e.g. `it_IT`.
  final String locale;

  final NumberFormat _n1;
  final NumberFormat _n2;
  final NumberFormat _n3;
  final NumberFormat _grouped;

  /// The calendar date of [date] as `dd/MM/yyyy`; see [formatDate].
  String date(DateTime date) => formatDate(date);

  /// [value] with one fraction digit, e.g. a consumption of `5,6`.
  String decimal1(num value) => _n1.format(value);

  /// [value] with two fraction digits, e.g. an efficiency of `18,00`.
  String decimal2(num value) => _n2.format(value);

  /// [value] with three fraction digits, e.g. a cost per km of `0,086`.
  String decimal3(num value) => _n3.format(value);

  /// A distance in km with thousands grouping and no unit, e.g. `48.210`,
  /// for messages that place the unit themselves (`Mancano {km} km`).
  String distance(int value) => _grouped.format(value);

  /// A count of things with thousands grouping, e.g. `1.234` refuels.
  String count(int value) => _grouped.format(value);

  /// A distance with its unit, e.g. `48.210 km`.
  String km(int value) => '${distance(value)} km';

  /// An amount in euro with two fraction digits, e.g. `€74,00`.
  String money(num value) => '$currencySymbol${decimal2(value)}';

  /// A unit price in euro with three fraction digits, e.g. `€1,850`.
  String moneyUnit(num value) => '$currencySymbol${decimal3(value)}';

  /// The full name of [month] (1 to 12) in this locale, e.g. `gennaio`.
  ///
  /// Throws a [RangeError] when [month] is outside 1..12.
  String monthName(int month) {
    RangeError.checkValueInInterval(month, 1, 12, 'month');
    return DateFormat.MMMM(locale).format(DateTime(2000, month));
  }
}
