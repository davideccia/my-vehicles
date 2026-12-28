import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle_service.dart';
import '../../../routing/routes.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/content_layout.dart';
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/list_slivers.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/overdue_banner.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/snack_bars.dart';
import '../../core/widgets/vehicle_filter_chips.dart';
import '../../reminders/view_models/reminders_view_model.dart';
import '../../reminders/views/reminder_card.dart';
import '../view_models/services_view_model.dart';
import 'service_card.dart';
import 'service_form.dart';

/// The Manutenzioni tab (`docs/04-ui.md` §2.3, `docs/07-design-system.md`
/// §6.1, §6.2, §7).
///
/// Medium app bar; vehicle filter chips (the services filter, independent
/// of the reminders one); Tipologie and Promemoria entry buttons, the
/// latter with a badge counting overdue reminders; the services a page at
/// a time. From [AppBreakpoints.expanded] a 360dp supporting pane on the
/// right summarises the reminders, overdue first, with links to Promemoria
/// and Tipologie.
///
/// A new service starts on the filtered vehicle.
///
/// The badge and the pane read [remindersViewModel] (all vehicles, built
/// with `loadAllPages`, since both need the full set); without one they are
/// left out.
///
/// With no vehicle the list offers to add one (`07` §6.7); with no service
/// type it points to Tipologie, since a service needs both.
class ServicesScreen extends StatefulWidget {
  /// Creates the Manutenzioni screen driven by [viewModel], with the
  /// reminder summary from [remindersViewModel] when given.
  const ServicesScreen({
    required this.viewModel,
    this.remindersViewModel,
    super.key,
  });

  /// The screen's state and commands.
  final ServicesViewModel viewModel;

  /// The reminders behind the overdue badge and the supporting pane.
  final RemindersViewModel? remindersViewModel;

  /// The width of the reminders supporting pane
  /// (`docs/07-design-system.md` §7).
  static const double paneWidth = 360;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  ServicesViewModel get _vm => widget.viewModel;

  /// Opens the add form, or the Tipologie screen while no service type
  /// exists (the form could not be submitted without one).
  Future<void> _add() async {
    if (_vm.serviceTypes.isEmpty) return _openServiceTypes();
    await _openForm();
  }

  Future<void> _openForm([VehicleService? service]) => showServiceForm(
    context,
    vehicles: _vm.allVehicles,
    serviceTypes: _vm.serviceTypes,
    service: service,
    vehicleId: _vm.vehicleFilter,
    onSubmit: service == null ? _vm.add.run : _vm.edit.run,
  );

  void _openServiceTypes() => context.go(Routes.serviceTypes);

  Future<void> _delete(VehicleService service) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await _vm.delete.execute(service.id);
    if (!mounted || _vm.delete.result is! Error) return;
    showMessageSnackBar(context, context.l10n.errorUnknown);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reminders = widget.remindersViewModel;
    final showPane = ContentLayout.of(context).expanded;
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, ?reminders]),
      builder: (context, _) {
        final state = _ListState.of(_vm);
        final list = ContentInset(
          builder: (context, inset) => _list(context, state, inset),
        );
        return Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: l10n.actionAddService,
            onPressed: _add,
            visible: state.showsFab,
          ),
          body: showPane
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: list),
                    SizedBox(
                      width: ServicesScreen.paneWidth,
                      child: _RemindersPane(viewModel: reminders),
                    ),
                  ],
                )
              : list,
        );
      },
    );
  }

  Widget _list(BuildContext context, _ListState state, double inset) {
    final l10n = context.l10n;
    final overdue = widget.remindersViewModel?.overdueCount ?? 0;
    return CustomScrollView(
      slivers: [
        SliverAppBar.medium(
          title: Semantics(header: true, child: Text(l10n.navServices)),
        ),
        if (_vm.allVehicles.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: inset - AppSpacing.lg),
            sliver: SliverToBoxAdapter(
              child: VehicleFilterChips(
                vehicles: _vm.allVehicles,
                selectedVehicleId: _vm.vehicleFilter,
                onSelected: _vm.setVehicleFilter,
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            inset,
            AppSpacing.md,
            inset,
            AppSpacing.xs,
          ),
          sliver: SliverToBoxAdapter(
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _openServiceTypes,
                    icon: const Icon(AppIcons.serviceTypes),
                    label: Text(
                      l10n.navServiceTypes,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => context.go(Routes.serviceReminders),
                    icon: const Icon(AppIcons.reminders),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.sm,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.navServiceReminders,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (overdue > 0) Badge.count(count: overdue),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _content(context, state, inset),
      ],
    );
  }

  Widget _content(BuildContext context, _ListState state, double inset) {
    final l10n = context.l10n;
    final services = _vm.services;
    return switch (state) {
      _ListState.error => StateSliver(
        child: ErrorState(message: l10n.servicesLoadingError),
      ),
      _ListState.loading => const StateSliver(child: LoadingState()),
      _ListState.noVehicles => StateSliver(
        child: EmptyState(
          icon: AppIcons.vehicles,
          illustration: const BrandSymbol(size: 88),
          message: l10n.vehiclesEmpty,
          actionLabel: l10n.actionAddVehicle,
          onAction: () => context.go(Routes.vehicles),
          primaryAction: true,
        ),
      ),
      _ListState.noServiceTypes => StateSliver(
        child: EmptyState(
          icon: AppIcons.serviceTypes,
          message: l10n.serviceTypesEmpty,
          actionLabel: l10n.actionAddServiceType,
          onAction: _openServiceTypes,
        ),
      ),
      _ListState.empty => StateSliver(
        child: EmptyState(
          icon: AppIcons.services,
          message: l10n.servicesEmpty,
          actionLabel: l10n.actionAddService,
          onAction: _openForm,
        ),
      ),
      _ListState.filteredEmpty => StateSliver(
        child: EmptyState(icon: AppIcons.services, message: l10n.servicesEmpty),
      ),
      _ListState.list => PagedSliverList(
        padding: EdgeInsets.fromLTRB(
          inset,
          AppSpacing.md,
          inset,
          ContentLayout.of(context).listBottom(context),
        ),
        itemCount: services.length,
        hasMore: _vm.hasMore,
        onLoadMore: _vm.loadMore,
        itemBuilder: (context, index) {
          final service = services[index];
          return ServiceCard(
            key: ValueKey(service.id),
            service: service,
            vehicle: _vm.vehicleById[service.vehicleId],
            serviceType: _vm.typeById[service.vehicleServiceTypeId],
            onEdit: () => _openForm(service),
            onDelete: () => _delete(service),
          );
        },
      ),
    };
  }
}

/// What the screen shows under the entry buttons.
enum _ListState {
  error,
  loading,

  /// No vehicle exists: a service needs one, so offer to add a vehicle.
  noVehicles,

  /// No service and no service type: a service needs a type, so point to
  /// Tipologie.
  noServiceTypes,

  /// No service at all.
  empty,

  /// The filtered vehicle has no services (no add button: the FAB stays).
  filteredEmpty,
  list;

  static _ListState of(ServicesViewModel vm) {
    if (vm.error != null ||
        vm.vehiclesError != null ||
        vm.serviceTypesError != null) {
      return error;
    }
    if (vm.loading || vm.vehiclesLoading || vm.serviceTypesLoading) {
      return loading;
    }
    if (vm.allVehicles.isEmpty) return noVehicles;
    if (vm.services.isNotEmpty) return list;
    if (vm.vehicleFilter != null) return filteredEmpty;
    return vm.serviceTypes.isEmpty ? noServiceTypes : empty;
  }

  /// The empty states carry their action themselves (`07` §6.5).
  bool get showsFab => this == list || this == filteredEmpty;
}

/// The reminders summary beside the services list on expanded windows
/// (`docs/07-design-system.md` §7): the overdue banner, the reminders most
/// urgent first, and links to Promemoria and Tipologie.
class _RemindersPane extends StatelessWidget {
  const _RemindersPane({required this.viewModel});

  final RemindersViewModel? viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewModel = this.viewModel;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final Widget? status = switch (viewModel) {
      null => null,
      _ when viewModel.error != null => Text(
        l10n.serviceRemindersLoadingError,
        style: muted,
      ),
      _ when viewModel.loading => const LoadingState.footer(),
      _ when viewModel.reminders.isEmpty => Text(
        l10n.serviceRemindersEmpty,
        style: muted,
      ),
      _ => null,
    };
    void openReminders() => context.go(Routes.serviceReminders);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: BorderDirectional(
          start: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: ListView(
        // The pane sits at the window's end edge: keep it off the system
        // bars and cutouts on every side.
        padding:
            MediaQuery.paddingOf(context) + const EdgeInsets.all(AppSpacing.xl),
        children: [
          // The link moves under the title when both do not fit (large
          // text).
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.navServiceReminders,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: openReminders,
                child: Text(l10n.actionManageServiceReminders),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (viewModel != null && viewModel.anyOverdue) ...[
            const OverdueBanner(),
            const SizedBox(height: AppSpacing.md),
          ],
          ?status,
          if (viewModel != null && status == null)
            for (final reminder in viewModel.remindersByUrgency)
              Padding(
                key: ValueKey(reminder.id),
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ReminderSummaryCard(
                  reminder: reminder,
                  progress: viewModel.progressFor(reminder),
                  vehicle: viewModel.vehicleById[reminder.vehicleId],
                  serviceType:
                      viewModel.typeById[reminder.vehicleServiceTypeId],
                  onTap: openReminders,
                ),
              ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => context.go(Routes.serviceTypes),
              icon: const Icon(AppIcons.serviceTypes),
              label: Text(l10n.actionManageServiceTypes),
            ),
          ),
        ],
      ),
    );
  }
}
