import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/reports/views/report_icons.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_section_card.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('ReportSectionCard: icon, heading title, actions, body', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      ReportSectionCard(
        icon: ReportIcons.spend,
        title: 'Spesa',
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(ReportIcons.info),
            tooltip: 'Aiuto',
          ),
        ],
        child: const Text('body'),
      ),
    );
    expect(find.byType(Card), findsOneWidget);
    expect(find.byType(InkWell), findsOneWidget, reason: 'only the action');
    final icon = tester.widget<Icon>(find.byIcon(ReportIcons.spend));
    expect(icon.size, 20);
    expect(find.text('body'), findsOneWidget);
    expect(find.byTooltip('Aiuto'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Spesa')),
      matchesSemantics(
        label: 'Spesa',
        isHeader: true,
        textDirection: TextDirection.ltr,
      ),
    );
    handle.dispose();
  });

  testWidgets('group heading and sub-heading are headings', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const Column(
        children: [
          ReportGroupHeading('Spese'),
          ReportSubheading('Per veicolo'),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.text('Spese')),
      isSemantics(label: 'Spese', isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('Per veicolo')),
      isSemantics(label: 'Per veicolo', isHeader: true),
    );
    final context = tester.element(find.text('Spese'));
    final style = tester.widget<Text>(find.text('Spese')).style!;
    expect(style.color, Theme.of(context).colorScheme.primary);
    handle.dispose();
  });
}
