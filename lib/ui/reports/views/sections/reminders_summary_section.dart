import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/report_results.dart';
import '../../../../domain/models/report_section.dart';
import '../../../../domain/reminder_progress.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/reminder_texts.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../../../core/widgets/reminder_status_chip.dart';
import '../../../core/widgets/service_type_icon_tile.dart';
import '../report_icons.dart';
import '../widgets/report_labels.dart';
import '../widgets/report_row.dart';
import '../widgets/report_section_card.dart';

/// Promemoria: status chips (overdue, due soon, or Tutti in regola) with "su
/// N", the next reminder due (type tile · type · vehicle · the distance of
/// its most urgent threshold, "Mancano X km" or "Mancano N giorni", in its
/// status colour), then the "Vedi promemoria ›" link calling
/// [onSeeReminders].
///
/// Empty: "Nessun promemoria", "… per questo veicolo" for one vehicle.
class RemindersSummarySection extends StatelessWidget {
  /// Creates the section for [section].
  const RemindersSummarySection({
    required this.section,
    required this.allVehicles,
    required this.onSeeReminders,
    super.key,
  });

  /// The reminders summary.
  final ReportSection<RemindersSummary> section;

  /// Whether the report covers every vehicle or one.
  final bool allVehicles;

  /// Opens the Reminders screen (its own filter untouched).
  final VoidCallback onSeeReminders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReportSectionCard(
      icon: ReportIcons.reminders,
      title: l10n.reportsRemindersTitle,
      child: switch (section) {
        SectionReady(:final data) => _Summary(
          summary: data,
          onSeeReminders: onSeeReminders,
        ),
        SectionEmpty() || SectionInsufficient() => ReportEmptyLine(
          allVehicles
              ? l10n.reportsNoReminders
              : l10n.reportsNoRemindersVehicle,
        ),
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.onSeeReminders});

  final RemindersSummary summary;
  final VoidCallback onSeeReminders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final allOk = summary.overdueCount == 0 && summary.dueSoonCount == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (summary.overdueCount > 0)
              _StatusCountChip(
                status: ReminderStatus.overdue,
                label: l10n.reportsOverdueCount(summary.overdueCount),
              ),
            if (summary.dueSoonCount > 0)
              _StatusCountChip(
                status: ReminderStatus.dueSoon,
                label: l10n.reportsDueSoonCount(summary.dueSoonCount),
              ),
            if (allOk)
              _StatusCountChip(
                status: ReminderStatus.ok,
                label: l10n.reportsAllUpToDate,
              ),
            Text(
              l10n.reportsOutOf(context.formatters.count(summary.total)),
              style: theme.mutedCaption,
            ),
          ],
        ),
        if (summary.next case final next?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: _NextReminder(next),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: onSeeReminders,
            iconAlignment: IconAlignment.end,
            icon: const Icon(ReportIcons.chevron, size: AppIconSize.dense),
            label: Text(l10n.reportsSeeReminders),
          ),
        ),
      ],
    );
  }
}

/// A 28dp status chip with a filled icon and a count: overdue on
/// `errorContainer`, due soon on `warningContainer`, all OK on
/// `okContainer`.
class _StatusCountChip extends StatelessWidget {
  const _StatusCountChip({required this.status, required this.label});

  /// The chip's minimum height.
  static const double minHeight = 28;

  final ReminderStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = reminderStatusColors(context, status);
    return Container(
      constraints: const BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.container,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(
            reminderStatusIcon(status),
            size: AppIconSize.chip,
            fill: 1,
            color: colors.onContainer,
          ),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colors.onContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// The next reminder due: type tile, "Prossimo", type · vehicle, and the
/// distance of the threshold that makes it urgent (km or time, see
/// [urgentThreshold]) in the status colour (with `schedule` when due soon).
class _NextReminder extends StatelessWidget {
  const _NextReminder(this.next);

  final ReminderWithProgress next;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final status = next.progress.status;
    final accent = reminderStatusColors(context, status).accent;
    final type = serviceTypeName(l10n, next.type);
    final vehicle = ReportVehicleLabels.of(context, next.vehicle);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          ServiceTypeIconTile(iconKey: next.type?.icon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.reportsNextReminder,
                  style: theme.textTheme.labelMedium?.copyWith(color: muted),
                ),
                Text(
                  l10n.reportsDotSeparated(type, vehicle),
                  style: theme.textTheme.bodyMedium,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    if (status == ReminderStatus.dueSoon)
                      Icon(
                        reminderStatusIcon(status),
                        size: ReminderStatusChip.iconSize,
                        fill: 1,
                        color: accent,
                      ),
                    Flexible(
                      child: Text(
                        switch (urgentThreshold(next.progress)) {
                          final threshold? => thresholdDistanceText(
                            l10n,
                            threshold,
                          ),
                          null => '',
                        },
                        style: AppTextStyles.figureSmall.copyWith(
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
