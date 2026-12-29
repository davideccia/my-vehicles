import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/report_section.dart';
import 'package:my_vehicles/l10n/app_localizations_en.dart';
import 'package:my_vehicles/l10n/app_localizations_it.dart';
import 'package:my_vehicles/ui/core/themes/typography.dart';
import 'package:my_vehicles/ui/reports/views/report_icons.dart';
import 'package:my_vehicles/ui/reports/views/widgets/insufficient_value.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  test('every reason has its own text in both locales', () {
    for (final l10n in [AppLocalizationsIt(), AppLocalizationsEn()]) {
      final texts = {for (final r in InsufficientReason.values) r.label(l10n)};
      expect(texts, hasLength(InsufficientReason.values.length));
    }
    expect(
      InsufficientReason.singleReading.label(AppLocalizationsIt()),
      'Una sola lettura del contachilometri: ne servono due',
    );
    expect(
      InsufficientReason.zeroKm.label(AppLocalizationsEn()),
      'No distance driven in the period',
    );
  });

  testWidgets('InsufficientValue shows a muted dash read as Non disponibile '
      'and the reason', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      const InsufficientValue(InsufficientReason.noReadingInPeriod),
    );
    expect(find.text('–'), findsOneWidget);
    expect(find.bySemanticsLabel('Non disponibile'), findsOneWidget);
    expect(
      find.text('Nessuna lettura del contachilometri nel periodo'),
      findsOneWidget,
    );
    expect(find.byIcon(ReportIcons.info), findsOneWidget);
    final dash = tester.widget<Text>(find.text('–'));
    final context = tester.element(find.text('–'));
    expect(dash.style!.color, Theme.of(context).colorScheme.onSurfaceVariant);
    expect(dash.style!.fontWeight, AppTypography.regular);
    expect(dash.style!.fontSize, 24);
    handle.dispose();
  });

  testWidgets('InsufficientFigure takes the style it replaces', (tester) async {
    await pumpInApp(
      tester,
      InsufficientFigure(style: AppTextStyles.figureSmall),
    );
    expect(tester.widget<Text>(find.text('–')).style!.fontSize, 14);
  });

  testWidgets('ReportNote shows its icon and wraps', (tester) async {
    await pumpInApp(
      tester,
      const SizedBox(
        width: 120,
        child: ReportNote(
          'Seleziona un veicolo per vedere l\'andamento',
          icon: ReportIcons.lineChart,
        ),
      ),
    );
    expect(find.byIcon(ReportIcons.lineChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
