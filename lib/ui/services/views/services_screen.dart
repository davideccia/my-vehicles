import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/formatters.dart';
import '../../../domain/models/vehicle.dart';
import '../../../domain/models/vehicle_service.dart';
import '../../../domain/models/vehicle_service_type.dart';
import '../../../routing/routes.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/delete_confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/overdue_banner.dart';
import '../../core/widgets/primary_action.dart';
import '../../core/widgets/vehicle_filter_chips.dart';
import '../../reminders/view_models/reminders_view_model.dart';
import '../../reminders/views/reminder_card.dart';
import '../view_models/services_view_model.dart';
import 'list_layout.dart';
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
/// The badge and the pane read [remindersViewModel] (all vehicles); without
/// one they are left out. The screen loads every page of it, since both
/// need the full set (reminders are few).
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

  /// The width of the reminders supporting pane.
  static const double paneWidth = 360;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  ServicesViewModel get _vm => widget.viewModel;

  /// The list length at the last [ServicesViewModel.loadMore] request.
  int? _loadMoreRequestedAt;

  /// The reminders length at the last load-all request.
  int? _remindersRequestedAt;

  @override
  void initState() {
    super.initState();
    widget.remindersViewModel?.addListener(_loadAllReminders);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAllReminders();
    });
  }

  @override
  void didUpdateWidget(ServicesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.remindersViewModel != widget.remindersViewModel) {
      oldWidget.remindersViewModel?.removeListener(_loadAllReminders);
      widget.remindersViewModel?.addListener(_loadAllReminders);
      _remindersRequestedAt = null;
      _loadAllReminders();
    }
  }

  @override
  void dispose() {
    widget.remindersViewModel?.removeListener(_loadAllReminders);
    super.dispose();
  }

  /// Asks for the next reminders page until none are left, once per page.
  void _loadAllReminders() {
    final reminders = widget.remindersViewModel;
    if (reminders == null || reminders.loading || !reminders.hasMore) return;
    final length = reminders.reminders.length;
    if (_remindersRequestedAt == length) return;
    _remindersRequestedAt = length;
    reminders.loadMore();
  }

  Future<void> _openForm([VehicleService? service]) => showServiceForm(
    context,
    vehicles: _vm.allVehicles,
    serviceTypes: _vm.serviceTypes,
    service: service,
    onSubmit: service == null
        ? (value) => _run(_vm.add, value)
        : (value) => _run(_vm.edit, value),
  );

  Future<Result<void>> _run<T>(
    Command1<T, VehicleService> command,
    VehicleService value,
  ) async {
    await command.execute(value);
    return command.result!;
  }

  Future<void> _delete(VehicleService service) async {
    if (await showDeleteConfirmationDialog(context) != true) return;
    await _vm.delete.execute(service.id);
    if (!mounted || _vm.delete.result is! Error) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.errorUnknown)));
  }

  void _requestMore() {
    final length = _vm.services.length;
    if (_loadMoreRequestedAt == length) return;
    _loadMoreRequestedAt = length;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _vm.loadMore();
    });
  }

  bool get _showsEmptyAction =>
      !_vm.loading &&
      _vm.error == null &&
      _vm.services.isEmpty &&
      _vm.vehicleFilter == null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final windowWidth = MediaQuery.sizeOf(context).width;
    final layout = ListLayout.forWindow(windowWidth);
    final reminders = widget.remindersViewModel;
    final showPane = windowWidth >= AppBreakpoints.expanded;
    return ListenableBuilder(
      listenable: Listenable.merge([_vm, ?reminders]),
      builder: (context, _) {
        final list = LayoutBuilder(
          builder: (context, constraints) =>
              _list(context, layout.insetFor(constraints.maxWidth)),
        );
        return Scaffold(
          floatingActionButton: PrimaryActionFab(
            icon: AppIcons.add,
            label: l10n.actionAddService,
            onPressed: _openForm,
            visible: !_showsEmptyAction,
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

  Widget _list(BuildContext context, double inset) {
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
                onSelected: (id) {
                  _loadMoreRequestedAt = null;
                  _vm.setVehicleFilter(id);
                },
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
                    onPressed: () => context.go(Routes.serviceTypes),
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
        ..._content(context, inset),
      ],
    );
  }

  List<Widget> _content(BuildContext context, double inset) {
    final l10n = context.l10n;
    final services = _vm.services;
    if (services.isEmpty) {
      final Widget state;
      if (_vm.error != null) {
        state = ErrorState(message: l10n.servicesLoadingError);
      } else if (_vm.loading) {
        state = const LoadingState();
      } else {
        state = EmptyState(
          icon: AppIcons.services,
          message: l10n.servicesEmpty,
          actionLabel: _showsEmptyAction ? l10n.actionAddService : null,
          onAction: _showsEmptyAction ? _openForm : null,
        );
      }
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(child: state),
          ),
        ),
      ];
    }
    final formatters = Formatters(Localizations.localeOf(context).toString());
    final vehicles = {for (final v in _vm.allVehicles) v.id: v};
    final types = {for (final t in _vm.serviceTypes) t.id: t};
    final hasMore = _vm.hasMore;
    return [
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          inset,
          AppSpacing.md,
          inset,
          MediaQuery.paddingOf(context).bottom + AppSpacing.fabClearance,
        ),
        sliver: SliverList.separated(
          itemCount: services.length + (hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            if (index == services.length) {
              _requestMore();
              return const LoadingState.footer();
            }
            return _card(services[index], vehicles, types, formatters);
          },
        ),
      ),
    ];
  }

  Widget _card(
    VehicleService service,
    Map<String, Vehicle> vehicles,
    Map<String, VehicleServiceType> types,
    Formatters formatters,
  ) => ServiceCard(
    key: ValueKey(service.id),
    service: service,
    vehicle: vehicles[service.vehicleId],
    serviceType: types[service.vehicleServiceTypeId],
    formatters: formatters,
    onEdit: () => _openForm(service),
    onDelete: () => _delete(service),
  );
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
    final vehicles = {
      for (final v in viewModel?.allVehicles ?? <Vehicle>[]) v.id: v,
    };
    final types = {
      for (final t in viewModel?.serviceTypes ?? <VehicleServiceType>[])
        t.id: t,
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
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          MediaQuery.paddingOf(context).top + AppSpacing.xl,
          AppSpacing.xl,
          MediaQuery.paddingOf(context).bottom + AppSpacing.xl,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.navServiceReminders,
                    style: theme.textTheme.titleLarge,
                  ),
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
                  vehicle: vehicles[reminder.vehicleId],
                  serviceType: types[reminder.vehicleServiceTypeId],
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
