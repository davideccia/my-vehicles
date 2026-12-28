import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';

/// The Report tab (`docs/04-ui.md` §2). Placeholder until Step 4.15.
class ReportsScreen extends StatelessWidget {
  /// Creates the Report screen.
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        SliverAppBar.medium(
          title: Semantics(header: true, child: Text(context.l10n.navReports)),
        ),
      ],
    ),
  );
}
