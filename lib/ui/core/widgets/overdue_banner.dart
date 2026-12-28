import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';

/// The banner on top of a reminder list when at least one reminder is
/// overdue (`docs/07-design-system.md` §6.4): an `errorContainer` card with
/// the `error` icon and `reminderOverdueAlertBanner`. Used by the
/// Reminders list, the Services supporting pane and Reports.
class OverdueBanner extends StatelessWidget {
  /// Creates the overdue banner.
  const OverdueBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: AppRadius.lgAll,
        ),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Icon(
              AppIcons.statusOverdue,
              fill: 1,
              color: scheme.onErrorContainer,
            ),
            Expanded(
              child: Text(
                context.l10n.reminderOverdueAlertBanner,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
