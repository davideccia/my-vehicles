import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'ui/core/l10n/l10n.dart';
import 'ui/core/view_models/app_view_model.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ...providersLocal(),
        ChangeNotifierProvider<AppViewModel>(
          create: (context) => AppViewModel(
            settingsRepository: context.read(),
            systemLanguageCode: PlatformDispatcher.instance.locale.languageCode,
          ),
        ),
      ],
      child: Builder(
        builder: (context) =>
            MyVehiclesApp(viewModel: context.read<AppViewModel>()),
      ),
    ),
  );
}

/// The app root: applies the stored locale and theme mode.
///
/// The design-system theme (Step 4.3) and the router (`MaterialApp.router`,
/// Step 4.11) arrive in phase 4; until then it shows a placeholder.
class MyVehiclesApp extends StatelessWidget {
  /// Creates the app root driven by [viewModel].
  const MyVehiclesApp({required this.viewModel, super.key});

  /// Locale and theme mode source.
  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      locale: viewModel.locale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: ThemeData(),
      darkTheme: ThemeData(brightness: Brightness.dark),
      themeMode: viewModel.themeMode,
      home: const _Placeholder(),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(context.l10n.navVehicles)));
}
