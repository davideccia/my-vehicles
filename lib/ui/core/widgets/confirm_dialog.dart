import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// How a [ConfirmDialog] draws its confirm button
/// (`docs/07-design-system.md` §6.9).
enum ConfirmStyle {
  /// A `TextButton` in the `error` colour (Elimina, Reimposta).
  destructiveText,

  /// A `FilledButton` (Ripristina dati).
  filled,
}

/// The shared look of the confirm dialogs (delete, restore, seed): an
/// `error`-tinted [icon] on top, a centred [title], a [message] and the
/// actions Annulla + [confirmLabel].
///
/// Pops `true` on confirm and `false` on cancel; the barrier, back and `Esc`
/// pop `null`. The concrete dialogs (`DeleteConfirmationDialog`, ...) fix the
/// texts; show them with their `show...Dialog` helpers.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.confirmStyle = ConfirmStyle.destructiveText,
  });

  /// The glyph above the title, drawn in `error`.
  final IconData icon;

  /// The dialog title.
  final String title;

  /// The explanation under the title.
  final String message;

  /// The confirm button label.
  final String confirmLabel;

  /// How the confirm button is drawn.
  final ConfirmStyle confirmStyle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    void close(bool confirmed) => Navigator.of(context).pop(confirmed);

    return AlertDialog(
      icon: Icon(icon),
      iconColor: scheme.error,
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => close(false),
          child: Text(context.l10n.actionCancel),
        ),
        switch (confirmStyle) {
          ConfirmStyle.destructiveText => TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: () => close(true),
            child: Text(confirmLabel),
          ),
          ConfirmStyle.filled => FilledButton(
            onPressed: () => close(true),
            child: Text(confirmLabel),
          ),
        },
      ],
    );
  }
}
