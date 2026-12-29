import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/themes/typography.dart';
import 'package:my_vehicles/ui/reports/views/widgets/report_figures.dart';

import '../../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('HeroFigure is 36dp 600 with proportional figures', (
    tester,
  ) async {
    await pumpInApp(tester, const HeroFigure('€6.819,92'));
    final style = tester.widget<Text>(find.text('€6.819,92')).style!;
    expect(style.fontSize, 36);
    expect(style.fontWeight, AppTypography.figure);
    expect(style.fontFeatures, isEmpty);
  });

  testWidgets('KeyFigure is 24dp 600 tabular', (tester) async {
    await pumpInApp(tester, const KeyFigure('11.237 km'));
    final style = tester.widget<Text>(find.text('11.237 km')).style!;
    expect(style.fontSize, 24);
    expect(style.fontWeight, AppTypography.figure);
    expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('StatTile shows label, value and caption', (tester) async {
    await pumpInApp(
      tester,
      const StatTile(
        label: 'Per rifornimento',
        value: Text('42,00 L'),
        caption: '€74,00',
      ),
    );
    expect(find.text('Per rifornimento'), findsOneWidget);
    expect(find.text('42,00 L'), findsOneWidget);
    expect(find.text('€74,00'), findsOneWidget);
  });

  testWidgets('StatTileGrid lays tiles in rows of equal height', (
    tester,
  ) async {
    await pumpInApp(
      tester,
      const StatTileGrid(
        tiles: [
          StatTile(label: 'A', value: KeyFigure('1')),
          StatTile(label: 'B', value: KeyFigure('2'), caption: 'x'),
          StatTile(label: 'C', value: KeyFigure('3')),
        ],
      ),
    );
    final a = tester.getRect(find.widgetWithText(StatTile, 'A'));
    final b = tester.getRect(find.widgetWithText(StatTile, 'B'));
    final c = tester.getRect(find.widgetWithText(StatTile, 'C'));
    expect(a.top, b.top);
    expect(a.height, b.height);
    expect(a.width, closeTo(b.width, 0.01));
    expect(c.top, greaterThan(a.bottom));
    expect(c.left, a.left);
  });

  testWidgets('StatTileGrid survives text scale 2', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpInApp(
      tester,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: const StatTileGrid(
            tiles: [
              StatTile(
                label: 'Carburante + manutenzioni',
                value: KeyFigure('€0,112/km'),
              ),
              StatTile(label: 'Solo carburante', value: KeyFigure('€0,086/km')),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
