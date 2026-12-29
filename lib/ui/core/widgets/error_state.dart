import 'package:material_ui/material_ui.dart';

import '../app_icons.dart';
import '../themes/dimens.dart';

/// What a list shows when it failed to load
/// (`docs/07-design-system.md` §6.7): a centred `error` icon and the list's
/// loading-error [message] (e.g. `refuelsLoadingError`), both in
/// `onSurfaceVariant`; with [actionLabel] and [onAction], a tonal `refresh`
/// button under them (e.g. Report's "Riprova").
class ErrorState extends StatelessWidget {
  /// Creates an error state showing [message].
  const ErrorState({
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// The icon size.
  static const double iconSize = 40;

  /// The list's loading-error text.
  final String message;

  /// The retry button's label.
  final String? actionLabel;

  /// Called when the retry button is pressed.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final label = actionLabel;
    final action = onAction;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.statusError, size: iconSize, color: muted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: theme.textTheme.bodyLarge?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
            if (label != null && action != null) ...[
              const SizedBox(height: AppSpacing.xl),
              FilledButton.tonalIcon(
                onPressed: action,
                icon: const Icon(AppIcons.reload),
                label: Text(label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
