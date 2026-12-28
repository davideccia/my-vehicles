/// The shared shell of every entity form (vehicle, refuel, service, service
/// type, reminder): `docs/07-design-system.md` §6.6, decision 6.
///
/// ## How to build a form
///
/// 1. **Logic stays in `lib/domain/forms/`.** The form's `State` holds the
///    immutable `*FormInput` and replaces it on every edit; the
///    `*FormValidator` gives the visible errors
///    (`visibleErrors(input, submitAttempted: submitAttempted)`) and builds
///    the entity. Don't re-implement parsing or rules in the widget.
/// 2. **The widget** is a `StatefulWidget` taking the edited entity (null to
///    add) and an optional [FormSubmitCallback] `onSubmit`. Its `State` mixes
///    in [AdaptiveFormStateMixin], implements [AdaptiveFormStateMixin.validate]
///    and [AdaptiveFormStateMixin.onSubmit], wraps every edit in
///    [AdaptiveFormStateMixin.updateForm], and builds an
///    [AdaptiveFormScaffold] whose `onSubmit` is
///    [AdaptiveFormStateMixin.submitOrNull].
/// 3. **Fields** come from `form_fields.dart` (`FormTextField`,
///    `IntegerFormField`, `DecimalFormField`, `DateFormField`), plus
///    `LabeledDropdown`, `ToggleRow` and pickers. Show
///    `fieldErrorText(l10n, errors.x)` as each field's `errorText`; put two
///    short fields side by side with [FormFieldRow].
/// 4. **A launcher** `showXForm(context, {x, onSubmit})` calls
///    [showAdaptiveForm] and completes with the entity, or null on cancel.
///
/// ## Saving and save errors
///
/// Without `onSubmit` a valid submit closes the form with the built entity
/// and the caller saves it (the Kotlin flow). With `onSubmit` the form stays
/// open while the caller saves; on `Ok` it closes with the entity, on
/// `Error` it stays open and exposes the exception as
/// [AdaptiveFormStateMixin.submitError] until the next edit. The form maps
/// the errors it knows to a field (`DuplicatePlateError` under the plate,
/// `OdometerTooLowError` under the odometer) and anything else to the
/// scaffold's `formError` banner. A screen passes its ViewModel command:
///
/// ```dart
/// final saved = await showVehicleForm(
///   context,
///   vehicle: vehicle,
///   onSubmit: (v) async {
///     await viewModel.save.execute(v);
///     return viewModel.save.result ?? const Result.ok(null);
///   },
/// );
/// ```
///
/// Back, the close button, Annulla and (on wide windows) a tap outside all
/// cancel; none of them works while a save is running.
library;

import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/form_validation.dart';
import '../../../utils/result.dart';
import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';

/// Saves the entity built by a valid form, completing with `Ok` to close the
/// form or `Error` to keep it open and show the failure.
typedef FormSubmitCallback<T> = Future<Result<void>> Function(T value);

/// Shows the form built by [builder] as a full-screen dialog on compact
/// windows and as a dialog from [AdaptiveFormScaffold.dialogBreakpoint];
/// completes with the saved entity, or null when cancelled.
///
/// [builder] must return a widget whose root is an [AdaptiveFormScaffold]
/// (a form widget built as described in this library's docs).
Future<T?> showAdaptiveForm<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showDialog<T>(
  context: context,
  // The full-screen variant handles the system insets itself.
  useSafeArea: false,
  builder: builder,
);

/// The two wrappers of a form body: a full-screen dialog with an app bar
/// (close, title, submit) below [dialogBreakpoint], otherwise a [Dialog] at
/// most 560dp wide and 90% of the window high with the actions at the
/// bottom. The layout follows the window size live.
///
/// [children] are the fields, laid out in a scrollable column with a 16dp
/// gap. [formError] shows a banner above them.
class AdaptiveFormScaffold extends StatelessWidget {
  /// Creates the shell of a form titled [title].
  const AdaptiveFormScaffold({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.children,
    this.onCancel,
    this.formError,
    this.submitting = false,
    super.key,
  });

  /// The window width from which the form is a dialog instead of a
  /// full-screen page.
  static const double dialogBreakpoint = 600;

  /// The maximum width of the dialog variant.
  static const double dialogMaxWidth = 560;

  /// The maximum height of the dialog variant, as a fraction of the window.
  static const double dialogMaxHeightFactor = 0.9;

  /// "Aggiungi veicolo" / "Modifica veicolo".
  final String title;

  /// "Aggiungi" when adding, "Salva" when editing.
  final String submitLabel;

  /// Validates and saves; null disables the submit action (while saving).
  final VoidCallback? onSubmit;

  /// Closes without saving; defaults to popping the route with null.
  final VoidCallback? onCancel;

  /// A message about the last save failure not tied to a field.
  final String? formError;

  /// Whether a save is running: blocks closing and shows progress.
  final bool submitting;

  /// The fields.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cancel = onCancel ?? () => Navigator.of(context).pop();
    final compact =
        MediaQuery.sizeOf(context).width <
        AdaptiveFormScaffold.dialogBreakpoint;
    final fields = [
      if (formError case final message?) _FormErrorBanner(message: message),
      ...children,
    ];
    return PopScope(
      canPop: !submitting,
      child: compact
          ? _FullScreenForm(
              title: title,
              submitLabel: submitLabel,
              onSubmit: onSubmit,
              onCancel: submitting ? null : cancel,
              submitting: submitting,
              children: fields,
            )
          : _DialogForm(
              title: title,
              submitLabel: submitLabel,
              onSubmit: onSubmit,
              onCancel: submitting ? null : cancel,
              submitting: submitting,
              children: fields,
            ),
    );
  }
}

class _FullScreenForm extends StatelessWidget {
  const _FullScreenForm({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.onCancel,
    required this.submitting,
    required this.children,
  });

  final String title;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final VoidCallback? onCancel;
  final bool submitting;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(AppIcons.close),
            tooltip: context.l10n.actionCancel,
            onPressed: onCancel,
          ),
          title: Semantics(header: true, child: Text(title)),
          actions: [
            if (submitting) const _SubmitProgress(),
            TextButton(onPressed: onSubmit, child: Text(submitLabel)),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: _FieldColumn(children: children),
          ),
        ),
      ),
    );
  }
}

class _DialogForm extends StatelessWidget {
  const _DialogForm({
    required this.title,
    required this.submitLabel,
    required this.onSubmit,
    required this.onCancel,
    required this.submitting,
    required this.children,
  });

  final String title;
  final String submitLabel;
  final VoidCallback? onSubmit;
  final VoidCallback? onCancel;
  final bool submitting;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: AdaptiveFormScaffold.dialogMaxWidth,
          maxHeight: height * AdaptiveFormScaffold.dialogMaxHeightFactor,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              child: Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.headlineSmall),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  // Room for the floating labels of the first field.
                  vertical: AppSpacing.sm,
                ),
                child: _FieldColumn(children: children),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: AppSpacing.sm,
                children: [
                  if (submitting) const _SubmitProgress(),
                  TextButton(
                    onPressed: onCancel,
                    child: Text(context.l10n.actionCancel),
                  ),
                  TextButton(onPressed: onSubmit, child: Text(submitLabel)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldColumn extends StatelessWidget {
  const _FieldColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: children,
  );
}

class _SubmitProgress extends StatelessWidget {
  const _SubmitProgress();

  static const double _size = 20;

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: _size,
      child: CircularProgressIndicator(strokeWidth: 2),
    ),
  );
}

class _FormErrorBanner extends StatelessWidget {
  const _FormErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: AppRadius.mdAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(AppIcons.statusError, color: scheme.onErrorContainer),
              Expanded(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two fields side by side with a 16dp gap, each taking half the width and
/// aligned at the top so their error texts line up (unit and total price,
/// brand and model).
class FormFieldRow extends StatelessWidget {
  /// Creates a row of [first] and [second].
  const FormFieldRow({required this.first, required this.second, super.key});

  /// The start field.
  final Widget first;

  /// The end field.
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.lg,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );
}

/// The submit flow shared by the form widgets: `submitAttempted` gating,
/// validation, the optional async save and its error.
///
/// [T] is the entity the form builds. See this library's docs for the
/// whole pattern.
mixin AdaptiveFormStateMixin<W extends StatefulWidget, T> on State<W> {
  bool _submitAttempted = false;
  bool _submitting = false;
  Exception? _submitError;

  /// Whether submit was tapped at least once: errors show only after it.
  bool get submitAttempted => _submitAttempted;

  /// Whether the caller's [onSubmit] is running.
  bool get submitting => _submitting;

  /// The failure of the last [onSubmit], cleared by the next edit or submit.
  Exception? get submitError => _submitError;

  /// The caller's save, usually `widget.onSubmit`; null to close with the
  /// entity right away.
  FormSubmitCallback<T>? get onSubmit;

  /// Validates the current input (all fields, ignoring [submitAttempted]).
  FormValidation<FormErrors, T> validate();

  /// Applies an edit: runs [change] in `setState` and clears [submitError].
  void updateForm(VoidCallback change) => setState(() {
    change();
    _submitError = null;
  });

  /// [submit] while no save is running, else null: pass it as the
  /// scaffold's `onSubmit`.
  VoidCallback? get submitOrNull => _submitting ? null : submit;

  /// Shows the errors from now on and, when the input is valid, saves it
  /// through [onSubmit] (if any) and closes the form with the entity.
  Future<void> submit() async {
    if (_submitting) return;
    setState(() {
      _submitAttempted = true;
      _submitError = null;
    });
    final T value;
    switch (validate()) {
      case InvalidForm():
        return;
      case ValidForm(value: final built):
        value = built;
    }
    final save = onSubmit;
    if (save == null) {
      Navigator.of(context).pop(value);
      return;
    }
    setState(() => _submitting = true);
    final result = await save(value);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop(value);
      case Error(:final error):
        setState(() {
          _submitting = false;
          _submitError = error;
        });
    }
  }
}
