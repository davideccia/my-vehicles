import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';

/// Pumps [child] in a light-themed app in [locale] (Italian by default),
/// inside a [padding] (16dp by default) [Scaffold] body.
///
/// [size] sets the logical window size for this test; [scrollable] puts the
/// padded child in a [SingleChildScrollView]; [disableAnimations] turns
/// animations off through [MediaQuery].
Future<void> pumpInApp(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('it'),
  Size? size,
  EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  bool scrollable = false,
  bool disableAnimations = false,
}) {
  if (size != null) {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.reset);
  }
  final Widget home = Scaffold(
    body: scrollable
        ? SingleChildScrollView(padding: padding, child: child)
        : Padding(padding: padding, child: child),
  );
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      home: disableAnimations
          ? Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: home,
              ),
            )
          : home,
    ),
  );
}
