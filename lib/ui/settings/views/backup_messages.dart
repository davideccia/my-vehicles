import '../../../domain/models/backup_error.dart';
import '../../core/l10n/l10n.dart';
import '../../core/step_progress.dart';
import '../view_models/backup_states.dart';

/// The localized message of a backup failure
/// (`docs/03-backup-settings-i18n.md` §1.4).
String backupErrorMessage(AppLocalizations l10n, Exception error) =>
    switch (error) {
      BackupVersionMismatch() => l10n.errorBackupVersionMismatch,
      BackupServerError(:final code) => l10n.errorBackupServer('$code'),
      BackupEmptyResponse() => l10n.errorBackupEmptyResponse,
      BackupUnreachable(:final message?) when message.isNotEmpty => message,
      BackupUnreachable() => l10n.errorServerUnreachable,
      BackupUnavailable() => l10n.errorBackupUnavailable,
      _ => l10n.errorUnknown,
    };

/// The [StepProgress] shown by the step progress dialog for a backup or,
/// when [restore], a restore. [OperationIdle] shows a finished, empty
/// progress.
StepProgress operationStepProgress(
  AppLocalizations l10n,
  OperationState state, {
  required bool restore,
}) => switch (state) {
  OperationIdle() => const StepProgress(steps: [], isFinished: true),
  OperationProgress(:final steps, :final isFinished) => StepProgress(
    isFinished: isFinished,
    steps: [
      for (final step in steps)
        ProgressStep(
          label: switch (step.key) {
            OperationStepKey.ping =>
              restore
                  ? l10n.settingsRestoreStepPing
                  : l10n.settingsBackupStepPing,
            OperationStepKey.upload => l10n.settingsBackupStepUpload,
            OperationStepKey.import => l10n.settingsRestoreStepImport,
          },
          status: switch (step.status) {
            OperationStepRunning() => const StepRunning(),
            OperationStepDone() => const StepSuccess(),
            OperationStepFailed(:final error) => StepError(
              backupErrorMessage(l10n, error),
            ),
          },
          detail: switch ((step.key, step.status)) {
            (OperationStepKey.upload, OperationStepDone(:final count?)) =>
              l10n.settingsBackupStepUploadOk(count),
            (OperationStepKey.import, OperationStepDone(:final count?)) =>
              l10n.settingsRestoreStepImportOk(count),
            _ => null,
          },
        ),
    ],
  ),
};
