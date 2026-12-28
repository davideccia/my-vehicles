import 'package:material_ui/material_ui.dart';

import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/widgets/primary_action.dart';
import '../view_models/refuels_view_model.dart';

/// The Rifornimenti tab (`docs/04-ui.md` §2). Placeholder until Step 4.13.
class RefuelsScreen extends StatelessWidget {
  /// Creates the Rifornimenti screen driven by [viewModel].
  const RefuelsScreen({required this.viewModel, super.key});

  /// The screen's state and commands.
  final RefuelsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // TODO(Step 4.13): open the add form.
      floatingActionButton: PrimaryActionFab(
        icon: AppIcons.add,
        label: l10n.actionAddRefuel,
        onPressed: () {},
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar.medium(
            title: Semantics(header: true, child: Text(l10n.navRefuels)),
          ),
        ],
      ),
    );
  }
}
