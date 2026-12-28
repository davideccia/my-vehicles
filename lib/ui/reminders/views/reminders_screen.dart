import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/primary_action.dart';
import '../view_models/reminders_view_model.dart';

/// The Promemoria sub-screen of the Manutenzioni tab (`docs/04-ui.md` §1.3).
/// Placeholder until Step 4.14.
class RemindersScreen extends StatelessWidget {
  /// Creates the Promemoria screen driven by [viewModel].
  const RemindersScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final RemindersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // TODO(Step 4.14): open the add form.
      floatingActionButton: PrimaryActionFab(
        icon: AppIcons.add,
        label: l10n.actionAddServiceReminder,
        onPressed: () {},
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            leading: IconButton(
              icon: const BackButtonIcon(),
              tooltip: l10n.cdBack,
              onPressed: context.pop,
            ),
            title: Semantics(
              header: true,
              child: Text(l10n.navServiceReminders),
            ),
          ),
        ],
      ),
    );
  }
}
