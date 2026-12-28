import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n.dart';
import '../../core/themes/dimens.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/primary_action.dart';
import 'app_destination.dart';

/// The app chrome around the five tab branches
/// (`docs/07-design-system.md` §7, `docs/04-ui.md` §1).
///
/// The window width (`MediaQuery.sizeOf`) picks the navigation:
/// - below [AppBreakpoints.medium]: a bottom [NavigationBar]; each screen
///   shows its own floating FAB;
/// - from [AppBreakpoints.medium]: an 80dp [NavigationRail] whose header
///   holds the brand symbol and the current tab's primary action;
/// - from [AppBreakpoints.large]: the extended 256dp rail with the brand
///   lockup and an extended FAB.
///
/// Used as the `navigatorContainerBuilder` of the router's
/// `StatefulShellRoute`: [children] are the branch navigators, kept alive in
/// an [IndexedStack] (inactive ones offstage, tickers off) so every tab
/// keeps its state. Each branch gets its own [PrimaryActionSlot] through a
/// [PrimaryActionScope]: screens publish their action with
/// [PrimaryActionFab] and never talk to the shell directly. Each branch
/// also gets its own [ScaffoldMessenger], so `ScaffoldMessenger.of(context)`
/// in a screen shows the snackbar in the screen's own [Scaffold], above its
/// FAB, instead of in the shell's.
///
/// Tapping the current tab again returns that branch to its initial
/// location (e.g. from Tipologie back to Manutenzioni).
class AdaptiveShell extends StatefulWidget {
  /// Creates the shell for [navigationShell] and its branch [children].
  const AdaptiveShell({
    required this.navigationShell,
    required this.children,
    super.key,
  });

  /// The go_router shell: current branch index and branch switching.
  final StatefulNavigationShell navigationShell;

  /// The branch navigators, one per [AppDestination], in order.
  final List<Widget> children;

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  // Keeps the branch navigators' state when the layout switches between bar
  // and rail (the content moves to a different place in the tree).
  final _contentKey = GlobalKey(debugLabel: 'AdaptiveShell content');
  late final List<PrimaryActionSlot> _slots = [
    for (var i = 0; i < widget.children.length; i++) PrimaryActionSlot(),
  ];

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }

  int get _currentIndex => widget.navigationShell.currentIndex;

  void _goBranch(int index) => widget.navigationShell.goBranch(
    index,
    initialLocation: index == _currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final content = KeyedSubtree(
      key: _contentKey,
      child: IndexedStack(
        index: _currentIndex,
        children: [
          for (final (index, child) in widget.children.indexed)
            Offstage(
              offstage: index != _currentIndex,
              child: TickerMode(
                enabled: index == _currentIndex,
                child: PrimaryActionScope(
                  slot: _slots[index],
                  // Snackbars of a branch's screens float in that screen's
                  // Scaffold (moving its FAB up, `07` §6.10), not in the
                  // shell's.
                  child: ScaffoldMessenger(child: child),
                ),
              ),
            ),
        ],
      ),
    );

    if (width < AppBreakpoints.medium) {
      return Scaffold(
        body: content,
        bottomNavigationBar: _BottomBar(
          selectedIndex: _currentIndex,
          onSelected: _goBranch,
        ),
      );
    }

    final ltr = Directionality.of(context) == TextDirection.ltr;
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            left: ltr,
            right: !ltr,
            child: _Rail(
              selectedIndex: _currentIndex,
              onSelected: _goBranch,
              extended: width >= AppBreakpoints.large,
              slot: _slots[_currentIndex],
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: ltr,
              removeRight: !ltr,
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    destinations: [
      for (final destination in AppDestination.values)
        NavigationDestination(
          icon: Icon(destination.icon),
          label: destination.label(context.l10n),
        ),
    ],
  );
}

class _Rail extends StatelessWidget {
  const _Rail({
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
    required this.slot,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;
  final PrimaryActionSlot slot;

  @override
  Widget build(BuildContext context) => NavigationRail(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    extended: extended,
    labelType: extended
        ? NavigationRailLabelType.none
        : NavigationRailLabelType.all,
    scrollable: true,
    leading: _RailHeader(extended: extended, slot: slot),
    destinations: [
      for (final destination in AppDestination.values)
        NavigationRailDestination(
          icon: Icon(destination.icon),
          label: Text(
            destination.label(context.l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ],
  );
}

/// The brand mark and the current tab's primary action.
class _RailHeader extends StatelessWidget {
  const _RailHeader({required this.extended, required this.slot});

  static const double _fabSize = AppComponentSize.fab;

  final bool extended;
  final PrimaryActionSlot slot;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(
      top: AppSpacing.md,
      bottom: AppSpacing.xl,
      start: extended ? AppSpacing.lg : 0,
    ),
    child: Column(
      crossAxisAlignment: extended
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (extended) const BrandLockup() else const BrandSymbol(),
        const SizedBox(height: AppSpacing.xl),
        ListenableBuilder(
          listenable: slot,
          builder: (context, _) {
            final action = slot.action;
            // Keep the FAB's room so the destinations never jump.
            if (action == null) return const SizedBox(height: _fabSize);
            // Reads the latest callback at press time (see
            // PrimaryActionSlot).
            void onPressed() => slot.action?.onPressed();
            return extended
                ? FloatingActionButton.extended(
                    heroTag: null,
                    onPressed: onPressed,
                    icon: Icon(action.icon),
                    label: Text(action.label),
                  )
                : FloatingActionButton(
                    heroTag: null,
                    onPressed: onPressed,
                    tooltip: action.label,
                    child: Icon(action.icon),
                  );
          },
        ),
      ],
    ),
  );
}
