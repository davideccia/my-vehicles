import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/formatters.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';

/// Pumps an app in [locale] and returns the strings seen by a descendant.
Future<AppLocalizations> _pumpIn(WidgetTester tester, Locale locale) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: Builder(
        builder: (context) {
          l10n = context.l10n;
          return Text(l10n.cdTankStatus(50));
        },
      ),
    ),
  );
  return l10n;
}

void main() {
  test('Italian and English are supported, Italian first', () {
    expect(
      appSupportedLocales,
      unorderedEquals(AppLocalizations.supportedLocales),
    );
    expect(appSupportedLocales.first, const Locale('it'));
  });

  testWidgets('an unsupported device locale falls back to Italian', (
    tester,
  ) async {
    final l10n = await _pumpIn(tester, const Locale('fr'));

    expect(l10n.localeName, 'it');
  });

  testWidgets('Italian strings format placeholders and literal %', (
    tester,
  ) async {
    final l10n = await _pumpIn(tester, const Locale('it'));

    expect(l10n.localeName, 'it');
    expect(l10n.settingsBackupPingOk('x'), 'OK — x');
    expect(l10n.settingsVersion('1.0.0', 6), 'Versione 1.0.0 (schema 6)');
    expect(find.text('Livello serbatoio: 50%'), findsOneWidget);
    expect(
      MaterialLocalizations.of(tester.element(find.byType(Text))).okButtonLabel,
      'OK',
    );
  });

  testWidgets('English strings format placeholders and literal %', (
    tester,
  ) async {
    final l10n = await _pumpIn(tester, const Locale('en'));

    expect(l10n.localeName, 'en');
    expect(l10n.settingsBackupPingOk('x'), 'OK — x');
    expect(
      l10n.vehicleLabelWithPlate('Fiat', 'Panda', 'AB123CD'),
      'Fiat Panda (AB123CD)',
    );
    expect(find.text('Tank level: 50%'), findsOneWidget);
  });

  testWidgets('context.formatters follows the app locale', (tester) async {
    Future<Formatters> formattersIn(Locale locale) async {
      late Formatters formatters;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Builder(
            builder: (context) {
              formatters = context.formatters;
              return const SizedBox();
            },
          ),
        ),
      );
      return formatters;
    }

    final it = await formattersIn(const Locale('it'));
    expect(it.money(1.5), '€1,50');
    expect(await formattersIn(const Locale('it')), same(it));
    expect((await formattersIn(const Locale('en'))).money(1.5), '€1.50');
  });
}
