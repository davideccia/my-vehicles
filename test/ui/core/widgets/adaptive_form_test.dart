import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/domain/forms/form_validation.dart';
import 'package:my_vehicles/ui/core/widgets/adaptive_form.dart';
import 'package:my_vehicles/ui/core/widgets/form_fields.dart';
import 'package:my_vehicles/utils/result.dart';

import 'dialog_test_app.dart';

class _NameErrors implements FormErrors {
  const _NameErrors({this.name});

  final FieldError? name;

  @override
  bool get hasErrors => name != null;
}

/// A one-field form built the way the library docs prescribe.
class _NameForm extends StatefulWidget {
  const _NameForm({this.onSubmit});

  final FormSubmitCallback<String>? onSubmit;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm>
    with AdaptiveFormStateMixin<_NameForm, String> {
  String _name = '';

  @override
  FormSubmitCallback<String>? get onSubmit => widget.onSubmit;

  @override
  FormValidation<FormErrors, String> validate() {
    final errors = _NameErrors(name: requiredTextError(_name));
    return errors.hasErrors
        ? InvalidForm(errors)
        : ValidForm(errors, _name.trim());
  }

  @override
  Widget build(BuildContext context) {
    final errors = submitAttempted
        ? validate().errors as _NameErrors
        : const _NameErrors();
    return AdaptiveFormScaffold(
      title: 'Titolo',
      submitLabel: 'Aggiungi',
      onSubmit: submitOrNull,
      submitting: submitting,
      formError: submitError == null ? null : 'Salvataggio non riuscito',
      children: [
        FormTextField(
          label: 'Nome',
          errorText: errors.name == null ? null : 'Campo obbligatorio',
          onChanged: (text) => updateForm(() => _name = text),
        ),
      ],
    );
  }
}

class _SaveFailed implements Exception {}

void setWindowWidth(WidgetTester tester, double width) {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<({Object? Function() result, bool Function() completed})> openForm(
  WidgetTester tester, {
  FormSubmitCallback<String>? onSubmit,
}) async {
  final launcher = await pumpDialogLauncher(
    tester,
    (context) => showAdaptiveForm<String>(
      context,
      builder: (_) => _NameForm(onSubmit: onSubmit),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return launcher;
}

void main() {
  group('layout', () {
    testWidgets('compact (< 600dp): full screen with close and submit in '
        'the app bar', (tester) async {
      setWindowWidth(tester, 400);
      await openForm(tester);

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byTooltip('Annulla'), findsOneWidget);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Titolo')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.widgetWithText(TextButton, 'Aggiungi'),
        ),
        findsOneWidget,
      );
      // No Annulla text button: the close icon replaces it.
      expect(find.widgetWithText(TextButton, 'Annulla'), findsNothing);
      expect(tester.getSize(find.byType(Scaffold).last), const Size(400, 800));
    });

    testWidgets('wide (>= 600dp): dialog at most 560dp wide with actions', (
      tester,
    ) async {
      setWindowWidth(tester, 1000);
      await openForm(tester);

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Titolo'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Annulla'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Aggiungi'), findsOneWidget);
      final dialog = tester.getSize(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dialog.width, lessThanOrEqualTo(560));
      expect(dialog.height, lessThan(800 * 0.9 + 1));
    });

    testWidgets('exactly 600dp is a dialog', (tester) async {
      setWindowWidth(tester, 600);
      await openForm(tester);

      expect(find.byType(AppBar), findsNothing);
      expect(find.widgetWithText(TextButton, 'Annulla'), findsOneWidget);
    });
  });

  group('close semantics', () {
    testWidgets('compact close icon cancels with null', (tester) async {
      setWindowWidth(tester, 400);
      final launcher = await openForm(tester);

      await tester.tap(find.byTooltip('Annulla'));
      await tester.pumpAndSettle();

      expect(find.text('Titolo'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });

    testWidgets('wide Annulla and barrier tap cancel with null', (
      tester,
    ) async {
      setWindowWidth(tester, 1000);
      var launcher = await openForm(tester);
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);

      launcher = await openForm(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Titolo'), findsNothing);
      expect(launcher.completed(), isTrue);
      expect(launcher.result(), isNull);
    });
  });

  group('submit', () {
    testWidgets('errors show only after the first submit and stay open', (
      tester,
    ) async {
      final launcher = await openForm(tester);
      expect(find.text('Campo obbligatorio'), findsNothing);

      await tester.tap(find.text('Aggiungi'));
      await tester.pumpAndSettle();

      expect(find.text('Campo obbligatorio'), findsOneWidget);
      expect(launcher.completed(), isFalse);

      // Errors recompute live once shown.
      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.pump();
      expect(find.text('Campo obbligatorio'), findsNothing);
    });

    testWidgets('without onSubmit a valid submit closes with the value', (
      tester,
    ) async {
      final launcher = await openForm(tester);
      await tester.enterText(find.byType(TextField), '  Ada ');
      await tester.tap(find.text('Aggiungi'));
      await tester.pumpAndSettle();

      expect(find.text('Titolo'), findsNothing);
      expect(launcher.result(), 'Ada');
    });

    testWidgets('onSubmit Ok closes with the value', (tester) async {
      String? saved;
      final launcher = await openForm(
        tester,
        onSubmit: (value) async {
          saved = value;
          return const Result.ok(null);
        },
      );
      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.tap(find.text('Aggiungi'));
      await tester.pumpAndSettle();

      expect(saved, 'Ada');
      expect(launcher.result(), 'Ada');
    });

    testWidgets('onSubmit Error keeps the form open with the error until '
        'the next edit', (tester) async {
      final launcher = await openForm(
        tester,
        onSubmit: (_) async => Result.error(_SaveFailed()),
      );
      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.tap(find.text('Aggiungi'));
      await tester.pumpAndSettle();

      expect(find.text('Titolo'), findsOneWidget);
      expect(find.text('Salvataggio non riuscito'), findsOneWidget);
      expect(launcher.completed(), isFalse);

      await tester.enterText(find.byType(TextField), 'Adele');
      await tester.pump();
      expect(find.text('Salvataggio non riuscito'), findsNothing);
    });

    testWidgets('while saving, submit and cancel are disabled', (tester) async {
      setWindowWidth(tester, 1000);
      final gate = Completer<Result<void>>();
      var calls = 0;
      final launcher = await openForm(
        tester,
        onSubmit: (_) {
          calls++;
          return gate.future;
        },
      );
      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.tap(find.text('Aggiungi'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Aggiungi'));
      await tester.tap(find.text('Annulla'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      expect(calls, 1);
      expect(find.text('Titolo'), findsOneWidget);

      gate.complete(const Result.ok(null));
      await tester.pumpAndSettle();
      expect(launcher.result(), 'Ada');
    });
  });
}
