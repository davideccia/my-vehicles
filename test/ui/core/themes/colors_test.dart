import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/colors.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';

/// Every role of a [ColorScheme], by name.
Map<String, Color> _roles(ColorScheme s) => {
  'primary': s.primary,
  'onPrimary': s.onPrimary,
  'primaryContainer': s.primaryContainer,
  'onPrimaryContainer': s.onPrimaryContainer,
  'primaryFixed': s.primaryFixed,
  'primaryFixedDim': s.primaryFixedDim,
  'onPrimaryFixed': s.onPrimaryFixed,
  'onPrimaryFixedVariant': s.onPrimaryFixedVariant,
  'secondary': s.secondary,
  'onSecondary': s.onSecondary,
  'secondaryContainer': s.secondaryContainer,
  'onSecondaryContainer': s.onSecondaryContainer,
  'secondaryFixed': s.secondaryFixed,
  'secondaryFixedDim': s.secondaryFixedDim,
  'onSecondaryFixed': s.onSecondaryFixed,
  'onSecondaryFixedVariant': s.onSecondaryFixedVariant,
  'tertiary': s.tertiary,
  'onTertiary': s.onTertiary,
  'tertiaryContainer': s.tertiaryContainer,
  'onTertiaryContainer': s.onTertiaryContainer,
  'tertiaryFixed': s.tertiaryFixed,
  'tertiaryFixedDim': s.tertiaryFixedDim,
  'onTertiaryFixed': s.onTertiaryFixed,
  'onTertiaryFixedVariant': s.onTertiaryFixedVariant,
  'error': s.error,
  'onError': s.onError,
  'errorContainer': s.errorContainer,
  'onErrorContainer': s.onErrorContainer,
  'surface': s.surface,
  'onSurface': s.onSurface,
  'onSurfaceVariant': s.onSurfaceVariant,
  'surfaceDim': s.surfaceDim,
  'surfaceBright': s.surfaceBright,
  'surfaceContainerLowest': s.surfaceContainerLowest,
  'surfaceContainerLow': s.surfaceContainerLow,
  'surfaceContainer': s.surfaceContainer,
  'surfaceContainerHigh': s.surfaceContainerHigh,
  'surfaceContainerHighest': s.surfaceContainerHighest,
  'outline': s.outline,
  'outlineVariant': s.outlineVariant,
  'inverseSurface': s.inverseSurface,
  'onInverseSurface': s.onInverseSurface,
  'inversePrimary': s.inversePrimary,
  'shadow': s.shadow,
  'scrim': s.scrim,
  'surfaceTint': s.surfaceTint,
};

/// The light palette.
const _lightSpec = {
  'primary': 0xFF1E2A30,
  'onPrimary': 0xFFFFFFFF,
  'primaryContainer': 0xFFD7E4EC,
  'onPrimaryContainer': 0xFF111D23,
  'primaryFixed': 0xFFD7E4EC,
  'primaryFixedDim': 0xFFBBC8D0,
  'onPrimaryFixed': 0xFF111D23,
  'onPrimaryFixedVariant': 0xFF3C494F,
  'secondary': 0xFF595F63,
  'onSecondary': 0xFFFFFFFF,
  'secondaryContainer': 0xFFDEE3E7,
  'onSecondaryContainer': 0xFF171C20,
  'secondaryFixed': 0xFFDEE3E7,
  'secondaryFixedDim': 0xFFC2C7CB,
  'onSecondaryFixed': 0xFF171C20,
  'onSecondaryFixedVariant': 0xFF42484B,
  'tertiary': 0xFF835400,
  'onTertiary': 0xFFFFFFFF,
  'tertiaryContainer': 0xFFF2A93B,
  'onTertiaryContainer': 0xFF1E2A30,
  'tertiaryFixed': 0xFFFFDDB5,
  'tertiaryFixedDim': 0xFFFFB956,
  'onTertiaryFixed': 0xFF2A1800,
  'onTertiaryFixedVariant': 0xFF633F00,
  'error': 0xFFAB3A29,
  'onError': 0xFFFFFFFF,
  'errorContainer': 0xFFFFDAD4,
  'onErrorContainer': 0xFF731308,
  'surface': 0xFFF1EEE8,
  'onSurface': 0xFF1E2A30,
  'onSurfaceVariant': 0xFF4D575C,
  'surfaceDim': 0xFFD9D6CE,
  'surfaceBright': 0xFFF8F6F1,
  'surfaceContainerLowest': 0xFFFFFFFF,
  'surfaceContainerLow': 0xFFFAF8F4,
  'surfaceContainer': 0xFFEBE8E1,
  'surfaceContainerHigh': 0xFFE5E2DA,
  'surfaceContainerHighest': 0xFFDFDCD4,
  'outline': 0xFF737B80,
  'outlineVariant': 0xFFD6D2C8,
  'inverseSurface': 0xFF1E2A30,
  'onInverseSurface': 0xFFF1EEE8,
  'inversePrimary': 0xFFF2A93B,
  'shadow': 0xFF000000,
  'scrim': 0xFF000000,
  'surfaceTint': 0x00000000,
};

/// The dark palette; fixed roles as in light.
const _darkSpec = {
  'primary': 0xFFBBC8D0,
  'onPrimary': 0xFF263238,
  'primaryContainer': 0xFF3C494F,
  'onPrimaryContainer': 0xFFD7E4EC,
  'primaryFixed': 0xFFD7E4EC,
  'primaryFixedDim': 0xFFBBC8D0,
  'onPrimaryFixed': 0xFF111D23,
  'onPrimaryFixedVariant': 0xFF3C494F,
  'secondary': 0xFFC2C7CB,
  'onSecondary': 0xFF2B3135,
  'secondaryContainer': 0xFF42484B,
  'onSecondaryContainer': 0xFFDEE3E7,
  'secondaryFixed': 0xFFDEE3E7,
  'secondaryFixedDim': 0xFFC2C7CB,
  'onSecondaryFixed': 0xFF171C20,
  'onSecondaryFixedVariant': 0xFF42484B,
  'tertiary': 0xFFFFB956,
  'onTertiary': 0xFF452B00,
  'tertiaryContainer': 0xFFF2A93B,
  'onTertiaryContainer': 0xFF1E2A30,
  'tertiaryFixed': 0xFFFFDDB5,
  'tertiaryFixedDim': 0xFFFFB956,
  'onTertiaryFixed': 0xFF2A1800,
  'onTertiaryFixedVariant': 0xFF633F00,
  'error': 0xFFFFB4A7,
  'onError': 0xFF660802,
  'errorContainer': 0xFF862114,
  'onErrorContainer': 0xFFFFDAD4,
  'surface': 0xFF0F1A1F,
  'onSurface': 0xFFF1EEE8,
  'onSurfaceVariant': 0xFFC2C7CB,
  'surfaceDim': 0xFF0F1A1F,
  'surfaceBright': 0xFF333F45,
  'surfaceContainerLowest': 0xFF09151B,
  'surfaceContainerLow': 0xFF172328,
  'surfaceContainer': 0xFF1E2A30,
  'surfaceContainerHigh': 0xFF263238,
  'surfaceContainerHighest': 0xFF2F3B41,
  'outline': 0xFF8C9195,
  'outlineVariant': 0xFF3A464C,
  'inverseSurface': 0xFFF1EEE8,
  'onInverseSurface': 0xFF1E2A30,
  'inversePrimary': 0xFF835400,
  'shadow': 0xFF000000,
  'scrim': 0xFF000000,
  'surfaceTint': 0x00000000,
};

/// WCAG 2.x relative luminance.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG 2.x contrast ratio of [a] against [b].
double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

const _text = 4.5;
const _graphic = 3.0;

/// One contrast row: foreground, background, documented ratio, threshold.
typedef _Pair = (String, Color, Color, double, double);

List<_Pair> _pairs(ColorScheme s, StatusColors st, {required bool light}) {
  final card = s.surfaceContainerLow;
  return [
    (
      'onSurface on surface',
      s.onSurface,
      s.surface,
      light ? 12.69 : 15.27,
      _text,
    ),
    ('onSurface on card', s.onSurface, card, light ? 13.85 : 13.87, _text),
    (
      'onSurfaceVariant on surface',
      s.onSurfaceVariant,
      s.surface,
      light ? 6.40 : 10.38,
      _text,
    ),
    (
      'onSurfaceVariant on card',
      s.onSurfaceVariant,
      card,
      light ? 6.99 : 9.43,
      _text,
    ),
    (
      'onSurfaceVariant on surfaceContainerHighest',
      s.onSurfaceVariant,
      s.surfaceContainerHighest,
      light ? 5.41 : 6.76,
      _text,
    ),
    (
      'onPrimary on primary',
      s.onPrimary,
      s.primary,
      light ? 14.69 : 7.70,
      _text,
    ),
    (
      'onPrimaryContainer on primaryContainer',
      s.onPrimaryContainer,
      s.primaryContainer,
      light ? 13.24 : 7.17,
      _text,
    ),
    (
      'onSecondaryContainer on secondaryContainer',
      s.onSecondaryContainer,
      s.secondaryContainer,
      light ? 13.28 : 7.19,
      _text,
    ),
    ('tertiary on card', s.tertiary, card, light ? 6.12 : 9.43, _text),
    (
      'onTertiaryContainer on tertiaryContainer',
      s.onTertiaryContainer,
      s.tertiaryContainer,
      7.36,
      _text,
    ),
    ('error on surface', s.error, s.surface, light ? 5.38 : 10.39, _text),
    ('error on card', s.error, card, light ? 5.88 : 9.44, _text),
    (
      'error on dialogs and menus (surfaceContainerHigh)',
      s.error,
      s.surfaceContainerHigh,
      light ? 4.82 : 7.73,
      _text,
    ),
    ('onError on error', s.onError, s.error, light ? 6.23 : 7.71, _text),
    (
      'onErrorContainer on errorContainer',
      s.onErrorContainer,
      s.errorContainer,
      light ? 8.89 : 7.24,
      _text,
    ),
    (
      'onInverseSurface on inverseSurface',
      s.onInverseSurface,
      s.inverseSurface,
      12.69,
      _text,
    ),
    (
      'inversePrimary on inverseSurface',
      s.inversePrimary,
      s.inverseSurface,
      light ? 7.36 : 5.61,
      _text,
    ),
    ('outline on surface', s.outline, s.surface, light ? 3.72 : 5.56, _graphic),
    (
      'primary on surfaceContainerHighest (gauge)',
      s.primary,
      s.surfaceContainerHighest,
      light ? 10.72 : 6.74,
      _graphic,
    ),
    // Status colours.
    if (light) ('ok on surface', st.ok, s.surface, 5.60, _text),
    ('ok on card', st.ok, card, light ? 6.12 : 9.46, _text),
    (
      'onOkContainer on okContainer',
      st.onOkContainer,
      st.okContainer,
      light ? 10.05 : 7.20,
      _text,
    ),
    ('warning on card', st.warning, card, light ? 6.09 : 9.43, _text),
    if (light)
      (
        'warning fill on track',
        st.warning,
        s.surfaceContainerHighest,
        4.72,
        _graphic,
      ),
    (
      'onWarningContainer on warningContainer',
      st.onWarningContainer,
      st.warningContainer,
      light ? 13.24 : 7.22,
      _text,
    ),
  ];
}

void main() {
  for (final (name, scheme, spec) in [
    ('light', AppColors.light, _lightSpec),
    ('dark', AppColors.dark, _darkSpec),
  ]) {
    group('$name ColorScheme', () {
      test(
        'every role is set to its palette value (no fallback, no fromSeed)',
        () {
          final roles = _roles(scheme);
          expect(roles.keys, unorderedEquals(spec.keys));
          for (final MapEntry(:key, :value) in spec.entries) {
            expect(
              roles[key]!.toARGB32(),
              value,
              reason:
                  '$name.$key is '
                  '0x${roles[key]!.toARGB32().toRadixString(16).toUpperCase()}',
            );
          }
        },
      );

      test('brightness is $name', () {
        expect(
          scheme.brightness,
          name == 'light' ? Brightness.light : Brightness.dark,
        );
      });
    });
  }

  test('fixed roles do not change with brightness', () {
    final light = _roles(AppColors.light);
    final dark = _roles(AppColors.dark);
    for (final key in light.keys.where((k) => k.contains('Fixed'))) {
      expect(dark[key], light[key], reason: key);
    }
  });

  test('brand anchors sit on their roles', () {
    expect(AppColors.light.primary, AppColors.ink);
    expect(AppColors.light.surface, AppColors.cream);
    expect(AppColors.dark.onSurface, AppColors.cream);
    expect(AppColors.dark.surfaceContainer, AppColors.ink);
    expect(AppColors.light.tertiaryContainer, AppColors.amber);
    expect(AppColors.dark.tertiaryContainer, AppColors.amber);
  });

  for (final (name, scheme, status) in [
    ('light', AppColors.light, StatusColors.light),
    ('dark', AppColors.dark, StatusColors.dark),
  ]) {
    group('$name contrast', () {
      for (final (pair, fg, bg, documented, min) in _pairs(
        scheme,
        status,
        light: name == 'light',
      )) {
        test(pair, () {
          final ratio = _contrast(fg, bg);
          expect(
            ratio,
            greaterThanOrEqualTo(min),
            reason: '$pair is ${ratio.toStringAsFixed(2)}:1, needs $min:1',
          );
          expect(
            ratio,
            closeTo(documented, 0.02),
            reason: 'the design system documents $documented:1 for $pair',
          );
        });
      }
    });
  }

  test('decorative-only pairs stay below 3:1 as documented', () {
    expect(
      _contrast(AppColors.light.outlineVariant, AppColors.light.surface),
      lessThan(_graphic),
    );
    // Amber on cream: never text (documented as 1.9:1, it computes 1.72:1).
    expect(_contrast(AppColors.amber, AppColors.cream), lessThan(_graphic));
  });
}
