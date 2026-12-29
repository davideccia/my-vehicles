import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';
import 'routing/router.dart';
import 'ui/core/l10n/l10n.dart';
import 'ui/core/themes/theme.dart';
import 'ui/core/view_models/app_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind transparent system bars.
  unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
  // Created once for the app's lifetime, never on a rebuild.
  final router = buildRouter();
  runApp(
    MultiProvider(
      providers: [
        ...providersLocal(),
        ChangeNotifierProvider<AppViewModel>(
          create: (context) => AppViewModel(
            settingsRepository: context.read(),
            systemLanguageCode: PlatformDispatcher.instance.locale.languageCode,
            notificationScheduler: context.read(),
          ),
        ),
      ],
      child: Builder(
        builder: (context) => MyVehiclesApp(
          viewModel: context.read<AppViewModel>(),
          router: router,
        ),
      ),
    ),
  );
}

/// The app root: applies the brand theme and the stored locale and theme
/// mode, and shows the screens of [router].
class MyVehiclesApp extends StatelessWidget {
  /// Creates the app root driven by [viewModel], navigating with [router].
  const MyVehiclesApp({
    required this.viewModel,
    required this.router,
    super.key,
  });

  /// Locale and theme mode source.
  final AppViewModel viewModel;

  /// The app router (`buildRouter()`), created once by the caller.
  final GoRouter router;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => context.l10n.appName,
      locale: viewModel.locale,
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: viewModel.themeMode,
      // Transparent system bars with icons matching the active theme, also
      // on screens without an AppBar.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.systemOverlayStyle(Theme.of(context).brightness),
        child: child!,
      ),
    ),
  );
}
