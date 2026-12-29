import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/epoch_day.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/reminder_progress_bar.dart';

import 'widget_test_app.dart';

void main() {
  final scheme = AppTheme.light().colorScheme;

  Future<void> pumpBar(
    WidgetTester tester,
    int current, {
    Locale locale = const Locale('it'),
  }) async {
    await pumpInApp(
      tester,
      ReminderProgressBar(
        threshold: KmProgress.compute(
          currentOdometer: current,
          lastServiceOdometer: 10000,
          every: 15000,
        ),
        trailing: locale.languageCode == 'it'
            ? 'Ogni 15.000 km'
            : 'Every 15,000 km',
      ),
      locale: locale,
    );
    await tester.pumpAndSettle();
  }

  LinearProgressIndicator bar(WidgetTester tester) =>
      tester.widget(find.byType(LinearProgressIndicator));

  testWidgets('ok: remaining km in ok, primary fill, grouped figures', (
    tester,
  ) async {
    await pumpBar(tester, 22000);

    expect(bar(tester).value, closeTo(12000 / 15000, 1e-9));
    expect(bar(tester).color, scheme.primary);
    final text = tester.widget<Text>(find.text('Mancano 3.000 km'));
    expect(text.style?.color, StatusColors.light.ok);
    expect(find.text('Ogni 15.000 km'), findsOneWidget);
  });

  testWidgets('due soon from 90%: warning fill and text', (tester) async {
    await pumpBar(tester, 23500);

    expect(bar(tester).color, StatusColors.light.warning);
    expect(
      tester.widget<Text>(find.text('Mancano 1.500 km')).style?.color,
      StatusColors.light.warning,
    );
  });

  testWidgets('overdue: full error bar and "Scaduto di" text', (tester) async {
    await pumpBar(tester, 25210);

    expect(bar(tester).value, 1);
    expect(bar(tester).color, scheme.error);
    expect(
      tester.widget<Text>(find.text('Scaduto di 210 km')).style?.color,
      scheme.error,
    );
  });

  testWidgets('English uses English grouping', (tester) async {
    await pumpBar(tester, 23540, locale: const Locale('en'));

    expect(find.text('1,460 km remaining'), findsOneWidget);
    expect(find.text('Every 15,000 km'), findsOneWidget);
  });

  group('time threshold', () {
    // 1 January to 1 July 2025: 181 days.
    Future<void> pumpTime(WidgetTester tester, DateTime today) async {
      await pumpInApp(
        tester,
        ReminderProgressBar(
          threshold: TimeProgress(
            anchorDate: DateTime.utc(2025),
            dueDate: DateTime.utc(2025, 7),
            today: toEpochDay(today),
          ),
          trailing: 'Scade il 01/07/2025',
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('ok: days or months left, filled by the days gone', (
      tester,
    ) async {
      await pumpTime(tester, DateTime.utc(2025, 3, 1));

      expect(bar(tester).value, closeTo(59 / 181, 1e-9));
      expect(bar(tester).color, scheme.primary);
      expect(
        tester.widget<Text>(find.text('Mancano 4 mesi')).style?.color,
        StatusColors.light.ok,
      );
      expect(find.text('Scade il 01/07/2025'), findsOneWidget);
    });

    testWidgets('due soon and overdue colours', (tester) async {
      await pumpTime(tester, DateTime.utc(2025, 6, 20));
      expect(bar(tester).color, StatusColors.light.warning);
      expect(find.text('Mancano 11 giorni'), findsOneWidget);

      await pumpTime(tester, DateTime.utc(2025, 7, 3));
      expect(bar(tester).value, 1);
      expect(bar(tester).color, scheme.error);
      expect(
        tester.widget<Text>(find.text('Scaduto da 2 giorni')).style?.color,
        scheme.error,
      );
    });
  });
}
