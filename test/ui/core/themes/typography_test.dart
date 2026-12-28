import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/themes/typography.dart';

Map<String, TextStyle?> _styles(TextTheme t) => {
  'displayLarge': t.displayLarge,
  'displayMedium': t.displayMedium,
  'displaySmall': t.displaySmall,
  'headlineLarge': t.headlineLarge,
  'headlineMedium': t.headlineMedium,
  'headlineSmall': t.headlineSmall,
  'titleLarge': t.titleLarge,
  'titleMedium': t.titleMedium,
  'titleSmall': t.titleSmall,
  'bodyLarge': t.bodyLarge,
  'bodyMedium': t.bodyMedium,
  'bodySmall': t.bodySmall,
  'labelLarge': t.labelLarge,
  'labelMedium': t.labelMedium,
  'labelSmall': t.labelSmall,
};

/// `docs/07-design-system.md` §3.2: size, line height, tracking.
const _scale = {
  'displayLarge': (57.0, 64.0, -0.5),
  'displayMedium': (45.0, 52.0, -0.25),
  'displaySmall': (36.0, 44.0, 0.0),
  'headlineLarge': (32.0, 40.0, 0.0),
  'headlineMedium': (28.0, 36.0, 0.0),
  'headlineSmall': (24.0, 32.0, 0.0),
  'titleLarge': (22.0, 28.0, 0.0),
  'titleMedium': (16.0, 24.0, 0.1),
  'titleSmall': (14.0, 20.0, 0.1),
  'bodyLarge': (16.0, 24.0, 0.1),
  'bodyMedium': (14.0, 20.0, 0.15),
  'bodySmall': (13.0, 18.0, 0.2),
  'labelLarge': (14.0, 20.0, 0.1),
  'labelMedium': (12.0, 16.0, 0.4),
  'labelSmall': (11.0, 16.0, 0.5),
};

bool _hasTnum(TextStyle s) =>
    s.fontFeatures?.any((f) => f.feature == 'tnum' && f.value == 1) ?? false;

double? _wght(TextStyle s) =>
    s.fontVariations?.where((v) => v.axis == 'wght').singleOrNull?.value;

void main() {
  group('M3 text theme', () {
    for (final (name, theme) in [
      ('tokens', AppTypography.textTheme),
      ('AppTheme.light', AppTheme.light().textTheme),
      ('AppTheme.dark', AppTheme.dark().textTheme),
    ]) {
      test('$name: every role is SpaceGrotesk 500 on the §3.2 scale', () {
        for (final MapEntry(:key, :value) in _styles(theme).entries) {
          final style = value!;
          final (size, line, tracking) = _scale[key]!;
          expect(style.fontFamily, 'SpaceGrotesk', reason: key);
          expect(style.fontWeight, FontWeight.w500, reason: key);
          expect(_wght(style), 500, reason: '$key wght axis');
          expect(style.fontSize, size, reason: key);
          expect(style.height! * size, closeTo(line, 1e-9), reason: key);
          expect(style.letterSpacing, tracking, reason: key);
          expect(
            _hasTnum(style),
            isFalse,
            reason: '$key: tnum only on figures',
          );
        }
      });
    }

    test('navigation label is 11/16, tracking 0, weight 500', () {
      final s = AppTypography.navigationLabel;
      expect(s.fontFamily, 'SpaceGrotesk');
      expect(s.fontWeight, FontWeight.w500);
      expect(s.fontSize, 11);
      expect(s.height! * 11, 16);
      expect(s.letterSpacing, 0);
    });
  });

  group('figure styles', () {
    final figures = {
      'figureLarge': (AppTextStyles.figureLarge, 36.0),
      'figureMedium': (AppTextStyles.figureMedium, 16.0),
      'figureSmall': (AppTextStyles.figureSmall, 14.0),
    };

    test('are SpaceGrotesk 600 with tabular figures', () {
      for (final MapEntry(:key, value: (style, size)) in figures.entries) {
        expect(style.fontFamily, 'SpaceGrotesk', reason: key);
        expect(style.fontWeight, FontWeight.w600, reason: key);
        expect(_wght(style), 600, reason: '$key wght axis');
        expect(style.fontSize, size, reason: key);
        expect(_hasTnum(style), isTrue, reason: '$key needs tnum');
        expect(style.color, isNull, reason: '$key inherits its colour');
      }
    });

    test('tabular() adds tnum and keeps the weight', () {
      final base = AppTypography.textTheme.labelMedium!;
      final tab = AppTextStyles.tabular(base);
      expect(_hasTnum(tab), isTrue);
      expect(tab.fontWeight, FontWeight.w500);
      expect(tab.fontSize, base.fontSize);
    });
  });
}
