import 'package:material_ui/material_ui.dart';

import '../../../domain/forms/service_type_form.dart';
import '../../core/app_icons.dart';
import '../../core/l10n/l10n.dart';
import '../../core/service_icons.dart';
import '../../core/themes/dimens.dart';

/// The service-type icon picker (`docs/04-ui.md` §3.4,
/// `docs/07-design-system.md` §6.6): an "Icona" caption, a search field and
/// a grid of the [serviceIcons] in registry order.
///
/// The search keeps the icons whose key contains the query, ignoring case
/// ([iconKeysMatching]); with no match it shows "Nessuna icona trovata".
/// Cells are 48dp touch targets; the column count follows the available
/// width (6 on a 360dp phone, 9 in the wide dialog), so a cell never
/// shrinks below the touch target. The selected cell has a
/// `secondaryContainer` fill and a 2dp `primary` border, and every cell is a
/// radio button for screen readers labelled "Icona {key with spaces}".
///
/// The grid scrolls inside an area [gridHeight] high, so the picker can sit
/// in the form's scroll view without an unbounded height: the name and the
/// search field stay in view and only the 62 cells scroll, lazily. On open
/// the grid scrolls the [selected] icon into view.
///
/// A [selected] key outside the registry (e.g. from an old backup)
/// highlights no cell; it is only replaced when the user taps an icon.
class ServiceIconPicker extends StatefulWidget {
  /// Creates a picker with [selected] chosen.
  const ServiceIconPicker({
    required this.selected,
    required this.onChanged,
    super.key,
  });

  /// The side of a cell, the minimum touch target.
  static const double cellSize = AppSpacing.minTouchTarget;

  /// The glyph size inside a cell.
  static const double iconSize = 24;

  /// The gap between cells.
  static const double gap = AppSpacing.xs;

  /// The height of the scrolling grid area: four and a half rows, so a cut
  /// row hints there is more.
  static const double gridHeight = 4.5 * (cellSize + gap);

  /// The stored icon key of the service type.
  final String selected;

  /// Called with the key of the tapped icon.
  final ValueChanged<String> onChanged;

  @override
  State<ServiceIconPicker> createState() => _ServiceIconPickerState();
}

class _ServiceIconPickerState extends State<ServiceIconPicker> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  List<String> _keys = serviceIconKeys;
  int _columns = 1;

  static const double _rowExtent =
      ServiceIconPicker.cellSize + ServiceIconPicker.gap;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Centres the row of the selected icon in the grid area, as far as the
  /// grid can scroll.
  void _scrollToSelected() {
    if (!mounted || !_scroll.hasClients) return;
    final index = _keys.indexOf(widget.selected);
    if (index < 0) return;
    final row = index ~/ _columns;
    final target =
        row * _rowExtent -
        (ServiceIconPicker.gridHeight - ServiceIconPicker.cellSize) / 2;
    _scroll.jumpTo(target.clamp(0, _scroll.position.maxScrollExtent));
  }

  void _setQuery(String query) {
    setState(() => _keys = iconKeysMatching(serviceIconKeys, query));
    // The best matches first: a new query starts from the top.
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clearQuery() {
    _search.clear();
    _setQuery('');
  }

  int _columnsFor(double width) {
    final fit = ((width + ServiceIconPicker.gap) / _rowExtent).floor();
    return fit < 1 ? 1 : fit;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: l10n.labelServiceTypeIcon,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          ExcludeSemantics(
            child: Text(
              l10n.labelServiceTypeIcon,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ListenableBuilder(
            listenable: _search,
            builder: (context, _) => TextField(
              controller: _search,
              onChanged: _setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l10n.labelSearchIcons,
                prefixIcon: const Icon(AppIcons.search),
                suffixIcon: _search.text.trim().isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(AppIcons.clear),
                        tooltip: l10n.cdClearIconSearch,
                        onPressed: _clearQuery,
                      ),
              ),
            ),
          ),
          SizedBox(
            height: ServiceIconPicker.gridHeight,
            child: _keys.isEmpty
                ? Center(
                    child: Text(
                      l10n.labelNoIconsFound,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      _columns = _columnsFor(constraints.maxWidth);
                      return GridView.builder(
                        controller: _scroll,
                        itemCount: _keys.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _columns,
                          mainAxisExtent: ServiceIconPicker.cellSize,
                          mainAxisSpacing: ServiceIconPicker.gap,
                          crossAxisSpacing: ServiceIconPicker.gap,
                        ),
                        itemBuilder: (context, index) {
                          final key = _keys[index];
                          return _IconCell(
                            iconKey: key,
                            label: l10n.cdSelectIcon(key.replaceAll('_', ' ')),
                            selected: key == widget.selected,
                            onTap: () => widget.onChanged(key),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.iconKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const double _borderWidth = 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      onTap: onTap,
      excludeSemantics: true,
      child: Center(
        child: SizedBox.square(
          dimension: ServiceIconPicker.cellSize,
          child: Material(
            color: selected ? scheme.secondaryContainer : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.smAll,
              side: selected
                  ? BorderSide(color: scheme.primary, width: _borderWidth)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: Icon(
                  serviceIconForKey(iconKey),
                  size: ServiceIconPicker.iconSize,
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
