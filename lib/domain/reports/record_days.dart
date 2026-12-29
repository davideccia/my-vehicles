/// Day helpers over a whole report snapshot.
library;

import '../epoch_day.dart';
import '../models/report_data.dart';

/// The epoch day of the earliest refuel or service in [data], of any
/// vehicle; null when there is none.
///
/// The custom range picker starts here (`docs/07-design-system.md` §11.1),
/// whatever vehicle is selected.
int? firstRecordDay(ReportData data) {
  int? first;
  for (final date in [
    for (final r in data.refuels) r.date,
    for (final s in data.services) s.date,
  ]) {
    final day = toEpochDay(date);
    if (first == null || day < first) first = day;
  }
  return first;
}
