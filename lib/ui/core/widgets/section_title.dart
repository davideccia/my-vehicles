import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// The title of a section inside a screen (Settings: Lingua, Tema, Backup).
///
/// `titleSmall` in `primary`, inset by [AppSpacing.sm], announced as a
/// heading (`docs/07-design-system.md` §6.11).
class SectionTitle extends StatelessWidget {
  /// Creates a section title showing [text].
  const SectionTitle(this.text, {super.key});

  /// The title.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
