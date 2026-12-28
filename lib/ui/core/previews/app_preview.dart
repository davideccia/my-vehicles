/// Widget Previewer support (`flutter widget-preview start`): an annotation
/// that shows a component in the app's light and dark themes, in Italian.
library;

import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../themes/theme.dart';

/// Previews the annotated widget twice, in [AppTheme.light] and
/// [AppTheme.dark], with the app's localizations (Italian) and a padded
/// [Scaffold] around it.
final class AppPreview extends MultiPreview {
  /// Creates light and dark previews named [name] in [group].
  const AppPreview({required this.name, this.group = 'Components'});

  /// The preview name; the theme is appended.
  final String name;

  /// The previewer group.
  final String group;

  @override
  List<Preview> get previews => const [
    Preview(
      brightness: Brightness.light,
      theme: appPreviewTheme,
      localizations: appPreviewLocalizations,
      wrapper: appPreviewWrapper,
    ),
    Preview(
      brightness: Brightness.dark,
      theme: appPreviewTheme,
      localizations: appPreviewLocalizations,
      wrapper: appPreviewWrapper,
    ),
  ];

  @override
  List<Preview> transform() => [
    for (final preview in super.transform())
      (preview.toBuilder()
            ..group = group
            ..name = '$name (${preview.brightness!.name})')
          .build(),
  ];
}

/// The app theme matching the previewer's brightness.
PreviewThemeData appPreviewTheme() => const _AppPreviewTheme();

/// The app's localizations, Italian first.
PreviewLocalizationsData appPreviewLocalizations() =>
    const PreviewLocalizationsData(
      locale: Locale('it'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
    );

/// A padded [Scaffold] page, so components get a surface and an overlay.
Widget appPreviewWrapper(Widget child) => Scaffold(
  body: Center(
    child: Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: child),
  ),
);

final class _AppPreviewTheme extends PreviewThemeData {
  const _AppPreviewTheme();

  @override
  Widget apply(BuildContext context, Widget child) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Theme(data: dark ? AppTheme.dark() : AppTheme.light(), child: child);
  }
}
