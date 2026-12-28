import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../step_progress.dart';
import '../themes/dimens.dart';
import '../themes/status_colors.dart';

/// One step of a backup or restore in the step progress dialog
/// (`docs/07-design-system.md` §6.9, `docs/04-ui.md` §4).
///
/// A 20dp status box (spinner while running, `check_circle` in
/// `StatusColors.ok` on success, `error` in `error` on failure) beside the
/// [label], the optional [detail] and, on failure, the error message. The
/// row is one semantics node whose value is the localized state
/// (`backupStepRunning` / `Success` / `Error`), so status is never told by
/// colour alone.
class StatusStepRow extends StatelessWidget {
  /// Creates a row for a step labelled [label] in [status].
  const StatusStepRow({
    required this.label,
    required this.status,
    this.detail,
    super.key,
  });

  /// Creates a row for [step].
  StatusStepRow.fromStep(ProgressStep step, {Key? key})
    : this(
        label: step.label,
        status: step.status,
        detail: step.detail,
        key: key,
      );

  /// The side of the status box.
  static const double boxSize = 20;

  /// The spinner's side inside the box.
  static const double spinnerSize = 18;

  /// The localized step label.
  final String label;

  /// Where the step is.
  final StepStatus status;

  /// An extra line under the label, e.g. "87 record aggiornati".
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final small = theme.textTheme.bodySmall;
    final (Widget indicator, String state) = switch (status) {
      StepRunning() => (
        const SizedBox.square(
          dimension: spinnerSize,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        l10n.backupStepRunning,
      ),
      StepSuccess() => (
        Icon(
          AppIcons.statusOk,
          size: boxSize,
          fill: 1,
          color: StatusColors.of(context).ok,
        ),
        l10n.backupStepSuccess,
      ),
      StepError() => (
        Icon(AppIcons.statusError, size: boxSize, fill: 1, color: scheme.error),
        l10n.backupStepError,
      ),
    };
    final errorMessage = switch (status) {
      StepError(:final message) => message,
      _ => null,
    };
    return MergeSemantics(
      child: Semantics(
        value: state,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: SizedBox.square(
                dimension: boxSize,
                child: Center(child: indicator),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xxs,
                children: [
                  Text(label, style: theme.textTheme.bodyMedium),
                  if (detail case final detail?)
                    Text(
                      detail,
                      style: small?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  if (errorMessage != null)
                    Text(
                      errorMessage,
                      style: small?.copyWith(color: scheme.error),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
