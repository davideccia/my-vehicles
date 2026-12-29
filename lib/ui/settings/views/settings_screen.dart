import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_theme_mode.dart';
import '../../../utils/result.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/themes/typography.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/content_layout.dart';
import '../../core/widgets/labeled_dropdown.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/secret_tap_detector.dart';
import '../../core/widgets/section_title.dart';
import '../../core/widgets/snack_bars.dart';
import '../../core/widgets/toggle_row.dart';
import '../view_models/settings_view_model.dart';
import 'backup_section.dart';
import 'seed_confirm_dialog.dart';

/// The Impostazioni tab: language, theme, notifications (where supported),
/// the backup section and the version footer.
///
/// Tapping the title 5 times opens the demo-data dialog (a hidden gesture,
/// not a control). One column on compact and medium (centred, max
/// [AppContentWidth.medium]); from expanded, two columns: Lingua + Tema +
/// Notifiche + footer | Backup, max [AppContentWidth.twoColumn]. No primary
/// action. A setting that cannot be stored is reported in a snackbar.
class SettingsScreen extends StatefulWidget {
  /// Creates the Impostazioni screen over [viewModel].
  const SettingsScreen({required this.viewModel, super.key});

  /// The Settings ViewModel.
  final SettingsViewModel viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SettingsViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_reportSaveFailure);
  }

  @override
  void didUpdateWidget(SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewModel != widget.viewModel) {
      oldWidget.viewModel.removeListener(_reportSaveFailure);
      widget.viewModel.addListener(_reportSaveFailure);
    }
  }

  @override
  void dispose() {
    viewModel.removeListener(_reportSaveFailure);
    super.dispose();
  }

  void _reportSaveFailure() {
    if (!viewModel.saveFailed || !mounted) return;
    viewModel.clearSaveFailed();
    showMessageSnackBar(context, context.l10n.errorSettingsSave);
  }

  Future<void> _confirmSeed(BuildContext context) async {
    final confirmed = await showSeedConfirmDialog(context);
    if (confirmed != true) return;
    await viewModel.seedDemoData.execute();
    if (viewModel.seedDemoData.error && context.mounted) {
      showMessageSnackBar(context, context.l10n.errorUnknown);
      viewModel.seedDemoData.clearResult();
    }
  }

  @override
  Widget build(BuildContext context) {
    final layout = ContentLayout.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // The window margin plus any side system inset (landscape cutouts).
    final margin = layout.margin;
    final twoColumns = layout.expanded;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: SecretTapDetector(
              onTriggered: () => _confirmSeed(context),
              child: Semantics(
                header: true,
                child: Text(context.l10n.navSettings),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              if (!viewModel.loaded) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingState(),
                );
              }
              return SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  margin,
                  AppSpacing.sm,
                  margin,
                  AppSpacing.xl + bottomInset,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: twoColumns
                            ? AppContentWidth.twoColumn
                            : AppContentWidth.medium,
                      ),
                      child: twoColumns
                          ? _TwoColumns(
                              viewModel: viewModel,
                              gutter: margin - layout.sideInset,
                            )
                          : _OneColumn(viewModel: viewModel),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OneColumn extends StatelessWidget {
  const _OneColumn({required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xl,
    children: [
      _LanguageSection(viewModel: viewModel),
      _ThemeSection(viewModel: viewModel),
      if (viewModel.notificationsSupported)
        _NotificationsSection(viewModel: viewModel),
      BackupSection(viewModel: viewModel),
      _VersionFooter(viewModel: viewModel),
    ],
  );
}

class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.viewModel, required this.gutter});

  final SettingsViewModel viewModel;
  final double gutter;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: gutter,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xl,
          children: [
            _LanguageSection(viewModel: viewModel),
            _ThemeSection(viewModel: viewModel),
            if (viewModel.notificationsSupported)
              _NotificationsSection(viewModel: viewModel),
            _VersionFooter(viewModel: viewModel),
          ],
        ),
      ),
      Expanded(child: BackupSection(viewModel: viewModel)),
    ],
  );
}

class _LanguageSection extends StatelessWidget {
  const _LanguageSection({required this.viewModel});

  final SettingsViewModel viewModel;

  /// Language names are native, never translated.
  static const _languages = [('it', 'Italiano'), ('en', 'English')];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      SectionTitle(context.l10n.settingsLanguageSection),
      LabeledDropdown<String>(
        options: [
          for (final (tag, name) in _languages)
            DropdownOption(
              value: tag,
              label: name,
              leading: const Icon(Symbols.language_rounded),
            ),
        ],
        selected: viewModel.locale,
        onSelected: viewModel.setLocale.execute,
      ),
    ],
  );
}

class _ThemeSection extends StatelessWidget {
  const _ThemeSection({required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ButtonSegment<AppThemeMode> segment(
      AppThemeMode mode,
      IconData icon,
      String label,
    ) => ButtonSegment(
      value: mode,
      icon: Icon(icon),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SectionTitle(l10n.settingsThemeSection),
        SegmentedButton<AppThemeMode>(
          segments: [
            segment(
              AppThemeMode.system,
              Symbols.contrast_rounded,
              l10n.themeModeSystem,
            ),
            segment(
              AppThemeMode.light,
              Symbols.light_mode_rounded,
              l10n.themeModeLight,
            ),
            segment(
              AppThemeMode.dark,
              Symbols.dark_mode_rounded,
              l10n.themeModeDark,
            ),
          ],
          selected: {viewModel.themeMode},
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              viewModel.setThemeMode.execute(selection.single),
        ),
      ],
    );
  }
}

/// The overdue reminder notifications switch.
///
/// Turning it on asks the OS permission; while the request runs the switch
/// is disabled. When the permission is denied nothing is stored, so the
/// switch stays off, and a snackbar points to the system settings. A
/// failure is reported by the screen as a setting that could not be saved.
class _NotificationsSection extends StatelessWidget {
  const _NotificationsSection({required this.viewModel});

  final SettingsViewModel viewModel;

  Future<void> _toggle(BuildContext context, bool enabled) async {
    final result = await viewModel.setNotificationsEnabled.run(enabled);
    // Errors are reported as a failed save by the screen.
    final denied =
        enabled &&
        switch (result) {
          Ok(:final value) => !value,
          Error() => false,
        };
    if (denied && context.mounted) {
      showMessageSnackBar(context, context.l10n.settingsNotificationsDenied);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final command = viewModel.setNotificationsEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        SectionTitle(l10n.settingsNotificationsSection),
        Card(
          clipBehavior: Clip.antiAlias,
          child: ListenableBuilder(
            listenable: command,
            builder: (context, _) => ToggleRow(
              label: l10n.settingsNotificationsOverdue,
              subtitle: l10n.settingsNotificationsOverdueHint,
              icon: Symbols.notifications_rounded,
              value: viewModel.notificationsEnabled,
              enabled: !command.running,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
              ),
              onChanged: (enabled) => _toggle(context, enabled),
            ),
          ),
        ),
      ],
    );
  }
}

/// The brand lockup and "Versione 1.0.0 (schema 6)". The schema is
/// always shown; a version the platform cannot tell shows as
/// [unknownVersion].
class _VersionFooter extends StatelessWidget {
  const _VersionFooter({required this.viewModel});

  final SettingsViewModel viewModel;

  /// Shown in place of an unknown version (not a word, so not localized).
  static const unknownVersion = '–';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = viewModel.appInfo;
    return Column(
      spacing: AppSpacing.xs,
      children: [
        const BrandLockup(height: 24),
        Text(
          context.l10n.settingsVersion(
            info.version ?? unknownVersion,
            info.backupSchemaVersion,
          ),
          textAlign: TextAlign.center,
          style: AppTextStyles.tabular(theme.textTheme.bodySmall!)
              .copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
