import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/vehicle.dart';
import '../l10n/l10n.dart';
import '../themes/dimens.dart';
import '../vehicle_colors.dart';
import 'color_dot.dart';

/// The "all vehicles / one vehicle" filter of the Refuels, Services and
/// Reminders lists as a row of single-choice filter chips
/// (`docs/07-design-system.md` §6.8, decision 4; the Kotlin vehicle
/// `LabeledDropdown`).
///
/// The first chip, "Tutti i veicoli", selects null; then one chip per
/// vehicle with its 12dp `ColorDot` and short label, plus the plate only
/// when another vehicle has the same brand and model. On compact windows
/// the row scrolls horizontally and keeps the selected chip in view; from
/// 600dp it wraps.
class VehicleFilterChips extends StatefulWidget {
  /// Creates the filter over [vehicles] with [selectedVehicleId] chosen.
  const VehicleFilterChips({
    required this.vehicles,
    required this.selectedVehicleId,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    super.key,
  });

  /// Window width from which the chips wrap instead of scrolling.
  static const double wrapBreakpoint = AppBreakpoints.medium;

  /// The vehicles to offer, in display order.
  final List<Vehicle> vehicles;

  /// The id of the filtered vehicle, or null for all vehicles.
  final String? selectedVehicleId;

  /// Called with the chosen vehicle id, or null for all vehicles.
  final ValueChanged<String?> onSelected;

  /// The space around the chips: the 16dp screen margin by default, none
  /// when the row sits beside other filters.
  final EdgeInsetsGeometry padding;

  /// The chip label of each vehicle: brand and model, with the plate when
  /// two vehicles share them.
  static Map<String, String> labelsFor(
    AppLocalizations l10n,
    List<Vehicle> vehicles,
  ) {
    final counts = <(String, String), int>{};
    for (final v in vehicles) {
      counts.update((v.brand, v.model), (n) => n + 1, ifAbsent: () => 1);
    }
    return {
      for (final v in vehicles)
        v.id: vehicleLabel(l10n, v, withPlate: counts[(v.brand, v.model)]! > 1),
    };
  }

  @override
  State<VehicleFilterChips> createState() => _VehicleFilterChipsState();
}

class _VehicleFilterChipsState extends State<VehicleFilterChips> {
  final _selectedKey = GlobalKey();
  final _viewportKey = GlobalKey();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(VehicleFilterChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedVehicleId != widget.selectedVehicleId) {
      _revealSelected();
    }
  }

  /// Scrolls the scrolling row (compact windows) so the selected chip is
  /// centred, after the next layout. Only this row moves: the page around
  /// it keeps its scroll position.
  void _revealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final chip = _selectedKey.currentContext?.findRenderObject();
      final viewport = _viewportKey.currentContext?.findRenderObject();
      if (chip is! RenderBox || viewport is! RenderBox) return;
      final position = _scroll.position;
      final chipStart = chip.localToGlobal(Offset.zero, ancestor: viewport).dx;
      final target =
          (position.pixels +
                  chipStart +
                  chip.size.width / 2 -
                  position.viewportDimension / 2)
              .clamp(position.minScrollExtent, position.maxScrollExtent);
      final duration = AppMotion.durationOf(context, AppMotion.medium);
      if (duration == Duration.zero) {
        _scroll.jumpTo(target);
      } else {
        unawaited(
          _scroll.animateTo(
            target,
            duration: duration,
            curve: AppMotion.standard,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedVehicleId = widget.selectedVehicleId;
    final onSelected = widget.onSelected;
    final labels = VehicleFilterChips.labelsFor(l10n, widget.vehicles);
    final chips = [
      FilterChip(
        key: selectedVehicleId == null ? _selectedKey : null,
        label: Text(l10n.reminderFilterAllVehicles),
        selected: selectedVehicleId == null,
        onSelected: (_) => onSelected(null),
      ),
      for (final v in widget.vehicles)
        FilterChip(
          key: selectedVehicleId == v.id ? _selectedKey : null,
          avatar: ColorDot(color: parseVehicleColor(v.color)),
          label: Text(labels[v.id]!),
          selected: selectedVehicleId == v.id,
          onSelected: (_) => onSelected(v.id),
        ),
    ];
    final padding = widget.padding;
    if (MediaQuery.sizeOf(context).width >= VehicleFilterChips.wrapBreakpoint) {
      return Padding(
        padding: padding,
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: chips,
        ),
      );
    }
    return SingleChildScrollView(
      key: _viewportKey,
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: AppSpacing.sm, children: chips),
    );
  }
}
