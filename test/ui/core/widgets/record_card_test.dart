import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/record_card.dart';

import 'widget_test_app.dart';

void main() {
  late List<String> calls;

  setUp(() => calls = []);

  Widget card({Color? borderColor, List<Widget> children = const []}) =>
      RecordCard(
        leading: const SizedBox.square(dimension: 40),
        title: const Text('Fiat Panda'),
        subtitle: const Text('21/12/2026 · 48.210 km'),
        figure: '€58,02',
        secondaryFigure: '32,40 L',
        editLabel: 'Modifica rifornimento',
        onEdit: () => calls.add('edit'),
        onDelete: () => calls.add('delete'),
        borderColor: borderColor,
        children: children,
      );

  testWidgets('shows title, subtitle, figures and extra rows', (tester) async {
    await pumpInApp(tester, card(children: const [Text('Esselunga')]));

    for (final text in [
      'Fiat Panda',
      '21/12/2026 · 48.210 km',
      '€58,02',
      '32,40 L',
      'Esselunga',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('tapping the card edits', (tester) async {
    await pumpInApp(tester, card());

    await tester.tap(find.text('Fiat Panda'));
    expect(calls, ['edit']);
  });

  testWidgets('the more menu offers Modifica and Elimina', (tester) async {
    await pumpInApp(tester, card());

    await tester.tap(find.byTooltip('Altre azioni'));
    await tester.pumpAndSettle();
    expect(find.text('Modifica'), findsOneWidget);
    await tester.tap(find.text('Elimina'));
    await tester.pumpAndSettle();
    expect(calls, ['delete']);
    expect(find.text('Elimina'), findsNothing);

    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifica'));
    await tester.pumpAndSettle();
    expect(calls, ['delete', 'edit']);
  });

  testWidgets('Elimina is drawn in the error colour', (tester) async {
    await pumpInApp(tester, card());
    await tester.tap(find.byIcon(AppIcons.more));
    await tester.pumpAndSettle();

    final error = AppTheme.light().colorScheme.error;
    expect(tester.widget<Text>(find.text('Elimina')).style?.color, error);
    expect(tester.widget<Icon>(find.byIcon(AppIcons.delete)).color, error);
  });

  testWidgets('the card is a button named by editLabel', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(tester, card());

    expect(
      find.bySemanticsLabel(RegExp('^Modifica rifornimento')),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Modifica rif'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('borderColor replaces the outline', (tester) async {
    final error = AppTheme.light().colorScheme.error;
    await pumpInApp(tester, card(borderColor: error));

    final shape =
        tester.widget<Card>(find.byType(Card)).shape! as RoundedRectangleBorder;
    expect(shape.side.color, error);
  });

  testWidgets('menu button is a 48dp target', (tester) async {
    await pumpInApp(tester, card());
    final size = tester.getSize(find.byType(IconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('no overflow on a 320dp phone at 2x text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpInApp(
      tester,
      RecordCard(
        leading: const SizedBox.square(dimension: 40),
        title: const Text('Fiat Panda'),
        subtitle: const Text('21/12/2026 · 48.210 km'),
        figure: '€12345,67',
        secondaryFigure: '132,40 L',
        editLabel: 'Modifica rifornimento',
        onEdit: () {},
        onDelete: () {},
      ),
    );

    expect(tester.takeException(), isNull);
    // The figures move under the title, which keeps the header width.
    final title = tester.getRect(find.text('Fiat Panda'));
    expect(tester.getRect(find.text('€12345,67')).top, greaterThan(title.top));
    expect(
      tester.getRect(find.text('€12345,67')).left,
      moreOrLessEquals(title.left),
    );
    expect(title.width, greaterThan(0));
  });

  testWidgets('at 1x the figures sit beside the title, at most 40% wide', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpInApp(tester, card());

    expect(tester.takeException(), isNull);
    final header = tester.getSize(find.byType(LayoutBuilder).first).width;
    for (final figure in tester.widgetList(find.byType(FittedBox))) {
      expect(
        tester.getSize(find.byWidget(figure)).width,
        lessThanOrEqualTo(header * RecordCard.maxFigureFraction),
      );
    }
    final title = tester.getRect(find.text('Fiat Panda'));
    expect(tester.getRect(find.text('€58,02')).left, greaterThan(title.right));
  });

  testWidgets('menu items announce what they edit and delete', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpInApp(
      tester,
      RecordCard(
        title: const Text('Fiat Panda'),
        editLabel: 'Modifica rifornimento',
        deleteLabel: 'Elimina rifornimento',
        onEdit: () {},
        onDelete: () {},
      ),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Elimina rifornimento'), findsOneWidget);
    expect(find.text('Elimina'), findsOneWidget);
    handle.dispose();
  });
}
