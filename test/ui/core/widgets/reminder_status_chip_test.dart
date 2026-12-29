import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/reminder_status_chip.dart';

import 'widget_test_app.dart';

KmProgress _at(int current) => KmProgress.compute(
  currentOdometer: current,
  lastServiceOdometer: 0,
  every: 10000,
);

void main() {
  group('KmProgress.status', () {
    test('below 90% is ok', () {
      expect(_at(0).status, ReminderStatus.ok);
      expect(_at(8999).status, ReminderStatus.ok);
    });

    test('from 90% until overdue is due soon', () {
      expect(_at(9000).status, ReminderStatus.dueSoon);
      expect(_at(9999).status, ReminderStatus.dueSoon);
    });

    test('reaching the recommended odometer is overdue', () {
      expect(_at(10000).status, ReminderStatus.overdue);
      expect(_at(12000).status, ReminderStatus.overdue);
    });
  });

  testWidgets('ok shows no chip', (tester) async {
    await pumpInApp(
      tester,
      const ReminderStatusChip(status: ReminderStatus.ok),
    );
    expect(find.byType(Text), findsNothing);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('due soon: schedule icon + "In scadenza" on warning', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ReminderStatusChip(status: ReminderStatus.dueSoon),
    );

    expect(find.byIcon(AppIcons.statusDueSoon), findsOneWidget);
    final text = tester.widget<Text>(find.text('In scadenza'));
    expect(text.style?.color, StatusColors.light.onWarningContainer);
  });

  testWidgets('overdue: error icon + "Scaduto" on errorContainer', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ReminderStatusChip(status: ReminderStatus.overdue),
      locale: const Locale('en'),
    );

    expect(find.byIcon(AppIcons.statusOverdue), findsOneWidget);
    final text = tester.widget<Text>(find.text('Overdue'));
    expect(text.style?.color, AppTheme.light().colorScheme.onErrorContainer);
  });
}
