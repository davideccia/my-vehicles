import 'dart:async';

import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/themes/status_colors.dart';
import '../../core/themes/typography.dart';
import '../../core/widgets/restore_confirm_dialog.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/step_progress_dialog.dart';
import '../view_models/backup_states.dart';
import '../view_models/settings_view_model.dart';
import 'backup_messages.dart';
import 'clearable_text_field.dart';

/// The Backup section of Settings (`docs/04-ui.md` §2.7,
/// `docs/07-design-system.md` §6.11): its title over one card with the
/// agent URL and API key, the connection test, the remote stats and the
/// backup and restore buttons.
///
/// Builds the fields once from [viewModel] (which must be `loaded`); the
/// caller rebuilds it when [viewModel] notifies.
class BackupSection extends StatelessWidget {
  /// Creates the section over [viewModel].
  const BackupSection({required this.viewModel, super.key});

  /// The Settings ViewModel.
  final SettingsViewModel viewModel;

  /// The side of the inline spinners (button and reload).
  static const double spinnerSize = 16;

  Future<void> _runBackup(BuildContext context) async {
    final l10n = context.l10n;
    unawaited(viewModel.backup.execute());
    await showStepProgressDialog(
      context,
      title: l10n.settingsBackupDialogTitle,
      listenable: viewModel,
      progress: () =>
          operationStepProgress(l10n, viewModel.backupState, restore: false),
    );
    viewModel.resetBackupState();
  }

  Future<void> _runRestore(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showRestoreConfirmDialog(context);
    if (confirmed != true || !context.mounted) return;
    unawaited(viewModel.restore.execute());
    await showStepProgressDialog(
      context,
      title: l10n.settingsRestoreDialogTitle,
      listenable: viewModel,
      progress: () =>
          operationStepProgress(l10n, viewModel.restoreState, restore: true),
    );
    viewModel.resetRestoreState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final pinging = vm.pingState is PingLoading;
    final statsLoading = vm.statsState is StatsLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SectionTitle(l10n.settingsBackupSection),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                ClearableTextField(
                  key: const ValueKey('backupUrl'),
                  label: l10n.settingsBackupAgentUrlLabel,
                  hintText: l10n.settingsBackupAgentUrlPlaceholder,
                  icon: Symbols.link_rounded,
                  clearTooltip: l10n.cdClearBackupUrl,
                  initialValue: vm.backupUrl,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  errorText: vm.backupUrl.trim().isNotEmpty && !vm.urlValid
                      ? l10n.settingsBackupUrlError
                      : null,
                  onChanged: vm.setBackupAgentUrl,
                ),
                ClearableTextField(
                  key: const ValueKey('backupApiKey'),
                  label: l10n.settingsBackupApiKeyLabel,
                  hintText: l10n.settingsBackupApiKeyPlaceholder,
                  icon: Symbols.key_rounded,
                  clearTooltip: l10n.cdClearApiKey,
                  initialValue: vm.apiKey,
                  obscureText: true,
                  enabled: vm.urlValid,
                  textInputAction: TextInputAction.done,
                  errorText: vm.urlValid && !vm.apiKeyValid
                      ? l10n.settingsBackupApiKeyError
                      : null,
                  onChanged: vm.setBackupApiKey,
                ),
                FilledButton.tonalIcon(
                  onPressed: vm.canPing ? vm.ping.execute : null,
                  icon: pinging
                      ? const SizedBox.square(
                          dimension: spinnerSize,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.testConnection),
                  label: Text(l10n.settingsBackupTestConnection),
                ),
                _PingStatusRow(state: vm.pingState),
                const Divider(height: 1),
                Row(
                  children: [
                    Expanded(
                      child: SectionTitle(l10n.settingsBackupStatsSection),
                    ),
                    IconButton(
                      tooltip: l10n.settingsBackupStatsReload,
                      onPressed: vm.canReloadStats
                          ? vm.reloadStats.execute
                          : null,
                      icon: statsLoading
                          ? const SizedBox.square(
                              dimension: spinnerSize,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(AppIcons.reload),
                    ),
                  ],
                ),
                _StatsGrid(state: vm.statsState),
                const Divider(height: 1),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: vm.canBackup
                          ? () => _runBackup(context)
                          : null,
                      icon: const Icon(AppIcons.backup),
                      label: Text(l10n.settingsBackupRun),
                    ),
                    OutlinedButton.icon(
                      onPressed: vm.canRestore
                          ? () => _runRestore(context)
                          : null,
                      icon: const Icon(AppIcons.restore),
                      label: Text(l10n.settingsRestoreRun),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The connection test outcome: an icon and a line of text.
class _PingStatusRow extends StatelessWidget {
  const _PingStatusRow({required this.state});

  final PingState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (IconData icon, Color color, String text) = switch (state) {
      PingIdle() || PingLoading() => (
        Symbols.circle_rounded,
        scheme.outline,
        l10n.settingsBackupPingNotExecuted,
      ),
      PingSuccess(:final timestamp) => (
        AppIcons.statusOk,
        StatusColors.of(context).ok,
        l10n.settingsBackupPingOk(timestamp),
      ),
      PingFailure(:final error) => (
        AppIcons.statusError,
        scheme.error,
        l10n.settingsBackupPingError(backupErrorMessage(l10n, error)),
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(icon, size: 20, color: color, fill: 1),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// The five remote row counts in a grid of columns at least
/// [minTileWidth] wide (3 + 2 on a phone, 5 in a row when wide), then the
/// loading or error line.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.state});

  final DashboardStatsState state;

  static const double minTileWidth = 84;
  static const int maxColumns = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final stats = switch (state) {
      StatsSuccess(:final stats) => stats,
      _ => null,
    };
    final tiles = [
      (
        AppIcons.vehicles,
        l10n.settingsBackupStatsLabelVehicles,
        stats?.vehicles,
      ),
      (AppIcons.refuels, l10n.settingsBackupStatsLabelRefuels, stats?.refuels),
      (
        AppIcons.services,
        l10n.settingsBackupStatsLabelServices,
        stats?.services,
      ),
      (
        AppIcons.serviceTypes,
        l10n.settingsBackupStatsLabelServiceTypes,
        stats?.serviceTypes,
      ),
      (
        AppIcons.reminders,
        l10n.settingsBackupStatsLabelServiceReminders,
        stats?.serviceReminders,
      ),
    ];
    final message = switch (state) {
      StatsLoading() => (l10n.settingsBackupStatsLoading, null),
      StatsFailure(:final error) => (
        l10n.settingsBackupStatsError(backupErrorMessage(l10n, error)),
        theme.colorScheme.error,
      ),
      StatsIdle() || StatsSuccess() => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.sm;
            final width = constraints.maxWidth;
            final columns = ((width + gap) / (minTileWidth + gap))
                .floor()
                .clamp(1, maxColumns);
            final tileWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (icon, label, value) in tiles)
                  SizedBox(
                    width: tileWidth,
                    child: _StatTile(icon: icon, label: label, value: value),
                  ),
              ],
            );
          },
        ),
        if (message case (final text, final color))
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color ?? theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// One remote count: icon over the value over the label. [value] is
/// `null` until the stats load, shown as a muted 0.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.label, this.value});

  final IconData icon;
  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = value == null;
    return Card.outlined(
      margin: EdgeInsets.zero,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.md,
          ),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              Icon(icon, size: 20, color: scheme.onSurfaceVariant),
              Text(
                '${value ?? 0}',
                style: AppTextStyles.figureMedium.copyWith(
                  color: muted ? scheme.outline : scheme.onSurface,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
