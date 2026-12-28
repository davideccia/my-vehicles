import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../themes/dimens.dart';

/// The one primary action of a screen (usually "add"), as data
/// (`docs/07-design-system.md` §6.5).
@immutable
class PrimaryAction {
  /// Creates a primary action.
  const PrimaryAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// The glyph, e.g. `AppIcons.add`.
  final IconData icon;

  /// The `actionAdd…` string: the FAB tooltip, the extended FAB label.
  final String label;

  /// Runs the action.
  final VoidCallback onPressed;
}

/// A screen's primary action button: a floating FAB on compact windows, the
/// FAB in the navigation rail header on medium and wider windows
/// (`docs/07-design-system.md` §6.5, §7).
///
/// Put it in the screen's `Scaffold.floatingActionButton` and nothing else:
///
/// ```dart
/// Scaffold(
///   floatingActionButton: PrimaryActionFab(
///     icon: AppIcons.add,
///     label: context.l10n.actionAddVehicle,
///     onPressed: _openAddForm,
///     visible: !viewModel.isEmpty, // the empty state carries the action
///   ),
///   body: ...,
/// )
/// ```
///
/// - Below [AppBreakpoints.medium] it renders a [FloatingActionButton].
/// - From [AppBreakpoints.medium] up, inside the app shell, it renders
///   nothing and hands its action to the shell (through the nearest
///   [PrimaryActionScope]), which shows it as the rail's `leading` FAB
///   (extended, with [label], from [AppBreakpoints.large]).
/// - Outside the shell (e.g. a screen's own widget test) it always renders
///   the floating FAB.
///
/// Keep the widget in the tree while the screen is shown and toggle
/// [visible] instead of removing it. When a sub-screen is pushed on top in
/// the same tab (e.g. Tipologie over Manutenzioni), the rail shows the
/// action of the current (topmost) route; popping it brings the tab root's
/// action back.
class PrimaryActionFab extends StatefulWidget {
  /// Creates the primary action button of a screen.
  const PrimaryActionFab({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.visible = true,
    super.key,
  });

  /// The glyph, e.g. `AppIcons.add`.
  final IconData icon;

  /// The `actionAdd…` string: tooltip, and label of the extended rail FAB.
  final String label;

  /// Runs the action.
  final VoidCallback onPressed;

  /// Whether the action is offered at all (false while the list is empty).
  final bool visible;

  @override
  State<PrimaryActionFab> createState() => _PrimaryActionFabState();
}

class _PrimaryActionFabState extends State<PrimaryActionFab> {
  final _entry = PrimaryActionEntry._();
  PrimaryActionSlot? _slot;

  PrimaryAction? get _action => widget.visible
      ? PrimaryAction(
          icon: widget.icon,
          label: widget.label,
          onPressed: widget.onPressed,
        )
      : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final slot = PrimaryActionScope.maybeOf(context);
    if (slot != _slot) {
      _slot?._remove(_entry);
      _slot = slot;
      slot?._add(_entry);
    }
    _slot?._update(
      _entry,
      action: _action,
      isCurrent: ModalRoute.isCurrentOf(context) ?? true,
    );
  }

  @override
  void didUpdateWidget(PrimaryActionFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _slot?._update(
      _entry,
      action: _action,
      isCurrent: ModalRoute.isCurrentOf(context) ?? true,
    );
  }

  @override
  void dispose() {
    _slot?._remove(_entry);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inRail =
        _slot != null &&
        MediaQuery.sizeOf(context).width >= AppBreakpoints.medium;
    if (inRail || !widget.visible) return const SizedBox.shrink();
    return FloatingActionButton(
      onPressed: widget.onPressed,
      tooltip: widget.label,
      child: Icon(widget.icon),
    );
  }
}

/// One [PrimaryActionFab] registered in a [PrimaryActionSlot].
final class PrimaryActionEntry {
  PrimaryActionEntry._();

  PrimaryAction? _action;
  bool _isCurrent = true;
}

/// The primary action of one navigation branch (tab), owned by the app
/// shell: the action of the topmost current [PrimaryActionFab] in that
/// branch, or null.
///
/// Listeners are notified after the frame in which the action changed, so
/// the shell can rebuild without marking itself dirty during build.
class PrimaryActionSlot extends ChangeNotifier {
  final _entries = <PrimaryActionEntry>[];
  bool _notifyScheduled = false;
  bool _disposed = false;

  /// The action the shell shows for this branch, or null for none.
  PrimaryAction? get action {
    for (final entry in _entries.reversed) {
      if (entry._isCurrent) return entry._action;
    }
    return null;
  }

  void _add(PrimaryActionEntry entry) {
    _entries.add(entry);
    _scheduleNotify();
  }

  void _remove(PrimaryActionEntry entry) {
    if (_entries.remove(entry)) _scheduleNotify();
  }

  void _update(
    PrimaryActionEntry entry, {
    required PrimaryAction? action,
    required bool isCurrent,
  }) {
    final old = entry._action;
    final changed =
        entry._isCurrent != isCurrent ||
        (old == null) != (action == null) ||
        old?.icon != action?.icon ||
        old?.label != action?.label;
    entry
      .._action = action
      .._isCurrent = isCurrent;
    // A new onPressed closure alone needs no rebuild: the shell reads the
    // latest [action] when the button is pressed.
    if (changed) _scheduleNotify();
  }

  void _scheduleNotify() {
    if (_notifyScheduled || _disposed) return;
    _notifyScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _notifyScheduled = false;
        if (!_disposed) notifyListeners();
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Gives the [PrimaryActionFab]s below it the [PrimaryActionSlot] of their
/// navigation branch. The app shell puts one around each branch.
class PrimaryActionScope extends InheritedWidget {
  /// Scopes [child] to [slot].
  const PrimaryActionScope({
    required this.slot,
    required super.child,
    super.key,
  });

  /// The branch's slot.
  final PrimaryActionSlot slot;

  /// The slot of the nearest scope, or null outside the shell.
  static PrimaryActionSlot? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PrimaryActionScope>()?.slot;

  @override
  bool updateShouldNotify(PrimaryActionScope oldWidget) =>
      slot != oldWidget.slot;
}
