/// Epoch-day encoding of calendar dates: whole days since 1970-01-01.
///
/// This is how the database and the backup JSON store every date
/// (`vehicles.purchase_date`, `vehicle_refuels.date`,
/// `vehicle_services.date`), as Kotlin's `LocalDate.toEpochDay()` does.
/// Only the calendar date counts: no time of day, no timezone.
library;

const int _msPerDay = Duration.millisecondsPerDay;

/// The epoch day of the calendar date of [date].
///
/// Reads [date]'s own year, month and day (local or UTC, whichever [date]
/// is) and ignores the time of day, so the result never depends on the
/// machine timezone.
int toEpochDay(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    _msPerDay;

/// The UTC midnight of [date]'s calendar date, how the app holds a date
/// (e.g. a new record's default date from `DateTime.now()`).
///
/// Reads [date]'s own year, month and day, like [toEpochDay].
DateTime dateOnly(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

/// The UTC midnight of epoch day [epochDay].
DateTime fromEpochDay(int epochDay) =>
    DateTime.fromMillisecondsSinceEpoch(epochDay * _msPerDay, isUtc: true);

/// The inclusive epoch-day bounds of [month] of [year], or of the whole
/// [year] when [month] is null.
///
/// Returns null when [year] is null, meaning no date restriction. Throws a
/// [RangeError] when [month] is outside 1..12.
({int from, int to})? epochDayRange(int? year, [int? month]) {
  if (year == null) return null;
  if (month == null) {
    return (
      from: toEpochDay(DateTime.utc(year)),
      to: toEpochDay(DateTime.utc(year, 12, 31)),
    );
  }
  RangeError.checkValueInInterval(month, 1, 12, 'month');
  final from = toEpochDay(DateTime.utc(year, month));
  // Day 0 of the next month is the last day of this one.
  final to = toEpochDay(DateTime.utc(year, month + 1, 0));
  return (from: from, to: to);
}
