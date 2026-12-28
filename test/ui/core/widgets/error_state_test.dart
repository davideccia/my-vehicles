import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/error_state.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows the error icon and message in onSurfaceVariant', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const ErrorState(message: 'Errore nel caricamento dei rifornimenti'),
    );

    final muted = AppTheme.light().colorScheme.onSurfaceVariant;
    final text = tester.widget<Text>(
      find.text('Errore nel caricamento dei rifornimenti'),
    );
    expect(text.style?.color, muted);
    expect(tester.widget<Icon>(find.byIcon(AppIcons.statusError)).color, muted);
  });
}
