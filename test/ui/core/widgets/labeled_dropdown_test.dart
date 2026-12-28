import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/labeled_dropdown.dart';

import 'widget_test_app.dart';

void main() {
  const options = [
    DropdownOption(value: 'it', label: 'Italiano'),
    DropdownOption(value: 'en', label: 'English'),
  ];

  testWidgets('shows the label and the selected option', (tester) async {
    await pumpInApp(
      tester,
      LabeledDropdown<String>(
        label: 'Lingua',
        options: options,
        selected: 'it',
        onSelected: (_) {},
      ),
    );

    expect(find.text('Lingua'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'Italiano',
    );
  });

  testWidgets('choosing an option calls onSelected and closes the menu', (
    tester,
  ) async {
    final selected = <String>[];
    await pumpInApp(
      tester,
      LabeledDropdown<String>(
        options: options,
        selected: 'it',
        onSelected: selected.add,
      ),
    );

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'English').last);
    await tester.pumpAndSettle();

    expect(selected, ['en']);
    expect(find.byType(MenuItemButton), findsNothing);
  });

  testWidgets('a nullable value type can select null ("all")', (tester) async {
    final selected = <String?>[];
    await pumpInApp(
      tester,
      LabeledDropdown<String?>(
        options: const [
          DropdownOption(value: null, label: 'Tutti i veicoli'),
          DropdownOption(value: 'v1', label: 'Fiat Panda'),
        ],
        selected: 'v1',
        onSelected: selected.add,
      ),
    );

    await tester.tap(find.byType(DropdownMenu<String?>));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(MenuItemButton, 'Tutti i veicoli').last,
    );
    await tester.pumpAndSettle();

    expect(selected, [null]);
  });

  testWidgets('error text shows only while isError', (tester) async {
    Widget dropdown({required bool isError}) => LabeledDropdown<String>(
      options: options,
      selected: null,
      onSelected: (_) {},
      isError: isError,
      errorText: 'Campo obbligatorio',
    );

    await pumpInApp(tester, dropdown(isError: false));
    expect(find.text('Campo obbligatorio'), findsNothing);

    await pumpInApp(tester, dropdown(isError: true));
    expect(find.text('Campo obbligatorio'), findsOneWidget);
  });

  testWidgets('menu entries show their leading widget', (tester) async {
    await pumpInApp(
      tester,
      LabeledDropdown<String>(
        options: const [
          DropdownOption(
            value: 'v1',
            label: 'Fiat Panda',
            leading: Icon(Icons.circle, key: Key('dot')),
          ),
        ],
        selected: null,
        onSelected: (_) {},
      ),
    );

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dot')), findsWidgets);
  });
}
