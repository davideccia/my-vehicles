import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/data/repositories/settings_repository_local.dart';
import 'package:my_vehicles/data/services/settings/settings_service.dart';
import 'package:my_vehicles/domain/models/app_theme_mode.dart';
import 'package:my_vehicles/main.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/view_models/app_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SettingsRepositoryLocal repository;
  late AppViewModel viewModel;

  Future<void> pumpApp(WidgetTester tester, {String system = 'it'}) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    repository = SettingsRepositoryLocal(
      service: SettingsService(preferences: SharedPreferencesAsync()),
    );
    viewModel = AppViewModel(
      settingsRepository: repository,
      systemLanguageCode: system,
    );
    // A one-page router: these tests cover locale and theme, the real
    // routes are covered in test/routing/router_test.dart.
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) =>
              Scaffold(body: Text(context.l10n.navVehicles)),
        ),
      ],
    );
    addTearDown(() {
      router.dispose();
      viewModel.dispose();
      repository.dispose();
    });
    await tester.pumpWidget(
      MyVehiclesApp(viewModel: viewModel, router: router),
    );
    await tester.pumpAndSettle();
  }

  ThemeMode appThemeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

  testWidgets('first launch on an Italian device shows Italian', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(repository.current.locale, 'it');
    expect(find.text('Veicoli'), findsOneWidget);
  });

  testWidgets('first launch on a non-Italian device shows English', (
    tester,
  ) async {
    await pumpApp(tester, system: 'de');

    expect(repository.current.locale, 'en');
    expect(find.text('Vehicles'), findsOneWidget);
  });

  testWidgets('changing the locale rebuilds the texts without restart', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.runAsync(() => repository.setLocale('en'));
    await tester.pumpAndSettle();

    expect(find.text('Vehicles'), findsOneWidget);
    expect(find.text('Veicoli'), findsNothing);
  });

  testWidgets('the theme mode follows the settings', (tester) async {
    await pumpApp(tester);
    expect(appThemeMode(tester), ThemeMode.system);

    await tester.runAsync(() => repository.setThemeMode(AppThemeMode.dark));
    await tester.pumpAndSettle();
    expect(appThemeMode(tester), ThemeMode.dark);

    await tester.runAsync(() => repository.setThemeMode(AppThemeMode.light));
    await tester.pumpAndSettle();
    expect(appThemeMode(tester), ThemeMode.light);
  });
}
