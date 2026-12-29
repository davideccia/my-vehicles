// Accessibility and polish checks on the whole app: the
// real router, providers and screens over an in-memory database filled with
// the demo data set, visited tab by tab in light and dark, at 2x text, right
// to left and behind edge-to-edge system bars.
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/config/dependencies.dart';
import 'package:my_vehicles/data/services/database/app_database.dart';
import 'package:my_vehicles/data/services/database/seeder.dart';
import 'package:my_vehicles/data/services/notifications/notification_service.dart';
import 'package:my_vehicles/routing/router.dart';
import 'package:my_vehicles/routing/routes.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/themes/theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Every top-level location of the app.
const _locations = [
  Routes.vehicles,
  Routes.refuels,
  Routes.services,
  Routes.serviceTypes,
  Routes.serviceReminders,
  Routes.settings,
];

/// Pumps the app on the demo data in Italian, on a [size] window with
/// [theme], [textScale], [direction] and system-bar [insets], and returns
/// its router.
Future<GoRouter> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(400, 800),
  ThemeMode theme = ThemeMode.light,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  EdgeInsets insets = EdgeInsets.zero,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = FakeViewPadding(
      left: insets.left,
      top: insets.top,
      right: insets.right,
      bottom: insets.bottom,
    )
    ..viewPadding = FakeViewPadding(
      left: insets.left,
      top: insets.top,
      right: insets.right,
      bottom: insets.bottom,
    );
  addTearDown(tester.view.reset);
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final database = AppDatabase(NativeDatabase.memory());
  await seedDatabase(database, now: DateTime(2026, 6, 15), random: Random(1));
  final router = buildRouter();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: providersLocal(
        database: database,
        preferences: SharedPreferencesAsync(),
        notificationService: const NoopNotificationService(),
      ),
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('it'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(textDirection: direction, child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  return router;
}

Future<void> _go(WidgetTester tester, GoRouter router, String location) async {
  router.go(location);
  await tester.pumpAndSettle();
}

/// Runs the tap-target, label and contrast guidelines on what is on screen.
Future<void> _expectGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// The visible texts that leave the [window] minus [insets]: horizontally
/// anywhere, at the top while not scrolled, and (with [bottom]) at the
/// bottom, which only matters once a list is scrolled to its end.
List<String> _textsUnderSystemBars(
  WidgetTester tester,
  Size window,
  EdgeInsets insets, {
  bool bottom = false,
}) {
  final safe = insets.deflateRect(Offset.zero & window);
  final texts = bottom
      ? find.descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Text),
        )
      : find.byType(Text);
  bool outside(Rect rect) =>
      rect.left < safe.left - 0.5 ||
      rect.right > safe.right + 0.5 ||
      rect.top < safe.top - 0.5 ||
      (bottom && rect.bottom > safe.bottom + 0.5);
  return [
    for (final element in texts.hitTestable().evaluate())
      if (outside(tester.getRect(_byElement(element))))
        (element.widget as Text).data ?? '${element.widget}',
  ];
}

Finder _byElement(Element element) =>
    find.byElementPredicate((candidate) => candidate == element);

Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.fling(
    find.byType(CustomScrollView).first,
    const Offset(0, -3000),
    3000,
  );
  await tester.pumpAndSettle();
}

/// Whether a semantics node labelled [label] is a heading.
bool _isHeading(WidgetTester tester, String label) => find
    .bySemanticsLabel(label)
    .evaluate()
    .map((element) => tester.getSemantics(_byElement(element)))
    .any((node) => node.getSemanticsData().flagsCollection.isHeader);

void main() {
  testWidgets('screen titles, section titles and form titles are headings', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final router = await _pumpApp(tester);
    for (final (location, headings) in [
      (Routes.vehicles, ['Veicoli']),
      (Routes.refuels, ['Rifornimenti']),
      (Routes.services, ['Manutenzioni']),
      (Routes.serviceTypes, ['Tipologie']),
      (Routes.serviceReminders, ['Promemoria']),
      (Routes.settings, ['Impostazioni', 'Lingua', 'Tema', 'Backup']),
    ]) {
      await _go(tester, router, location);
      for (final heading in headings) {
        expect(_isHeading(tester, heading), isTrue, reason: heading);
      }
    }
    await _go(tester, router, Routes.refuels);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(_isHeading(tester, 'Aggiungi rifornimento'), isTrue);
    handle.dispose();
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    group('${theme.name} theme', () {
      for (final location in _locations) {
        testWidgets('$location meets the a11y guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          final router = await _pumpApp(tester, theme: theme);
          await _go(tester, router, location);
          await _expectGuidelines(tester);
          handle.dispose();
        });
      }

      for (final (location, form) in [
        (Routes.vehicles, 'vehicle'),
        (Routes.refuels, 'refuel'),
        (Routes.services, 'service'),
        (Routes.serviceTypes, 'service type'),
        (Routes.serviceReminders, 'reminder'),
      ]) {
        testWidgets('the $form form meets the a11y guidelines', (tester) async {
          final handle = tester.ensureSemantics();
          final router = await _pumpApp(tester, theme: theme);
          await _go(tester, router, location);
          await tester.tap(find.byType(FloatingActionButton));
          await tester.pumpAndSettle();
          await _expectGuidelines(tester);
          handle.dispose();
        });
      }

      testWidgets('the card menu and the delete dialog meet the a11y '
          'guidelines', (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(tester, theme: theme);
        await tester.tap(find.byTooltip('Altre azioni').first);
        await tester.pumpAndSettle();
        await _expectGuidelines(tester);
        await tester.tap(find.text('Elimina'));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        await _expectGuidelines(tester);
        handle.dispose();
      });
    });
  }

  group('large text (2x)', () {
    for (final size in [const Size(360, 740), const Size(900, 700)]) {
      for (final location in _locations) {
        testWidgets('$location at ${size.width}dp does not overflow', (
          tester,
        ) async {
          final router = await _pumpApp(tester, size: size, textScale: 2);
          await _go(tester, router, location);
          expect(tester.takeException(), isNull);
          await _scrollToEnd(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('right to left', () {
    for (final size in [const Size(400, 800), const Size(1300, 800)]) {
      for (final location in _locations) {
        testWidgets('$location at ${size.width}dp lays out', (tester) async {
          final router = await _pumpApp(
            tester,
            size: size,
            direction: TextDirection.rtl,
          );
          await _go(tester, router, location);
          expect(tester.takeException(), isNull);
          final fab = find.byType(FloatingActionButton);
          if (fab.evaluate().isNotEmpty) {
            await tester.tap(fab.first);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  });

  group('edge to edge', () {
    for (final (size, insets) in [
      (const Size(400, 800), const EdgeInsets.only(top: 24, bottom: 48)),
      (
        const Size(900, 420),
        const EdgeInsets.only(left: 48, top: 24, right: 48, bottom: 24),
      ),
    ]) {
      for (final location in _locations) {
        testWidgets('$location at ${size.width}dp keeps text off the system '
            'bars', (tester) async {
          final router = await _pumpApp(tester, size: size, insets: insets);
          await _go(tester, router, location);
          expect(_textsUnderSystemBars(tester, size, insets), isEmpty);
          await _scrollToEnd(tester);
          expect(
            _textsUnderSystemBars(tester, size, insets, bottom: true),
            isEmpty,
          );
        });
      }
    }
  });
}
