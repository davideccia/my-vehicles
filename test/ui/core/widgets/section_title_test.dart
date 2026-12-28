import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/section_title.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('shows the text as a primary titleSmall heading', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, const SectionTitle('Backup'));

    final text = tester.widget<Text>(find.text('Backup'));
    final theme = AppTheme.light();
    expect(text.style?.color, theme.colorScheme.primary);
    expect(text.style?.fontSize, theme.textTheme.titleSmall?.fontSize);
    expect(
      tester.getSemantics(find.text('Backup')),
      matchesSemantics(label: 'Backup', isHeader: true),
    );
    handle.dispose();
  });
}
