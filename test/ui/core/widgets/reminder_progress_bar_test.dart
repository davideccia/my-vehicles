import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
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
        progress: ReminderProgress.compute(
          currentOdometer: current,
          lastServiceOdometer: 10000,
          every: 15000,
        ),
        everyKm: 15000,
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
}
