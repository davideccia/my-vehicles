import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/overdue_banner.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows the alert text and icon on errorContainer', (
    tester,
  ) async {
    await pumpInApp(tester, const OverdueBanner());

    final scheme = AppTheme.light().colorScheme;
    final text = tester.widget<Text>(
      find.text('Uno o più promemoria richiedono intervento'),
    );
    expect(text.style?.color, scheme.onErrorContainer);
    expect(find.byIcon(AppIcons.statusOverdue), findsOneWidget);
  });
}
