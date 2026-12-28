import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';

/// Pumps an app in [locale] (Italian by default) with a button that runs
/// [open] and stores what it returns in the record's `result()`; tap "open"
/// to show the dialog.
Future<({Object? Function() result, bool Function() completed})>
pumpDialogLauncher<T>(
  WidgetTester tester,
  Future<T> Function(BuildContext context) open, {
  Locale locale = const Locale('it'),
}) async {
  Object? result;
  var completed = false;
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await open(context);
              completed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  return (result: () => result, completed: () => completed);
}
