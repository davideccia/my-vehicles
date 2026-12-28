import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../routing/routes.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/primary_action.dart';
import '../view_models/services_view_model.dart';

/// The Manutenzioni tab (`docs/04-ui.md` §2). Placeholder until Step 4.14.
class ServicesScreen extends StatelessWidget {
  /// Creates the Manutenzioni screen driven by [viewModel].
  const ServicesScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final ServicesViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // TODO(Step 4.14): open the add form.
      floatingActionButton: PrimaryActionFab(
        icon: AppIcons.add,
        label: l10n.actionAddService,
        onPressed: () {},
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: Semantics(header: true, child: Text(l10n.navServices)),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => context.go(Routes.serviceTypes),
                      icon: const Icon(AppIcons.serviceTypes),
                      label: Text(l10n.navServiceTypes),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => context.go(Routes.serviceReminders),
                      icon: const Icon(AppIcons.reminders),
                      label: Text(l10n.navServiceReminders),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
