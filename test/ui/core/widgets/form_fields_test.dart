import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/ui/core/l10n/l10n.dart';
import 'package:my_vehicles/ui/core/widgets/form_fields.dart';

import 'widget_test_app.dart';

String _text(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  group('fieldErrorText', () {
    test('maps every FieldError, null to null', () {
      final l10n = lookupAppLocalizations(const Locale('it'));
      expect(fieldErrorText(l10n, null), isNull);
      expect(fieldErrorText(l10n, FieldError.required), 'Campo obbligatorio');
      expect(fieldErrorText(l10n, FieldError.invalidYear), 'Anno non valido');
      expect(
        fieldErrorText(l10n, FieldError.notPositive),
        'Inserisci un valore maggiore di zero',
      );
    });
  });

  group('FormTextField', () {
    testWidgets('starts from initialValue, reports edits, shows the error', (
      tester,
    ) async {
      final edits = <String>[];
      await pumpInApp(
        tester,
        FormTextField(
          label: 'Marca',
          initialValue: 'Fiat',
          errorText: 'Campo obbligatorio',
          onChanged: edits.add,
        ),
      );
      expect(find.text('Fiat'), findsOneWidget);
      expect(find.text('Campo obbligatorio'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Alfa');
      expect(edits, ['Alfa']);
    });

    testWidgets('UpperCaseTextFormatter upper-cases while typing', (
      tester,
    ) async {
      String? last;
      await pumpInApp(
        tester,
        FormTextField(
          label: 'Targa',
          inputFormatters: const [UpperCaseTextFormatter()],
          onChanged: (text) => last = text,
        ),
      );
      await tester.enterText(find.byType(TextField), 'ab123cd');
      expect(_text(tester), 'AB123CD');
      expect(last, 'AB123CD');
    });
  });

  group('IntegerFormField', () {
    testWidgets('keeps digits only, end-aligned, with the unit suffix', (
      tester,
    ) async {
      String? last;
      await pumpInApp(
        tester,
        IntegerFormField(
          label: 'Chilometraggio (km)',
          suffixText: 'km',
          onChanged: (text) => last = text,
        ),
      );
      await tester.enterText(find.byType(TextField), '12.3a4 5-');
      expect(_text(tester), '12345');
      expect(last, '12345');
      expect(find.text('km'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textAlign, TextAlign.end);
      expect(field.keyboardType, TextInputType.number);
    });

    testWidgets('maxLength caps the digits', (tester) async {
      await pumpInApp(
        tester,
        const IntegerFormField(label: 'Anno', maxLength: 4),
      );
      await tester.enterText(find.byType(TextField), '202145');
      expect(_text(tester), '2021');
    });
  });

  group('DecimalFormField', () {
    testWidgets('accepts comma and dot, drops anything else', (tester) async {
      await pumpInApp(
        tester,
        const DecimalFormField(label: 'Prezzo totale (€)', suffixText: '€'),
      );
      await tester.enterText(find.byType(TextField), '-74,0 0€');
      expect(_text(tester), '74,00');
      await tester.enterText(find.byType(TextField), '1.850');
      expect(_text(tester), '1.850');
      expect(
        tester.widget<TextField>(find.byType(TextField)).keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
    });

    testWidgets('a controller lets the form rewrite the text', (tester) async {
      final controller = TextEditingController(text: '40.00');
      addTearDown(controller.dispose);
      await pumpInApp(
        tester,
        DecimalFormField(label: 'Litri', controller: controller),
      );
      expect(find.text('40.00'), findsOneWidget);
      controller.text = '41.50';
      await tester.pump();
      expect(find.text('41.50'), findsOneWidget);
    });
  });

  group('DateFormField', () {
    testWidgets('shows dd/MM/yyyy and follows value changes', (tester) async {
      final value = ValueNotifier<DateTime?>(DateTime.utc(2026, 4, 7));
      addTearDown(value.dispose);
      await pumpInApp(
        tester,
        ValueListenableBuilder(
          valueListenable: value,
          builder: (_, date, _) =>
              DateFormField(label: 'Data', value: date, onChanged: (_) {}),
        ),
      );
      expect(find.text('07/04/2026'), findsOneWidget);
      value.value = DateTime.utc(2025, 12, 31);
      await tester.pump();
      expect(find.text('31/12/2025'), findsOneWidget);
    });

    testWidgets('picking a day reports its UTC midnight', (tester) async {
      DateTime? picked;
      await pumpInApp(
        tester,
        DateFormField(
          label: 'Data',
          value: DateTime.utc(2026, 4, 7),
          onChanged: (date) => picked = date,
        ),
      );
      await tester.tap(find.byTooltip('Scegli data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(picked, DateTime.utc(2026, 4, 15));
      expect(picked!.isUtc, isTrue);
    });

    testWidgets('tapping the field opens the picker; cancel keeps the value', (
      tester,
    ) async {
      var calls = 0;
      await pumpInApp(
        tester,
        DateFormField(label: 'Data', value: null, onChanged: (_) => calls++),
      );
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(calls, 0);
    });

    testWidgets('clear button only when clearable and set; sends null', (
      tester,
    ) async {
      var cleared = false;
      await pumpInApp(
        tester,
        Column(
          children: [
            DateFormField(
              label: 'Data acquisto',
              value: DateTime.utc(2020, 1, 2),
              clearable: true,
              onChanged: (date) => cleared = date == null,
            ),
            DateFormField(
              label: 'Data',
              value: DateTime.utc(2020, 1, 2),
              onChanged: (_) {},
            ),
            DateFormField(
              label: 'Vuota',
              value: null,
              clearable: true,
              onChanged: (_) {},
            ),
          ],
        ),
      );
      expect(find.byTooltip('Cancella data'), findsOneWidget);
      await tester.tap(find.byTooltip('Cancella data'));
      expect(cleared, isTrue);
    });
  });
}
