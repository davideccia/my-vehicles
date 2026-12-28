import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/record_card.dart';
import 'package:my_vehicles/ui/service_types/view_models/service_types_view_model.dart';
import 'package:my_vehicles/ui/service_types/views/service_types_screen.dart';

import '../../services/views/services_fixture.dart';

void main() {
  late ServicesFixture fixture;

  setUp(() => fixture = ServicesFixture());
  tearDown(() => fixture.db.close());

  Future<ServiceTypesViewModel> pumpScreen(WidgetTester tester) async {
    setWindowSize(tester, const Size(400, 800));
    final viewModel = fixture.serviceTypesViewModel();
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      testApp(child: ServiceTypesScreen(viewModel: viewModel)),
    );
    await tester.pumpAndSettle();
    addTearDown(() => tester.pumpWidget(const SizedBox()));
    return viewModel;
  }

  Future<void> deleteFromMenu(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(RecordCard, label),
        matching: find.byIcon(Symbols.more_vert_rounded),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elimina').last);
    await tester.pumpAndSettle();
    // The confirmation dialog.
    await tester.tap(find.widgetWithText(TextButton, 'Elimina'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty: message with the add action, no FAB', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Tipologie'), findsOneWidget);
    expect(find.byTooltip('Indietro'), findsOneWidget);
    expect(find.text('Nessuna tipologia aggiunta'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'Aggiungi tipologia'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('lists each type with its icon; unknown key falls back', (
    tester,
  ) async {
    await fixture.addType('Cambio gomme', icon: 'tire_repair');
    await fixture.addType('Vecchia', icon: 'mdi-unknown');
    await pumpScreen(tester);

    expect(find.byType(RecordCard), findsNWidgets(2));
    expect(find.byIcon(Symbols.tire_repair_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(RecordCard, 'Vecchia'),
        matching: find.byIcon(Symbols.build_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('deleting an unused type removes it', (tester) async {
    await fixture.addType('Lavaggio');
    await pumpScreen(tester);

    await deleteFromMenu(tester, 'Lavaggio');

    expect(find.byType(RecordCard), findsNothing);
    expect(find.text('Nessuna tipologia aggiunta'), findsOneWidget);
  });

  testWidgets('a type used by services cannot be deleted (D4)', (tester) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Tagliando');
    await fixture.addService(panda.id, oil.id);
    await pumpScreen(tester);

    await deleteFromMenu(tester, 'Tagliando');

    expect(
      find.text(
        'Impossibile eliminare: la tipologia ha manutenzioni associate',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(RecordCard, 'Tagliando'), findsOneWidget);
  });

  testWidgets('a type used by reminders cannot be deleted (D4)', (
    tester,
  ) async {
    final panda = await fixture.addVehicle();
    final oil = await fixture.addType('Tagliando');
    await fixture.addReminder(panda.id, oil.id);
    await pumpScreen(tester);

    await deleteFromMenu(tester, 'Tagliando');

    expect(
      find.text('Impossibile eliminare: la tipologia ha promemoria associati'),
      findsOneWidget,
    );
  });
}
