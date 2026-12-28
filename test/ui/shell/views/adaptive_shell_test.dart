import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/app_icons.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:my_vehicles/ui/core/widgets/brand_mark.dart';
import 'package:my_vehicles/ui/core/widgets/primary_action.dart';
import 'package:my_vehicles/ui/shell/views/adaptive_shell.dart';

const _labels = [
  'Veicoli',
  'Rifornimenti',
  'Manutenzioni',
  'Report',
  'Impostazioni',
];

/// Sets the window to [width] x 800 logical pixels.
void _setWidth(WidgetTester tester, double width) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 800);
  addTearDown(tester.view.reset);
}

/// A tab root with a counter (to check state is kept) and a primary action
/// that records its presses in [pressed].
class _TabPage extends StatefulWidget {
  const _TabPage({required this.index, required this.pressed});

  final int index;
  final List<String> pressed;

  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<_TabPage> {
  var _count = 0;
  var _visible = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: PrimaryActionFab(
      icon: AppIcons.add,
      label: 'add ${widget.index}',
      onPressed: () => widget.pressed.add('add ${widget.index}'),
      visible: _visible,
    ),
    body: Column(
      children: [
        Text('page ${widget.index} count $_count'),
        TextButton(
          onPressed: () => setState(() => _count++),
          child: Text('increment ${widget.index}'),
        ),
        TextButton(
          onPressed: () => setState(() => _visible = !_visible),
          child: Text('toggle ${widget.index}'),
        ),
        TextButton(
          onPressed: () => context.go('/tab${widget.index}/sub'),
          child: Text('open sub ${widget.index}'),
        ),
        TextButton(
          onPressed: () => ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('snack ${widget.index}'))),
          child: Text('snack ${widget.index}'),
        ),
      ],
    ),
  );
}

class _SubPage extends StatelessWidget {
  const _SubPage({required this.index, required this.pressed});

  final int index;
  final List<String> pressed;

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: PrimaryActionFab(
      icon: AppIcons.add,
      label: 'add sub $index',
      onPressed: () => pressed.add('add sub $index'),
    ),
    body: Column(
      children: [
        Text('sub $index'),
        TextButton(onPressed: context.pop, child: const Text('back')),
      ],
    ),
  );
}

/// Pumps an app whose router mirrors `buildRouter()`'s shell with test
/// pages; returns the list the primary actions record their presses in.
Future<List<String>> _pumpShell(WidgetTester tester) async {
  final pressed = <String>[];
  final router = GoRouter(
    initialLocation: '/tab0',
    routes: [
      StatefulShellRoute(
        builder: (context, state, navigationShell) => navigationShell,
        navigatorContainerBuilder: (context, navigationShell, children) =>
            AdaptiveShell(navigationShell: navigationShell, children: children),
        branches: [
          for (var i = 0; i < _labels.length; i++)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/tab$i',
                  builder: (_, _) => _TabPage(index: i, pressed: pressed),
                  routes: [
                    GoRoute(
                      path: 'sub',
                      builder: (_, _) => _SubPage(index: i, pressed: pressed),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: AppTheme.light(),
      locale: const Locale('it'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
  return pressed;
}

Finder _inBar(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _inRail(Finder finder) =>
    find.descendant(of: find.byType(NavigationRail), matching: finder);

void main() {
  group('compact (400dp)', () {
    testWidgets('shows a NavigationBar with the 5 destinations in order', (
      tester,
    ) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      final labels = tester
          .widgetList<NavigationDestination>(find.byType(NavigationDestination))
          .map((d) => d.label)
          .toList();
      expect(labels, _labels);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
    });

    testWidgets('tapping a destination switches branch', (tester) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);
      expect(find.text('page 0 count 0'), findsOneWidget);

      await tester.tap(_inBar('Rifornimenti'));
      await tester.pumpAndSettle();

      expect(find.text('page 1 count 0'), findsOneWidget);
      expect(find.text('page 0 count 0'), findsNothing);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1);
    });

    testWidgets('a tab keeps its state when coming back to it', (tester) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);

      await tester.tap(find.text('increment 0'));
      await tester.tap(find.text('increment 0'));
      await tester.pump();
      expect(find.text('page 0 count 2'), findsOneWidget);

      await tester.tap(_inBar('Report'));
      await tester.pumpAndSettle();
      await tester.tap(_inBar('Veicoli'));
      await tester.pumpAndSettle();

      expect(find.text('page 0 count 2'), findsOneWidget);
    });

    testWidgets('a sub-route keeps the bar and back returns to the tab', (
      tester,
    ) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);
      await tester.tap(_inBar('Manutenzioni'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open sub 2'));
      await tester.pumpAndSettle();
      expect(find.text('sub 2'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.tap(find.text('back'));
      await tester.pumpAndSettle();
      expect(find.text('page 2 count 0'), findsOneWidget);
    });

    testWidgets('tapping the current tab returns to its initial location', (
      tester,
    ) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);
      await tester.tap(_inBar('Manutenzioni'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open sub 2'));
      await tester.pumpAndSettle();

      // Another tab and back: the sub-route is still there.
      await tester.tap(_inBar('Veicoli'));
      await tester.pumpAndSettle();
      await tester.tap(_inBar('Manutenzioni'));
      await tester.pumpAndSettle();
      expect(find.text('sub 2'), findsOneWidget);

      // The current tab again: back to its root.
      await tester.tap(_inBar('Manutenzioni'));
      await tester.pumpAndSettle();
      expect(find.text('sub 2'), findsNothing);
      expect(find.text('page 2 count 0'), findsOneWidget);
    });

    testWidgets('each screen shows its own floating FAB', (tester) async {
      _setWidth(tester, 400);
      final pressed = await _pumpShell(tester);

      expect(find.byType(FloatingActionButton), findsOneWidget);
      await tester.tap(find.byTooltip('add 0'));
      expect(pressed, ['add 0']);

      await tester.tap(find.text('toggle 0'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets(
      'a screen\'s snackbar floats in its Scaffold, clear of its FAB',
      (tester) async {
        _setWidth(tester, 400);
        await _pumpShell(tester);
        final fab = find.byType(FloatingActionButton);

        await tester.tap(find.widgetWithText(TextButton, 'snack 0'));
        await tester.pumpAndSettle();

        final snackBar = find.byType(SnackBar);
        expect(snackBar, findsOneWidget);
        // Inside the tab page's Scaffold, not the shell's.
        expect(
          find.ancestor(of: snackBar, matching: find.byType(_TabPage)),
          findsOneWidget,
        );
        // The Scaffold keeps them apart (the floating snackbar sits above
        // the FAB); in the shell's Scaffold it would cover the FAB.
        expect(tester.getRect(fab).overlaps(tester.getRect(snackBar)), isFalse);
        // Above the navigation bar.
        expect(
          tester.getBottomLeft(snackBar).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(NavigationBar)).dy),
        );
      },
    );
  });

  group('medium (800dp)', () {
    testWidgets('shows a NavigationRail with labels and the brand symbol', (
      tester,
    ) async {
      _setWidth(tester, 800);
      await _pumpShell(tester);

      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isFalse);
      expect(rail.labelType, NavigationRailLabelType.all);
      expect(
        rail.destinations.map((d) => (d.label as Text).data).toList(),
        _labels,
      );
      expect(_inRail(find.byType(BrandSymbol)), findsOneWidget);
      expect(find.byType(BrandLockup), findsNothing);
    });

    testWidgets('tapping a rail destination switches branch', (tester) async {
      _setWidth(tester, 800);
      await _pumpShell(tester);

      await tester.tap(_inRail(find.text('Impostazioni')));
      await tester.pumpAndSettle();

      expect(find.text('page 4 count 0'), findsOneWidget);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 4);
    });

    testWidgets('the current tab\'s action sits in the rail', (tester) async {
      _setWidth(tester, 800);
      final pressed = await _pumpShell(tester);

      // One FAB only, in the rail header.
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(_inRail(find.byTooltip('add 0')), findsOneWidget);
      await tester.tap(find.byTooltip('add 0'));
      expect(pressed, ['add 0']);

      await tester.tap(_inRail(find.text('Rifornimenti')));
      await tester.pumpAndSettle();
      expect(_inRail(find.byTooltip('add 1')), findsOneWidget);
      expect(find.byTooltip('add 0'), findsNothing);

      await tester.tap(find.text('toggle 1'));
      await tester.pumpAndSettle();
      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('a sub-route\'s action replaces the tab\'s until popped', (
      tester,
    ) async {
      _setWidth(tester, 800);
      final pressed = await _pumpShell(tester);
      await tester.tap(_inRail(find.text('Manutenzioni')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('open sub 2'));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(_inRail(find.byTooltip('add sub 2')), findsOneWidget);
      await tester.tap(find.byTooltip('add sub 2'));
      expect(pressed, ['add sub 2']);

      await tester.tap(find.text('back'));
      await tester.pumpAndSettle();
      expect(_inRail(find.byTooltip('add 2')), findsOneWidget);
    });

    testWidgets('switching bar <-> rail keeps the tab state', (tester) async {
      _setWidth(tester, 400);
      await _pumpShell(tester);
      await tester.tap(find.text('increment 0'));
      await tester.pump();

      tester.view.physicalSize = const Size(800, 800);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('page 0 count 1'), findsOneWidget);
    });
  });

  testWidgets('large (1300dp) shows the extended rail with the lockup', (
    tester,
  ) async {
    _setWidth(tester, 1300);
    final pressed = await _pumpShell(tester);

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(_inRail(find.byType(BrandLockup)), findsOneWidget);
    expect(find.byType(BrandSymbol), findsNothing);
    // The extended FAB shows the action label.
    expect(_inRail(find.text('add 0')), findsOneWidget);
    await tester.tap(_inRail(find.text('add 0')));
    expect(pressed, ['add 0']);
  });

  testWidgets('outside the shell PrimaryActionFab floats at any width', (
    tester,
  ) async {
    _setWidth(tester, 1300);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: 'add',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('add'), findsOneWidget);
  });
}
