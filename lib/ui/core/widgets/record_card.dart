import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../themes/typography.dart';

/// The card every list record sits in: vehicles, refuels, services, service
/// types and reminders (`docs/07-design-system.md` §6.2, decision 3).
///
/// The whole card is a button that edits the record ([onEdit], announced
/// with [editLabel], e.g. `cdEditRefuel`); a trailing `more_vert` button
/// opens a menu with Modifica and Elimina (in `error`). [onDelete] only
/// reports the choice: the screen shows the delete confirmation.
///
/// Header anatomy: [leading] (40dp `VehicleAvatar` or
/// `ServiceTypeIconTile`) · [title] in `titleMedium` over [subtitle] in
/// `bodySmall onSurfaceVariant` · the key [figure] (weight 600, tabular,
/// end-aligned) over an optional [secondaryFigure]. Extra rows (stat
/// strip, place, tank gauge, reminder progress) go in [children], under the
/// header. [borderColor] replaces the outline (overdue reminders: `error`).
class RecordCard extends StatelessWidget {
  /// Creates a record card.
  const RecordCard({
    required this.title,
    required this.onEdit,
    required this.onDelete,
    required this.editLabel,
    this.leading,
    this.subtitle,
    this.figure,
    this.secondaryFigure,
    this.children = const [],
    this.borderColor,
    super.key,
  });

  /// The leading 40dp visual.
  final Widget? leading;

  /// The record's name; text inherits `titleMedium`.
  final Widget title;

  /// The line under the title; text inherits `bodySmall onSurfaceVariant`.
  final Widget? subtitle;

  /// The key figure at the end of the header, e.g. `€58,02`.
  final String? figure;

  /// A figure under [figure], e.g. `32,40 L` or a date.
  final String? secondaryFigure;

  /// Rows under the header.
  final List<Widget> children;

  /// Called when the card or the menu's Modifica is tapped.
  final VoidCallback onEdit;

  /// Called when the menu's Elimina is tapped.
  final VoidCallback onDelete;

  /// The accessible name of the card's edit action, e.g. "Modifica
  /// rifornimento".
  final String editLabel;

  /// The card outline colour, or null for the theme's `outlineVariant`.
  final Color? borderColor;

  /// The largest share of the header width the figures take; beyond it
  /// they scale down.
  static const double maxFigureFraction = 0.4;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final border = borderColor;
    final figureText = figure;
    final secondary = secondaryFigure;
    return Card(
      shape: border == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: AppRadius.lgAll,
              side: BorderSide(color: border),
            ),
      child: Semantics(
        button: true,
        label: editLabel,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              top: AppSpacing.lg,
              bottom: AppSpacing.lg,
              end: AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => Row(
                    children: [
                      if (leading case final leading?) ...[
                        leading,
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DefaultTextStyle.merge(
                              style: text.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              child: title,
                            ),
                            if (subtitle case final subtitle?)
                              DefaultTextStyle.merge(
                                style: text.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                                child: subtitle,
                              ),
                          ],
                        ),
                      ),
                      if (figureText != null || secondary != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        // The title keeps priority: the figures get at most
                        // [maxFigureFraction] of the header and scale down
                        // to fit it (large text on narrow phones), so
                        // amounts never break mid-number.
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: constraints.maxWidth * maxFigureFraction,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (figureText != null)
                                _Figure(
                                  figureText,
                                  style: AppTextStyles.figureMedium,
                                ),
                              if (secondary != null)
                                _Figure(
                                  secondary,
                                  style: AppTextStyles.tabular(text.bodySmall!)
                                      .copyWith(color: scheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                      ],
                      _RecordMenu(onEdit: onEdit, onDelete: onDelete),
                    ],
                  ),
                ),
                if (children.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: AppSpacing.md,
                      end: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.sm,
                      children: children,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One end-aligned figure line, scaled down when it does not fit.
class _Figure extends StatelessWidget {
  const _Figure(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerEnd,
    child: Text(text, style: style, maxLines: 1, textAlign: TextAlign.end),
  );
}

/// The `⋮` button and its Modifica / Elimina menu.
class _RecordMenu extends StatelessWidget {
  const _RecordMenu({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(AppIcons.edit),
          onPressed: onEdit,
          child: Text(l10n.actionEdit),
        ),
        MenuItemButton(
          leadingIcon: Icon(AppIcons.delete, color: error),
          onPressed: onDelete,
          child: Text(l10n.actionDelete, style: TextStyle(color: error)),
        ),
      ],
      builder: (context, controller, _) => IconButton(
        tooltip: l10n.cdMoreActions,
        icon: const Icon(AppIcons.more),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}
