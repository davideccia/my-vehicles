import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'config/dependencies.dart';

void main() {
  runApp(
    MultiProvider(providers: providersLocal(), child: const MyVehiclesApp()),
  );
}

/// The app root. Theme, localization and the router (`MaterialApp.router`)
/// arrive in phases 3 and 4; until then it shows a placeholder.
class MyVehiclesApp extends StatelessWidget {
  /// Creates the app root.
  const MyVehiclesApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'My Vehicles',
    home: Scaffold(body: Center(child: Text('My Vehicles'))),
  );
}
