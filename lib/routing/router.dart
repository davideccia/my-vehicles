import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../ui/refuels/view_models/refuels_view_model.dart';
import '../ui/refuels/views/refuels_screen.dart';
import '../ui/reminders/view_models/reminders_view_model.dart';
import '../ui/reminders/views/reminders_screen.dart';
import '../ui/reports/view_models/reports_view_model.dart';
import '../ui/reports/views/reports_screen.dart';
import '../ui/service_types/view_models/service_types_view_model.dart';
import '../ui/service_types/views/service_types_screen.dart';
import '../ui/services/view_models/services_view_model.dart';
import '../ui/services/views/services_screen.dart';
import '../ui/settings/view_models/settings_view_model.dart';
import '../ui/settings/views/settings_screen.dart';
import '../ui/shell/views/adaptive_shell.dart';
import '../ui/vehicles/view_models/vehicles_view_model.dart';
import '../ui/vehicles/views/vehicles_screen.dart';
import 'routes.dart';

/// Builds the app router: five tab branches in an [AdaptiveShell]
/// (`docs/04-ui.md` §1), branch `i` = `AppDestination.values[i]`.
///
/// Tipologie and Promemoria are child routes of the Manutenzioni branch, so
/// the navigation bar/rail stays visible on them and back returns to
/// Manutenzioni.
///
/// Each route builder creates its screen's ViewModel from the providers of
/// `providersLocal()` (`context.read`) and passes it to the screen by
/// constructor. [_withViewModel] ties the ViewModel to the route: created
/// once when the route is first built, disposed when the route leaves the
/// tree. Call this once (in `main`) and reuse the result.
GoRouter buildRouter() => GoRouter(
  initialLocation: Routes.initial,
  routes: [
    StatefulShellRoute(
      builder: (context, state, navigationShell) => navigationShell,
      navigatorContainerBuilder: (context, navigationShell, children) =>
          AdaptiveShell(navigationShell: navigationShell, children: children),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.vehicles,
              builder: (context, state) => _withViewModel(
                create: (context) => VehiclesViewModel(
                  vehicleRepository: context.read(),
                  refuelRepository: context.read(),
                  serviceRepository: context.read(),
                ),
                builder: (viewModel) => VehiclesScreen(viewModel: viewModel),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.refuels,
              builder: (context, state) => _withViewModel(
                create: (context) => RefuelsViewModel(
                  refuelRepository: context.read(),
                  vehicleRepository: context.read(),
                  addRefuelUseCase: context.read(),
                ),
                builder: (viewModel) => RefuelsScreen(viewModel: viewModel),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.services,
              builder: (context, state) => _withViewModel(
                create: (context) => ServicesViewModel(
                  serviceRepository: context.read(),
                  vehicleRepository: context.read(),
                  serviceTypeRepository: context.read(),
                  addServiceUseCase: context.read(),
                ),
                builder: (viewModel) => _withViewModel(
                  // All-vehicles reminders for the Promemoria badge and the
                  // expanded supporting pane; the Promemoria sub-route keeps
                  // its own instance with its own vehicle filter. Both need
                  // the full set, so it loads every page.
                  create: (context) =>
                      _remindersViewModel(context, loadAllPages: true),
                  builder: (reminders) => ServicesScreen(
                    viewModel: viewModel,
                    remindersViewModel: reminders,
                  ),
                ),
              ),
              routes: [
                GoRoute(
                  path: Routes.serviceTypesSegment,
                  builder: (context, state) => _withViewModel(
                    create: (context) => ServiceTypesViewModel(
                      serviceTypeRepository: context.read(),
                    ),
                    builder: (viewModel) =>
                        ServiceTypesScreen(viewModel: viewModel),
                  ),
                ),
                GoRoute(
                  path: Routes.serviceRemindersSegment,
                  builder: (context, state) => _withViewModel(
                    create: _remindersViewModel,
                    builder: (viewModel) =>
                        RemindersScreen(viewModel: viewModel),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.reports,
              builder: (context, state) => _withViewModel(
                create: (context) =>
                    ReportsViewModel(reportsRepository: context.read()),
                builder: (viewModel) => ReportsScreen(viewModel: viewModel),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => _withViewModel(
                create: (context) => SettingsViewModel(
                  settingsRepository: context.read(),
                  backupRepository: context.read(),
                  appInfoRepository: context.read(),
                  demoDataRepository: context.read(),
                ),
                builder: (viewModel) => SettingsScreen(viewModel: viewModel),
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);

/// A reminders ViewModel over every vehicle, paged unless [loadAllPages].
RemindersViewModel _remindersViewModel(
  BuildContext context, {
  bool loadAllPages = false,
}) => RemindersViewModel(
  reminderRepository: context.read(),
  vehicleRepository: context.read(),
  serviceTypeRepository: context.read(),
  refuelRepository: context.read(),
  serviceRepository: context.read(),
  loadAllPages: loadAllPages,
);

/// Creates a [T] with [create] the first time the route is built, hands it
/// to [builder], and disposes it when the route is removed.
///
/// The ViewModel lives in a [ChangeNotifierProvider] only for its
/// lifecycle: screens get it by constructor, never with `context.read`.
Widget _withViewModel<T extends ChangeNotifier>({
  required T Function(BuildContext context) create,
  required Widget Function(T viewModel) builder,
}) => ChangeNotifierProvider<T>(
  create: create,
  builder: (context, _) => builder(context.read<T>()),
);
