import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:my_vehicles/domain/formatters.dart';
import 'package:my_vehicles/domain/models/report_results.dart';
import 'package:my_vehicles/l10n/app_localizations_en.dart';
import 'package:my_vehicles/l10n/app_localizations_it.dart';
import 'package:my_vehicles/ui/reports/views/charts/chart_data.dart';

import '../../report_fixtures.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  group('ChartBucket.listFor', () {
    test('monthly buckets in one year have short labels and no year', () {
      final buckets = ChartBucket.listFor(
        [monthBucket(2026, 1), monthBucket(2026, 2), monthBucket(2026, 10)],
        BucketGranularity.month,
        Formatters('it'),
      );
      expect(buckets.map((b) => b.label), ['gen', 'feb', 'ott']);
      expect(buckets.last.fullLabel, 'ottobre 2026');
      expect(buckets.every((b) => b.yearLabel == null), isTrue);
    });

    test('a monthly range crossing years prints the year under the first '
        'bucket and each January', () {
      final buckets = ChartBucket.listFor(
        [
          monthBucket(2025, 11),
          monthBucket(2025, 12),
          monthBucket(2026, 1),
          monthBucket(2026, 2),
        ],
        BucketGranularity.month,
        Formatters('en'),
      );
      expect(buckets.map((b) => b.label), ['Nov', 'Dec', 'Jan', 'Feb']);
      expect(buckets.map((b) => b.yearLabel), ['2025', null, '2026', null]);
      expect(buckets[2].fullLabel, 'January 2026');
    });

    test('yearly buckets are labelled by year', () {
      final buckets = ChartBucket.listFor(
        [
          const ReportBucket(year: 2021, month: null, from: 0, to: 0),
          const ReportBucket(year: 2022, month: null, from: 0, to: 0),
        ],
        BucketGranularity.year,
        Formatters('it'),
      );
      expect(buckets, const [
        ChartBucket(label: '2021', fullLabel: '2021'),
        ChartBucket(label: '2022', fullLabel: '2022'),
      ]);
    });
  });

  group('BucketGranularityLabels', () {
    final it = AppLocalizationsIt();
    final en = AppLocalizationsEn();

    test('table header and caption', () {
      expect(BucketGranularity.month.tableHeader(it), 'Mese');
      expect(BucketGranularity.year.tableHeader(en), 'Year');
      expect(BucketGranularity.month.caption(it), 'Per mese');
      expect(BucketGranularity.year.caption(en), 'By year');
    });

    test('chart semantics label', () {
      expect(
        BucketGranularity.month.chartSemanticsLabel(it, [
          'Carburante',
          'Manutenzioni',
        ]),
        'Carburante, Manutenzioni per mese',
      );
      expect(
        BucketGranularity.year.chartSemanticsLabel(en, ['Fuel economy']),
        'Fuel economy by year',
      );
    });
  });

  group('NiceScale', () {
    test('zero-based spend scale uses nice steps', () {
      final scale = NiceScale.fit(0, 580, zeroBased: true);
      expect(scale.lo, 0);
      expect(scale.step, 200);
      expect(scale.hi, 600);
      expect(scale.ticks, [0, 200, 400, 600]);
    });

    test('data-fitted scale does not start at zero', () {
      final scale = NiceScale.fit(13.2, 17.9);
      expect(scale.lo, greaterThan(0));
      expect(scale.lo, lessThanOrEqualTo(13.2));
      expect(scale.hi, greaterThanOrEqualTo(17.9));
      expect(scale.ticks.length, inInclusiveRange(3, 5));
    });

    test('an all-zero spend range still has whole steps', () {
      final scale = NiceScale.fit(0, 0, zeroBased: true);
      expect(scale.step, 1);
      expect(scale.hi, 3);
    });

    test('a flat data range gets some height', () {
      final scale = NiceScale.fit(1.7, 1.7);
      expect(scale.hi, greaterThan(scale.lo));
      expect(scale.lo, lessThanOrEqualTo(1.7));
      expect(scale.hi, greaterThanOrEqualTo(1.7));
    });
  });
}
