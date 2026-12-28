import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_vehicles/ui/core/widgets/step_progress.dart';
import 'package:my_vehicles/ui/core/widgets/step_progress_dialog.dart';

import 'dialog_test_app.dart';

const _ping = 'Verifica connessione al server';
const _upload = 'Caricamento dati';

const _pinging = StepProgress(
  steps: [ProgressStep(label: _ping, status: StepRunning())],
  isFinished: false,
);

const _uploaded = StepProgress(
  steps: [
    ProgressStep(label: _ping, status: StepSuccess()),
    ProgressStep(
      label: _upload,
      status: StepSuccess(),
      detail: '87 record aggiornati',
    ),
  ],
  isFinished: true,
);

const _pingFailed = StepProgress(
  steps: [
    ProgressStep(label: _ping, status: StepError('Server non raggiungibile')),
  ],
  isFinished: true,
);

Finder get _ok => find.widgetWithText(TextButton, 'OK');

void main() {
  late ValueNotifier<StepProgress> state;

  setUp(() => state = ValueNotifier(_pinging));
  tearDown(() => state.dispose());

  Future<({Object? Function() result, bool Function() completed})> open(
    WidgetTester tester,
  ) async {
    final launcher = await pumpDialogLauncher(
      tester,
      (context) => showStepProgressDialog(
        context,
        title: 'Backup',
        listenable: state,
        progress: () => state.value,
      ),
    );
    await tester.tap(find.text('open'));
    // A spinner keeps scheduling frames: pump fixed durations.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return launcher;
  }

  testWidgets('OK is disabled while a step is running', (tester) async {
    await open(tester);

    expect(find.text('Backup'), findsOneWidget);
    expect(find.text(_ping), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<TextButton>(_ok).onPressed, isNull);
  });

  testWidgets('barrier tap does not dismiss', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('back does not dismiss', (tester) async {
    final launcher = await open(tester);
    final popped = await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));

    expect(popped, isTrue, reason: 'the route consumed back');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(launcher.completed(), isFalse);
  });

  testWidgets('Esc does not dismiss', (tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('rebuilds on progress and enables OK when finished', (
    tester,
  ) async {
    final launcher = await open(tester);

    state.value = _uploaded;
    await tester.pumpAndSettle();

    expect(find.text(_upload), findsOneWidget);
    expect(find.text('87 record aggiornati'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.widget<TextButton>(_ok).onPressed, isNotNull);

    await tester.tap(_ok);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(launcher.result(), isTrue);
  });

  testWidgets('a failed step shows its message and finishes', (tester) async {
    await open(tester);

    state.value = _pingFailed;
    await tester.pumpAndSettle();

    expect(find.text('Server non raggiungibile'), findsOneWidget);
    expect(tester.widget<TextButton>(_ok).onPressed, isNotNull);
  });

  testWidgets('announces each step status as its value', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);

    expect(
      tester.getSemantics(find.text(_ping)),
      matchesSemantics(label: _ping, value: 'In corso'),
    );

    state.value = _uploaded;
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text(_upload)),
      matchesSemantics(
        label: '$_upload\n87 record aggiornati',
        value: 'Completato',
      ),
    );
    semantics.dispose();
  });

  testWidgets('StepProgressDialog.value shows a fixed state', (tester) async {
    await pumpDialogLauncher(
      tester,
      (context) => showDialog<void>(
        context: context,
        builder: (_) => StepProgressDialog.value(
          title: 'Ripristina dati',
          value: _uploaded,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Ripristina dati'), findsOneWidget);
    expect(tester.widget<TextButton>(_ok).onPressed, isNotNull);
  });

  test('StepProgress has value equality', () {
    expect(
      const StepProgress(
        steps: [ProgressStep(label: 'a', status: StepError('x'))],
        isFinished: true,
      ),
      const StepProgress(
        steps: [ProgressStep(label: 'a', status: StepError('x'))],
        isFinished: true,
      ),
    );
    expect(const StepError('x'), isNot(const StepError('y')));
    expect(const StepRunning(), isNot(const StepSuccess()));
  });
}
