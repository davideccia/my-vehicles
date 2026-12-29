/// The time range a report covers (`docs/06-reports.md` §2.2).
library;

import '../epoch_day.dart';

/// Inclusive epoch-day bounds of a report period; a null bound is
/// unbounded on that side.
class const PeriodBounds({
  /// The first day included, or null for no lower bound.
  required final int? from,

  /// The last day included, or null for no upper bound.
  required final int? to,
}) {
  /// Whether epoch day [day] lies in `[from, to]`.
  bool contains(int day) {
    final lower = from;
    final upper = to;
    return (lower == null || day >= lower) && (upper == null || day <= upper);
  }

  @override
  bool operator ==(Object other) =>
      other is PeriodBounds && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'PeriodBounds(from: $from, to: $to)';
}

/// A report period: one of the presets or a [CustomPeriod].
///
/// [resolve] turns it into [PeriodBounds] for a given `today` (the epoch day
/// of the device's local calendar date), so tests inject the date.
sealed class ReportPeriod {
  const ReportPeriod();

  /// From the 1st of today's month to today.
  static const ReportPeriod thisMonth = ThisMonthPeriod();

  /// From the 1st of the month 11 months before today's month to today:
  /// exactly 12 monthly buckets, the current one partial.
  static const ReportPeriod last12Months = Last12MonthsPeriod();

  /// From 1 January of today's year to today.
  static const ReportPeriod thisYear = ThisYearPeriod();

  /// The whole previous calendar year.
  static const ReportPeriod lastYear = LastYearPeriod();

  /// No bounds.
  static const ReportPeriod allTime = AllTimePeriod();

  /// The period a report starts with.
  static const ReportPeriod defaultPeriod = last12Months;

  /// The presets, in the order a picker lists them.
  static const List<ReportPeriod> presets = [
    thisMonth,
    last12Months,
    thisYear,
    lastYear,
    allTime,
  ];

  /// The bounds of this period when the current date is epoch day [today].
  PeriodBounds resolve(int today);
}

/// See [ReportPeriod.thisMonth].
final class ThisMonthPeriod extends ReportPeriod {
  /// The preset; use [ReportPeriod.thisMonth].
  const ThisMonthPeriod();

  @override
  PeriodBounds resolve(int today) {
    final date = fromEpochDay(today);
    return PeriodBounds(
      from: toEpochDay(DateTime.utc(date.year, date.month)),
      to: today,
    );
  }

  @override
  bool operator ==(Object other) => other is ThisMonthPeriod;

  @override
  int get hashCode => (ThisMonthPeriod).hashCode;
}

/// See [ReportPeriod.last12Months].
final class Last12MonthsPeriod extends ReportPeriod {
  /// The preset; use [ReportPeriod.last12Months].
  const Last12MonthsPeriod();

  @override
  PeriodBounds resolve(int today) {
    final date = fromEpochDay(today);
    // DateTime normalises a month below 1 into the previous year.
    return PeriodBounds(
      from: toEpochDay(DateTime.utc(date.year, date.month - 11)),
      to: today,
    );
  }

  @override
  bool operator ==(Object other) => other is Last12MonthsPeriod;

  @override
  int get hashCode => (Last12MonthsPeriod).hashCode;
}

/// See [ReportPeriod.thisYear].
final class ThisYearPeriod extends ReportPeriod {
  /// The preset; use [ReportPeriod.thisYear].
  const ThisYearPeriod();

  @override
  PeriodBounds resolve(int today) => PeriodBounds(
    from: toEpochDay(DateTime.utc(fromEpochDay(today).year)),
    to: today,
  );

  @override
  bool operator ==(Object other) => other is ThisYearPeriod;

  @override
  int get hashCode => (ThisYearPeriod).hashCode;
}

/// See [ReportPeriod.lastYear].
final class LastYearPeriod extends ReportPeriod {
  /// The preset; use [ReportPeriod.lastYear].
  const LastYearPeriod();

  @override
  PeriodBounds resolve(int today) {
    final range = epochDayRange(fromEpochDay(today).year - 1)!;
    return PeriodBounds(from: range.from, to: range.to);
  }

  @override
  bool operator ==(Object other) => other is LastYearPeriod;

  @override
  int get hashCode => (LastYearPeriod).hashCode;
}

/// See [ReportPeriod.allTime].
final class AllTimePeriod extends ReportPeriod {
  /// The preset; use [ReportPeriod.allTime].
  const AllTimePeriod();

  @override
  PeriodBounds resolve(int today) => const PeriodBounds(from: null, to: null);

  @override
  bool operator ==(Object other) => other is AllTimePeriod;

  @override
  int get hashCode => (AllTimePeriod).hashCode;
}

/// A period picked by the user, both dates included.
///
/// The picker enforces `from <= to`.
final class CustomPeriod extends ReportPeriod {
  /// The period from [from] to [to], both included; only their calendar
  /// dates count.
  const CustomPeriod({required this.from, required this.to});

  /// The first day included.
  final DateTime from;

  /// The last day included.
  final DateTime to;

  @override
  PeriodBounds resolve(int today) =>
      PeriodBounds(from: toEpochDay(from), to: toEpochDay(to));

  @override
  bool operator ==(Object other) =>
      other is CustomPeriod &&
      toEpochDay(other.from) == toEpochDay(from) &&
      toEpochDay(other.to) == toEpochDay(to);

  @override
  int get hashCode => Object.hash(toEpochDay(from), toEpochDay(to));

  @override
  String toString() => 'CustomPeriod(from: $from, to: $to)';
}
