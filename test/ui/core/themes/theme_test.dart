import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/chart_colors.dart';
import 'package:my_vehicles/ui/core/themes/colors.dart';
import 'package:my_vehicles/ui/core/themes/dimens.dart';
import 'package:my_vehicles/ui/core/themes/status_colors.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';

void main() {
  for (final (name, build, scheme, status, chart) in [
    (
      'light',
      AppTheme.light,
      AppColors.light,
      StatusColors.light,
      ChartColors.light,
    ),
    (
      'dark',
      AppTheme.dark,
      AppColors.dark,
      StatusColors.dark,
      ChartColors.dark,
    ),
  ]) {
    group('AppTheme.$name', () {
      final theme = build();

      test('uses the brand scheme and status colours', () {
        expect(theme.useMaterial3, isTrue);
        expect(theme.colorScheme, scheme);
        expect(theme.brightness, scheme.brightness);
        expect(theme.extension<StatusColors>(), status);
        expect(theme.extension<ChartColors>(), chart);
        expect(theme.scaffoldBackgroundColor, scheme.surface);
      });

      test(
        'is built once (stable identity, no theme animation on rebuild)',
        () {
          expect(identical(build(), theme), isTrue);
        },
      );

      test('component themes follow the design system', () {
        expect(theme.cardTheme.color, scheme.surfaceContainerLow);
        expect(theme.cardTheme.elevation, 0);
        expect(
          theme.cardTheme.shape,
          RoundedRectangleBorder(
            borderRadius: AppRadius.lgAll,
            side: BorderSide(color: scheme.outlineVariant),
          ),
        );
        expect(
          theme.navigationBarTheme.indicatorColor,
          scheme.tertiaryContainer,
        );
        expect(
          theme.navigationBarTheme.iconTheme!.resolve({
            WidgetState.selected,
          })!.fill,
          1,
        );
        expect(
          theme.floatingActionButtonTheme.backgroundColor,
          scheme.tertiaryContainer,
        );
        expect(
          theme.floatingActionButtonTheme.foregroundColor,
          scheme.onTertiaryContainer,
        );
        expect(
          theme.filledButtonTheme.style!.minimumSize!.resolve({})!.height,
          48,
        );
        expect(
          theme.filledButtonTheme.style!.shape!.resolve({}),
          isA<StadiumBorder>(),
        );
        final border = theme.inputDecorationTheme.border! as OutlineInputBorder;
        expect(border.borderRadius, AppRadius.mdAll);
        expect(theme.dialogTheme.backgroundColor, scheme.surfaceContainerHigh);
        expect(
          theme.dialogTheme.shape,
          const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        );
        expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
        expect(theme.snackBarTheme.backgroundColor, scheme.inverseSurface);
        expect(theme.snackBarTheme.actionTextColor, scheme.inversePrimary);
        expect(theme.dividerTheme.color, scheme.outlineVariant);
        expect(
          theme.progressIndicatorTheme.linearTrackColor,
          scheme.surfaceContainerHighest,
        );
        expect(theme.appBarTheme.scrolledUnderElevation, 0);
        expect(
          theme.appBarTheme.backgroundColor,
          isA<WidgetStateColor>().having(
            (c) => c.resolve({WidgetState.scrolledUnder}),
            'scrolled under',
            scheme.surfaceContainer,
          ),
        );
      });

      test('system bars are transparent with contrasting icons', () {
        final style = AppTheme.systemOverlayStyle(scheme.brightness);
        expect(style.statusBarColor, const Color(0x00000000));
        expect(style.systemNavigationBarColor, const Color(0x00000000));
        expect(
          style.statusBarIconBrightness,
          name == 'light' ? Brightness.dark : Brightness.light,
        );
        expect(theme.appBarTheme.systemOverlayStyle, style);
      });

      testWidgets('builds an app with common components', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              appBar: AppBar(title: const Text('Veicoli')),
              floatingActionButton: FloatingActionButton(
                onPressed: () {},
                child: const Icon(Icons.add),
              ),
              bottomNavigationBar: NavigationBar(
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.directions_car),
                    label: 'Veicoli',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.settings),
                    label: 'Opzioni',
                  ),
                ],
              ),
              body: ListView(
                children: [
                  const Card(child: ListTile(title: Text('Fiat Panda'))),
                  FilledButton(onPressed: () {}, child: const Text('Salva')),
                  const TextField(
                    decoration: InputDecoration(labelText: 'Targa'),
                  ),
                  FilterChip(
                    label: const Text('Tutti'),
                    selected: true,
                    onSelected: (_) {},
                  ),
                  const LinearProgressIndicator(value: 0.5),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        final context = tester.element(find.byType(ListView));
        expect(Theme.of(context).colorScheme, scheme);
        expect(StatusColors.of(context), status);
        expect(ChartColors.of(context), chart);
        expect(
          tester.getSize(find.byType(FilledButton)).height,
          greaterThanOrEqualTo(48),
        );
      });
    });
  }

  test('StatusColors.lerp interpolates every field', () {
    const a = StatusColors.light;
    const b = StatusColors.dark;
    expect(a.lerp(b, 0), a);
    expect(a.lerp(b, 1), b);
    expect(a.lerp(null, 0.5), a);
    expect(a.copyWith(ok: b.ok).ok, b.ok);
  });

  test('ChartColors.lerp and copyWith cover every field', () {
    final a = ChartColors.light;
    final b = ChartColors.dark;
    expect(a.lerp(b, 0), a);
    expect(a.lerp(b, 1), b);
    expect(a.lerp(null, 0.5), a);
    expect(a.lerp(b, 0.5), isNot(anyOf(a, b)));
    expect(
      a.copyWith(
        series1: b.series1,
        series2: b.series2,
        grid: b.grid,
        axis: b.axis,
        reference: b.reference,
      ),
      b,
    );
    expect(a.copyWith(), a);
    expect(a.series, [a.series1, a.series2]);
  });

  test('ChartColors match the approved palette', () {
    expect(ChartColors.light.series1, const Color(0xFF2F6FA8));
    expect(ChartColors.light.series2, const Color(0xFFC4622D));
    expect(ChartColors.dark.series1, const Color(0xFF5D9BD6));
    expect(ChartColors.dark.series2, const Color(0xFFE07A45));
    expect(ChartColors.light.grid, AppColors.light.outlineVariant);
    expect(ChartColors.dark.axis, AppColors.dark.outline);
    expect(ChartColors.dark.reference, AppColors.dark.onSurfaceVariant);
  });

  testWidgets('ChartColors.of falls back by brightness', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Theme(
        data: ThemeData(brightness: Brightness.dark),
        child: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(ChartColors.of(context), ChartColors.dark);
  });

  test('motion tokens', () {
    expect(AppMotion.mediumExit < AppMotion.medium, isTrue);
    expect(AppSpacing.fabClearance, 96);
  });

  test('desktop page transitions fade instead of zoom', () {
    final builders = AppTheme.light().pageTransitionsTheme.builders;
    expect(
      builders[TargetPlatform.windows],
      isA<FadeForwardsPageTransitionsBuilder>(),
    );
    expect(
      builders[TargetPlatform.android],
      isA<PredictiveBackPageTransitionsBuilder>(),
    );
    expect(builders[TargetPlatform.iOS], isNotNull);
  });
}
