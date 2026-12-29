import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../themes/dimens.dart';

/// What a list shows when it has nothing to show
/// (`docs/07-design-system.md` §6.7).
///
/// A centred column, at most [maxWidth] wide: a 96dp `secondaryContainer`
/// circle with the feature [icon], the [message] in `titleMedium` and, when
/// [actionLabel] and [onAction] are both given, a tonal button (`add`
/// unless [actionIcon] says otherwise). The
/// list's FAB is hidden while it is empty, so the action is shown once.
///
/// For a filter that matches nothing, leave the action out. For the first
/// run (no vehicles) pass the brand symbol as [illustration] and set
/// [primaryAction] for a filled button.
class EmptyState extends StatelessWidget {
  /// Creates an empty state for a list of [icon] things.
  const EmptyState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.illustration,
    this.primaryAction = false,
    this.actionIcon = AppIcons.add,
    super.key,
  });

  /// The maximum width of the column.
  static const double maxWidth = 320;

  /// The diameter of the icon circle.
  static const double circleSize = 96;

  /// The size of the feature icon inside the circle.
  static const double iconSize = 40;

  /// The feature icon, e.g. `AppIcons.refuels`.
  final IconData icon;

  /// The list's empty message, e.g. "Nessun rifornimento aggiunto".
  final String message;

  /// The add button's label, e.g. "Aggiungi rifornimento".
  final String? actionLabel;

  /// Called when the add button is pressed.
  final VoidCallback? onAction;

  /// Replaces the icon circle (the brand symbol on first run).
  final Widget? illustration;

  /// Whether the button is a `FilledButton` instead of a tonal one.
  final bool primaryAction;

  /// The button's icon; `add` unless the action goes elsewhere (e.g.
  /// Report's "Vai ai veicoli").
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = actionLabel;
    final action = onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              illustration ??
                  ExcludeSemantics(
                    child: Container(
                      width: circleSize,
                      height: circleSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: iconSize,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                message,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (label != null && action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                if (primaryAction)
                  FilledButton.icon(
                    onPressed: action,
                    icon: Icon(actionIcon),
                    label: Text(label),
                  )
                else
                  FilledButton.tonalIcon(
                    onPressed: action,
                    icon: Icon(actionIcon),
                    label: Text(label),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
