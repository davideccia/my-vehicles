import 'package:material_ui/material_ui.dart';

/// Shows [message] in a snackbar,
/// replacing the one on screen.
///
/// Inside the shell each branch has its own [ScaffoldMessenger], so the
/// snackbar floats in the calling screen's Scaffold, clear of its FAB.
void showMessageSnackBar(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
