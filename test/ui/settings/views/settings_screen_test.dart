import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/app_info.dart';
import 'package:my_vehicles/domain/models/app_settings.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';
import 'package:my_vehicles/domain/models/backup_error.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/secret_tap_detector.dart';
import 'package:my_vehicles/ui/settings/view_models/settings_view_model.dart';
import 'package:my_vehicles/ui/settings/views/backup_section.dart';
import 'package:my_vehicles/ui/settings/views/settings_screen.dart';
import 'package:my_vehicles/utils/result.dart';

import '../settings_fakes.dart';

const _configured = AppSettings(backupAgentUrl: validUrl, backupApiKey: 'k');

void main() {
  late SettingsFixture fixture;

  Future<SettingsViewModel> pumpScreen(
    WidgetTester tester, {
    AppSettings settings = const AppSettings(),
    Size size = const Size(400, 1600),
    Result<AppInfo> appInfo = const Result.ok(FakeAppInfoRepository.appInfo),
    bool notificationsSupported = true,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
    fixture = SettingsFixture(
      settings: settings,
      appInfoResult: appInfo,
      notificationsSupported: notificationsSupported,
    );
    final viewModel = fixture.viewModel();
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('it'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: SettingsScreen(viewModel: viewModel),
      ),
    );
    await tester.pumpAndSettle();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return viewModel;
  }

  Finder field(String key) => find.descendant(
    of: find.byKey(ValueKey(key)),
    matching: find.byType(TextField),
  );
  bool fieldEnabled(WidgetTester tester, String key) =>
      tester.widget<TextField>(field(key)).enabled ?? true;
  bool enabled(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).onPressed != null;
  final testButton = find.widgetWithText(FilledButton, 'Testa connessione');
  final backupButton = find.widgetWithText(FilledButton, 'Esegui backup');
  final restoreButton = find.widgetWithText(OutlinedButton, 'Ripristina dati');
  bool reloadEnabled(WidgetTester tester) =>
      tester
          .widget<IconButton>(
            find.ancestor(
              of: find.byTooltip('Aggiorna'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed !=
      null;

  testWidgets('the footer keeps the schema when the version is unknown', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      appInfo: Result.error(Exception('no package info')),
    );

    expect(find.text('Versione – (schema 6)'), findsOneWidget);
  });

  testWidgets('a setting that cannot be stored shows a snackbar', (
    tester,
  ) async {
    final viewModel = await pumpScreen(tester, settings: _configured);
    fixture.settings.writeError = Exception('disk full');

    await viewModel.setThemeMode.execute(AppThemeMode.light);
    await tester.pump();

    expect(find.text("Impossibile salvare l'impostazione"), findsOneWidget);
    expect(viewModel.saveFailed, isFalse);

    await tester.pumpAndSettle();
    viewModel.setBackupAgentUrl('http://other.local');
    await tester.pump();
    await tester.pump();
    expect(find.text("Impossibile salvare l'impostazione"), findsOneWidget);
  });

  testWidgets('shows the sections, the version footer and no FAB', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Lingua'), findsOneWidget);
    expect(find.text('Italiano'), findsWidgets);
    expect(find.text('Tema'), findsOneWidget);
    expect(find.text('Backup'), findsOneWidget);
    expect(find.text('Versione 1.0.0 (schema 6)'), findsOneWidget);
    expect(find.text('Ping non ancora eseguito'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  group('Notifiche', () {
    const switchLabel = 'Promemoria scaduti';
    final toggle = find.widgetWithText(SwitchListTile, switchLabel);
    bool isOn(WidgetTester tester) =>
        tester.widget<SwitchListTile>(toggle).value;

    testWidgets('sits after Tema with the switch and its explanation', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Notifiche'), findsOneWidget);
      expect(toggle, findsOneWidget);
      expect(
        find.text('Una notifica alle 10:00 per ogni promemoria scaduto'),
        findsOneWidget,
      );
      expect(isOn(tester), isFalse, reason: 'off by default');
      final theme = tester.getTopLeft(find.text('Tema')).dy;
      final notifications = tester.getTopLeft(find.text('Notifiche')).dy;
      final backup = tester.getTopLeft(find.text('Backup')).dy;
      expect(notifications, greaterThan(theme));
      expect(notifications, lessThan(backup));
    });

    testWidgets('fits at text scale 2 on a 320dp phone', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester, size: const Size(320, 3000));

      expect(tester.takeException(), isNull);
      final card = tester.getRect(
        find.ancestor(of: toggle, matching: find.byType(Card)),
      );
      final hint = tester.getRect(
        find.text('Una notifica alle 10:00 per ogni promemoria scaduto'),
      );
      expect(card.contains(hint.bottomRight - const Offset(1, 1)), isTrue);
    });

    testWidgets('is hidden where notifications are not supported', (
      tester,
    ) async {
      await pumpScreen(tester, notificationsSupported: false);

      expect(find.text('Notifiche'), findsNothing);
      expect(toggle, findsNothing);
      expect(find.text('Tema'), findsOneWidget);
    });

    testWidgets('expanded: in the first column, after Tema', (tester) async {
      await pumpScreen(tester, size: const Size(1000, 900));

      final theme = tester.getTopLeft(find.text('Tema'));
      final notifications = tester.getTopLeft(find.text('Notifiche'));
      expect(notifications.dx, theme.dx);
      expect(notifications.dy, greaterThan(theme.dy));
      expect(toggle, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('expanded: hidden where not supported', (tester) async {
      await pumpScreen(
        tester,
        size: const Size(1000, 900),
        notificationsSupported: false,
      );
      expect(find.text('Notifiche'), findsNothing);
    });

    testWidgets('turning on with the permission granted turns it on', (
      tester,
    ) async {
      await pumpScreen(tester);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(fixture.notifications.calls, [true]);
      expect(isOn(tester), isTrue);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a denied permission keeps it off and points to the system '
        'settings', (tester) async {
      await pumpScreen(tester);
      fixture.notifications.grantOnRequest = false;

      await tester.tap(toggle);
      await tester.pump();
      await tester.pump();

      expect(isOn(tester), isFalse);
      expect(
        find.text(
          'Notifiche non consentite: attivale nelle impostazioni di sistema',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the switch is disabled while the permission is asked', (
      tester,
    ) async {
      await pumpScreen(tester);
      final gate = fixture.notifications.gate = Completer<void>();

      await tester.tap(toggle);
      await tester.pump();
      expect(tester.widget<SwitchListTile>(toggle).onChanged, isNull);

      gate.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(toggle).onChanged, isNotNull);
      expect(isOn(tester), isTrue);
    });

    testWidgets('turning off turns it off', (tester) async {
      await pumpScreen(
        tester,
        settings: const AppSettings(notificationsEnabled: true),
      );
      expect(isOn(tester), isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();

      expect(fixture.notifications.calls, [false]);
      expect(isOn(tester), isFalse);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a failure shows the save error', (tester) async {
      await pumpScreen(tester);
      fixture.notifications.error = Exception('no channel');

      await tester.tap(toggle);
      await tester.pump();
      await tester.pump();

      expect(isOn(tester), isFalse);
      expect(find.text("Impossibile salvare l'impostazione"), findsOneWidget);
    });
  });

  group('URL field', () {
    testWidgets('shows the error only for a non-blank, non-http(s) URL', (
      tester,
    ) async {
      await pumpScreen(tester);
      const error = 'URL non valido (deve iniziare con http:// o https://)';
      expect(find.text(error), findsNothing);

      await tester.enterText(field('backupUrl'), '192.168.1.10:3000');
      await tester.pump();
      expect(find.text(error), findsOneWidget);

      await tester.enterText(field('backupUrl'), validUrl);
      await tester.pump();
      expect(find.text(error), findsNothing);

      await tester.enterText(field('backupUrl'), '   ');
      await tester.pump();
      expect(find.text(error), findsNothing);
      await tester.pumpAndSettle();
      expect(fixture.settings.writes.last, 'url=   ');
    });

    testWidgets('the clear button empties and stores the URL', (tester) async {
      await pumpScreen(tester, settings: _configured);

      await tester.tap(find.byTooltip('Cancella URL'));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(field('backupUrl')).controller!.text, '');
      expect(fixture.settings.writes.last, 'url=');
      expect(find.byTooltip('Cancella URL'), findsNothing);
    });
  });

  group('API key field', () {
    for (final (url, isEnabled) in [
      ('', false),
      ('ftp://x', false),
      ('nas.local', false),
      (validUrl, true),
      ('https://host.example/path', true),
    ]) {
      testWidgets('URL "$url" -> enabled: $isEnabled', (tester) async {
        await pumpScreen(tester);

        await tester.enterText(field('backupUrl'), url);
        await tester.pump();

        expect(fieldEnabled(tester, 'backupApiKey'), isEnabled);
        // The blank-key error shows only once the field is enabled.
        expect(
          find.text('API key richiesta'),
          isEnabled ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('typing a key clears the error and is stored', (tester) async {
      await pumpScreen(
        tester,
        settings: const AppSettings(backupAgentUrl: validUrl),
      );

      await tester.enterText(field('backupApiKey'), 'secret');
      await tester.pumpAndSettle();

      expect(find.text('API key richiesta'), findsNothing);
      expect(fixture.settings.writes.last, 'key=secret');
      expect(
        tester.widget<TextField>(field('backupApiKey')).obscureText,
        isTrue,
      );
    });
  });

  group('buttons', () {
    for (final settings in [
      const AppSettings(),
      const AppSettings(backupAgentUrl: validUrl),
      const AppSettings(backupAgentUrl: 'ftp://x', backupApiKey: 'k'),
    ]) {
      testWidgets('all disabled while inputs are invalid: $settings', (
        tester,
      ) async {
        await pumpScreen(tester, settings: settings);

        expect(enabled(tester, testButton), isFalse);
        expect(enabled(tester, backupButton), isFalse);
        expect(enabled(tester, restoreButton), isFalse);
        expect(reloadEnabled(tester), isFalse);
      });
    }

    testWidgets('all enabled with valid inputs and idle states', (
      tester,
    ) async {
      await pumpScreen(tester, settings: _configured);

      expect(enabled(tester, testButton), isTrue);
      expect(enabled(tester, backupButton), isTrue);
      expect(enabled(tester, restoreButton), isTrue);
      expect(reloadEnabled(tester), isTrue);
    });

    testWidgets('testing the connection disables the button, then shows OK '
        'and the stats', (tester) async {
      await pumpScreen(tester, settings: _configured);
      fixture.backup.gate = Completer();

      await tester.tap(testButton);
      await tester.pump();
      expect(enabled(tester, testButton), isFalse);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      fixture.backup.gate!.complete();
      await tester.pumpAndSettle();
      expect(enabled(tester, testButton), isTrue);
      expect(find.text('OK — 2026-12-27T10:00:00.000Z'), findsOneWidget);
      expect(find.text('63'), findsOneWidget);
    });

    testWidgets('a failed test shows the localized error', (tester) async {
      await pumpScreen(tester, settings: _configured);
      fixture.backup.pingResult = const Result.error(BackupServerError(401));

      await tester.tap(testButton);
      await tester.pumpAndSettle();

      expect(find.text('Errore: Errore server: 401'), findsOneWidget);
    });

    testWidgets('reloading the stats while loading is disabled', (
      tester,
    ) async {
      await pumpScreen(tester, settings: _configured);
      fixture.backup.gate = Completer();

      await tester.tap(find.byTooltip('Aggiorna'));
      await tester.pump();
      expect(reloadEnabled(tester), isFalse);
      expect(find.text('Caricamento statistiche…'), findsOneWidget);

      fixture.backup.gate!.complete();
      await tester.pumpAndSettle();
      expect(reloadEnabled(tester), isTrue);
    });
  });

  group('backup and restore', () {
    testWidgets('backup shows the step progress; OK resets it', (tester) async {
      final viewModel = await pumpScreen(tester, settings: _configured);
      fixture.backup.gate = Completer();

      await tester.tap(backupButton);
      await tester.pump();
      expect(find.text('Verifica connessione al server'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'OK'))
            .onPressed,
        isNull,
      );

      fixture.backup.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Caricamento dati'), findsOneWidget);
      expect(find.text('87 record aggiornati'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(viewModel.canBackup, isTrue);
    });

    testWidgets('a failed ping shows the server error in the dialog', (
      tester,
    ) async {
      await pumpScreen(tester, settings: _configured);
      fixture.backup.pingResult = const Result.error(BackupServerError(401));

      await tester.tap(backupButton);
      await tester.pumpAndSettle();

      expect(find.text('Errore server: 401'), findsOneWidget);
    });

    testWidgets('restore needs confirmation: cancel does nothing', (
      tester,
    ) async {
      await pumpScreen(tester, settings: _configured);

      await tester.tap(restoreButton);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Annulla'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(fixture.backup.calls, isEmpty);
    });

    testWidgets('restore needs confirmation: confirm runs it', (tester) async {
      await pumpScreen(tester, settings: _configured);

      await tester.tap(restoreButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Ripristina dati'),
        ),
      );
      await tester.pumpAndSettle();

      expect(fixture.backup.calls, ['ping', 'restore']);
      expect(find.text('Download e importazione dati'), findsOneWidget);
      expect(find.text('42 record importati'), findsOneWidget);
    });
  });

  group('hidden seed gesture', () {
    Future<void> tapTitle(WidgetTester tester, int times) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(find.byType(SecretTapDetector).last);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('4 taps on the title do not open the dialog', (tester) async {
      await pumpScreen(tester);
      await tapTitle(tester, 4);
      expect(find.text('Reset dati demo'), findsNothing);
    });

    testWidgets('5 taps open it; confirming seeds the demo data', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tapTitle(tester, 5);
      expect(find.text('Reset dati demo'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Reimposta'));
      await tester.pumpAndSettle();

      expect(fixture.demoData.seeded, 1);
    });
  });

  testWidgets('selecting a theme stores it', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Scuro'));
    await tester.pumpAndSettle();

    expect(fixture.settings.writes, ['theme=dark']);
  });

  testWidgets('selecting a language stores it', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(fixture.settings.writes, ['locale=en']);
  });

  testWidgets('expanded: Backup sits in a second column beside Lingua', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(1000, 900));

    final language = tester.getTopLeft(find.text('Lingua'));
    final backup = tester.getTopLeft(
      find.descendant(
        of: find.byType(BackupSection),
        matching: find.text('Backup'),
      ),
    );
    expect(backup.dy, language.dy);
    expect(backup.dx, greaterThan(language.dx + 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact: no overflow at 360dp', (tester) async {
    await pumpScreen(
      tester,
      settings: _configured,
      size: const Size(360, 1800),
    );
    expect(tester.takeException(), isNull);
  });
}
