import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import 'status_step_row.dart';
import 'step_progress.dart';

/// The modal progress of a backup or restore (`docs/03-backup-settings-i18n.md`
/// §1.7): one row per step, a single OK enabled only once [StepProgress]
/// says the operation is finished.
///
/// The barrier, back and `Esc` do not close it; OK pops it. The dialog is a
/// pure view: it rebuilds when [listenable] notifies and reads the current
/// state from [progress] (e.g. `listenable: viewModel`, `progress: () =>
/// operationStepProgress(l10n, viewModel.backupState, restore: false)`).
class StepProgressDialog extends StatelessWidget {
  const StepProgressDialog({
    super.key,
    required this.title,
    required this.listenable,
    required this.progress,
  });

  /// Shows a fixed [StepProgress] (previews, tests).
  StepProgressDialog.value({
    super.key,
    required this.title,
    required StepProgress value,
  }) : listenable = const _NeverNotifies(),
       progress = (() => value);

  /// "Backup" or "Ripristina dati".
  final String title;

  /// Notifies when [progress] may have changed.
  final Listenable listenable;

  /// The current progress.
  final StepProgress Function() progress;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final current = progress();
        return AlertDialog(
          title: Text(title),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              for (final step in current.steps) StatusStepRow.fromStep(step),
            ],
          ),
          actions: [
            TextButton(
              onPressed: current.isFinished
                  ? () => Navigator.of(context).pop(true)
                  : null,
              child: Text(context.l10n.actionOk),
            ),
          ],
        );
      },
    ),
  );
}

/// Shows a [StepProgressDialog] that the barrier and back cannot close;
/// completes with `true` when the user taps OK on the finished operation.
/// The caller then resets the operation state.
Future<bool?> showStepProgressDialog(
  BuildContext context, {
  required String title,
  required Listenable listenable,
  required StepProgress Function() progress,
}) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (_) => StepProgressDialog(
    title: title,
    listenable: listenable,
    progress: progress,
  ),
);

class _NeverNotifies implements Listenable {
  const _NeverNotifies();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
