import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/secret_tap_detector.dart';
import 'package:my_vehicles/ui/settings/views/seed_confirm_dialog.dart';

void main() {
  late int triggered;

  setUp(() => triggered = 0);

  Future<void> pump(WidgetTester tester, {int taps = 5}) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SecretTapDetector(
          taps: taps,
          onTriggered: () => triggered++,
          child: const Text('Impostazioni'),
        ),
      ),
    ),
  );

  Future<void> tapTitle(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await tester.tap(find.text('Impostazioni'));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('5 taps trigger', (tester) async {
    await pump(tester);
    await tapTitle(tester, 5);
    expect(triggered, 1);
  });

  testWidgets('4 taps do not trigger', (tester) async {
    await pump(tester);
    await tapTitle(tester, 4);
    expect(triggered, 0);
  });

  testWidgets('the count resets after triggering', (tester) async {
    await pump(tester);
    await tapTitle(tester, 9);
    expect(triggered, 1);
    await tapTitle(tester, 1);
    expect(triggered, 2);
  });

  testWidgets('honours a custom tap count', (tester) async {
    await pump(tester, taps: 2);
    await tapTitle(tester, 2);
    expect(triggered, 1);
  });

  testWidgets('adds no tap action to semantics', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    expect(
      tester.getSemantics(find.text('Impostazioni')),
      matchesSemantics(label: 'Impostazioni'),
    );
    semantics.dispose();
  });

  group('opening the seed dialog from a title', () {
    Future<void> pumpTitle(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: SecretTapDetector(
                onTriggered: () => showSeedConfirmDialog(context),
                child: const Text('Impostazioni'),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('5 taps open it', (tester) async {
      await pumpTitle(tester);
      await tapTitle(tester, 5);
      await tester.pumpAndSettle();
      expect(find.text('Reset dati demo'), findsOneWidget);
    });

    testWidgets('4 taps do not', (tester) async {
      await pumpTitle(tester);
      await tapTitle(tester, 4);
      await tester.pumpAndSettle();
      expect(find.text('Reset dati demo'), findsNothing);
    });
  });
}
