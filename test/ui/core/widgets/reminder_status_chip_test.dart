import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/reminder_progress.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/reminder_status_chip.dart';

import 'widget_test_app.dart';

ReminderProgress _at(int current) => ReminderProgress.compute(
  currentOdometer: current,
  lastServiceOdometer: 0,
  every: 10000,
);

void main() {
  group('ReminderStatus.of', () {
    test('below 90% is ok', () {
      expect(ReminderStatus.of(_at(0)), ReminderStatus.ok);
      expect(ReminderStatus.of(_at(8999)), ReminderStatus.ok);
    });

    test('from 90% until overdue is due soon', () {
      expect(ReminderStatus.of(_at(9000)), ReminderStatus.dueSoon);
      expect(ReminderStatus.of(_at(9999)), ReminderStatus.dueSoon);
    });

    test('reaching the recommended odometer is overdue', () {
      expect(ReminderStatus.of(_at(10000)), ReminderStatus.overdue);
      expect(ReminderStatus.of(_at(12000)), ReminderStatus.overdue);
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
