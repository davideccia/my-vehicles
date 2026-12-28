import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/models/vehicle_service_type.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/service_types/views/service_icon_picker.dart';
import 'package:my_vehicles/ui/service_types/views/service_type_form.dart';
import 'package:my_vehicles/utils/result.dart';

import '../../core/widgets/dialog_test_app.dart';

const _existing = VehicleServiceType(
  id: 'st1',
  icon: 'build',
  label: 'Oil Change',
);

typedef _Launcher = ({Object? Function() result, bool Function() completed});

Future<_Launcher> _open(
  WidgetTester tester, {
  VehicleServiceType? serviceType,
  FormSubmitCallback<VehicleServiceType>? onSubmit,
  Locale locale = const Locale('en'),
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showServiceTypeForm(
      context,
      serviceType: serviceType,
      onSubmit: onSubmit,
    ),
    locale: locale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Finder _iconCell(String key) =>
    find.bySemanticsLabel('${key.replaceAll('_', ' ')} icon');

Future<void> _tapSubmit(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.widgetWithText(TextButton, label));
  await tester.tap(find.widgetWithText(TextButton, label));
  await tester.pumpAndSettle();
}

/// Whether the cell of [key] is built and lies fully inside the grid area.
bool _cellVisibleInGrid(WidgetTester tester, String key) {
  final cell = _iconCell(key);
  if (cell.evaluate().isEmpty) return false;
  final grid = tester.getRect(find.byType(GridView));
  final rect = tester.getRect(cell);
  return rect.top >= grid.top - 0.5 && rect.bottom <= grid.bottom + 0.5;
}

void main() {
  group('port of Kotlin VehicleServiceTypeFormDialogTest', () {
    testWidgets('add mode shows the add title', (tester) async {
      await _open(tester);
      expect(find.text('Add type'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Add'), findsOneWidget);
    });

    testWidgets('edit mode prefills the fields', (tester) async {
      await _open(tester, serviceType: _existing);
      expect(find.text('Edit type'), findsOneWidget);
      expect(find.text('Oil Change'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Save'), findsOneWidget);
    });

    testWidgets('valid submit returns the type', (tester) async {
      final launcher = await _open(tester);
      await tester.enterText(_field('Name'), 'Tire Change');
      await _tapSubmit(tester, 'Add');

      final type = launcher.result() as VehicleServiceType?;
      expect(type, isNotNull);
      expect(type!.label, 'Tire Change');
      expect(type.id, isEmpty);
      expect(type.icon, 'build');
    });

    testWidgets('Cancel dismisses with null', (tester) async {
      final launcher = await _open(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Add type'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  testWidgets('a blank name shows the error after submit and the label is '
      'saved trimmed', (tester) async {
    final launcher = await _open(tester);
    expect(find.text('Required field'), findsNothing);

    await tester.enterText(_field('Name'), '   ');
    await _tapSubmit(tester, 'Add');
    expect(find.text('Required field'), findsOneWidget);
    expect(launcher.completed(), isFalse);

    await tester.enterText(_field('Name'), '  Tagliando  ');
    await tester.pump();
    expect(find.text('Required field'), findsNothing);
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleServiceType).label, 'Tagliando');
  });

  testWidgets('the selected icon key is returned', (tester) async {
    final launcher = await _open(tester);
    await tester.enterText(_field('Name'), 'Battery');
    await tester.tap(_iconCell('battery_full'));
    await tester.pump();
    await _tapSubmit(tester, 'Add');
    expect((launcher.result()! as VehicleServiceType).icon, 'battery_full');
  });

  testWidgets('the selected icon is a checked radio, the others are not', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);
    expect(
      tester.getSemantics(_iconCell('build')),
      isSemantics(
        label: 'build icon',
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(_iconCell('tire_repair')),
      isSemantics(
        label: 'tire repair icon',
        isChecked: false,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        isButton: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(_iconCell('tire_repair'));
    await tester.pump();
    expect(
      tester.getSemantics(_iconCell('tire_repair')),
      isSemantics(isChecked: true),
    );
    expect(
      tester.getSemantics(_iconCell('build')),
      isSemantics(isChecked: false),
    );
    handle.dispose();
  });

  group('icon search', () {
    testWidgets('filters by key, ignoring case, and clears', (tester) async {
      await _open(tester);
      expect(find.byTooltip('Clear search'), findsNothing);

      await tester.enterText(_field('Search icons'), ' BATTERY ');
      await tester.pump();
      expect(_iconCell('battery_full'), findsOneWidget);
      expect(_iconCell('battery_charging_full'), findsOneWidget);
      expect(_iconCell('build'), findsNothing);
      expect(find.byType(ServiceIconPicker), findsOneWidget);

      // Keys match by substring, also inside a word.
      await tester.enterText(_field('Search icons'), 'car_');
      await tester.pump();
      for (final key in ['local_car_wash', 'car_repair', 'car_crash']) {
        expect(_iconCell(key), findsOneWidget, reason: key);
      }
      expect(_iconCell('directions_car'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(find.byTooltip('Clear search'), findsNothing);
      expect(_iconCell('build'), findsOneWidget);
    });

    testWidgets('no match shows the no-icons-found label', (tester) async {
      await _open(tester);
      await tester.enterText(_field('Search icons'), 'zzz');
      await tester.pump();
      expect(find.text('No icons found'), findsOneWidget);
      expect(find.byType(GridView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('in Italian the label is Nessuna icona trovata', (
      tester,
    ) async {
      await _open(tester, locale: const Locale('it'));
      await tester.enterText(_field('Cerca icona'), 'motore');
      await tester.pump();
      expect(find.text('Nessuna icona trovata'), findsOneWidget);
    });

    testWidgets('a filtered pick keeps the selection after clearing', (
      tester,
    ) async {
      final launcher = await _open(tester);
      await tester.enterText(_field('Name'), 'Wash');
      await tester.enterText(_field('Search icons'), 'wash');
      await tester.pump();
      await tester.tap(_iconCell('local_car_wash'));
      await tester.pump();
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      await _tapSubmit(tester, 'Add');
      expect((launcher.result()! as VehicleServiceType).icon, 'local_car_wash');
    });
  });

  group('scroll to selected', () {
    testWidgets('a new type shows the first row', (tester) async {
      await _open(tester);
      expect(_cellVisibleInGrid(tester, 'build'), isTrue);
    });

    testWidgets('editing a type whose icon is last scrolls it into view', (
      tester,
    ) async {
      await _open(tester, serviceType: _existing.copyWith(icon: 'refresh'));
      expect(_cellVisibleInGrid(tester, 'refresh'), isTrue);
      expect(_cellVisibleInGrid(tester, 'build'), isFalse);
    });

    testWidgets('also in the wide dialog', (tester) async {
      tester.view.physicalSize = const Size(1024, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _open(
        tester,
        serviceType: _existing.copyWith(icon: 'account_balance'),
      );
      expect(_cellVisibleInGrid(tester, 'account_balance'), isTrue);
    });
  });

  group('unknown stored icon key', () {
    testWidgets('is kept when only the name changes', (tester) async {
      final launcher = await _open(
        tester,
        serviceType: _existing.copyWith(icon: 'mdi-car-wrench'),
      );
      expect(tester.takeException(), isNull);
      await tester.enterText(_field('Name'), 'Oil');
      await _tapSubmit(tester, 'Save');
      final type = launcher.result()! as VehicleServiceType;
      expect(type.icon, 'mdi-car-wrench');
      expect(type.id, 'st1');
      expect(type.label, 'Oil');
    });

    testWidgets('highlights no cell and is replaced by a pick', (tester) async {
      final handle = tester.ensureSemantics();
      final launcher = await _open(
        tester,
        serviceType: _existing.copyWith(icon: 'mdi-car-wrench'),
      );
      expect(
        tester.getSemantics(_iconCell('build')),
        isSemantics(isChecked: false),
      );
      await tester.tap(_iconCell('handyman'));
      await tester.pump();
      await _tapSubmit(tester, 'Save');
      expect((launcher.result()! as VehicleServiceType).icon, 'handyman');
      handle.dispose();
    });
  });

  group('with onSubmit', () {
    testWidgets('a failure shows errorUnknown and keeps the form open', (
      tester,
    ) async {
      final launcher = await _open(
        tester,
        onSubmit: (_) async => Result.error(Exception('disk full')),
      );
      await tester.enterText(_field('Name'), 'Tagliando');
      await _tapSubmit(tester, 'Add');
      expect(find.text('Unknown error'), findsOneWidget);
      expect(launcher.completed(), isFalse);
    });

    testWidgets('Ok closes with the saved type', (tester) async {
      VehicleServiceType? saved;
      final launcher = await _open(
        tester,
        serviceType: _existing,
        onSubmit: (t) async {
          saved = t;
          return const Result.ok(null);
        },
      );
      await _tapSubmit(tester, 'Save');
      expect(saved, _existing);
      expect(launcher.result(), saved);
    });
  });

  group('layout', () {
    void setSize(WidgetTester tester, double width, {double height = 800}) {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    int columns(WidgetTester tester) {
      final grid = tester.widget<GridView>(find.byType(GridView));
      return (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount;
    }

    testWidgets('compact phone: full screen, no overflow, Italian', (
      tester,
    ) async {
      setSize(tester, 360, height: 640);
      await _open(tester, locale: const Locale('it'));
      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Aggiungi tipologia'), findsOneWidget);
      expect(columns(tester), 6);
      final cell = tester.getSize(find.bySemanticsLabel('Icona build'));
      expect(cell.width, greaterThanOrEqualTo(48));
      expect(cell.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide: dialog with more columns, no overflow', (tester) async {
      setSize(tester, 1024);
      await _open(tester, serviceType: _existing, locale: const Locale('it'));
      expect(find.byType(AppBar), findsNothing);
      expect(find.widgetWithText(TextButton, 'Salva'), findsOneWidget);
      expect(columns(tester), 9);
      expect(tester.takeException(), isNull);
    });

    testWidgets('large text (2x) on a phone does not overflow', (tester) async {
      setSize(tester, 360, height: 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, locale: const Locale('it'));
      await tester.enterText(_field('Cerca icona'), 'zzz');
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
