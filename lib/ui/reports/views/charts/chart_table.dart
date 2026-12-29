import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/themes/dimens.dart';
import '../../../core/themes/typography.dart';
import '../report_icons.dart';

/// The table view of a chart (`docs/07-design-system.md` §11.5): the text
/// equivalent that makes tooltips never gate a value.
///
/// First column the full bucket label (`marzo 2026`), one right-aligned
/// tabular column per series, an optional [footer] row with the period
/// value (Totale for spend, Periodo for consumption). Every cell is a
/// pre-formatted string. A [ChartOrTable] keeps the card's session-only
/// chart/table choice and swaps this in for the chart with a
/// [TableToggleButton].
class ChartTable extends StatelessWidget {
  /// Creates the table.
  const ChartTable({
    required this.bucketHeader,
    required this.columns,
    required this.rows,
    this.footer,
    super.key,
  });

  /// The first column header: Mese / Anno (`BucketGranularity.tableHeader`).
  final String bucketHeader;

  /// The series column headers.
  final List<String> columns;

  /// One row per bucket: the full bucket label, then one cell per column.
  final List<List<String>> rows;

  /// The footer row: its label (Totale / Periodo), then one cell per
  /// column; null for none.
  final List<String>? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = AppTextStyles.tabular(theme.textTheme.bodySmall!);
    final header = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final divider = BorderSide(color: scheme.outlineVariant);

    TableRow row(
      List<String> cells, {
      TextStyle? style,
      BoxDecoration? decoration,
    }) => TableRow(
      decoration: decoration,
      children: [
        for (final (i, cell) in cells.indexed)
          Padding(
            padding: EdgeInsets.only(
              left: i == 0 ? 0 : AppSpacing.md,
              top: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              cell,
              style: style,
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
            ),
          ),
      ],
    );

    return Table(
      columnWidths: const {0: FlexColumnWidth()},
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        row(
          [bucketHeader, ...columns],
          style: header,
          decoration: BoxDecoration(border: Border(bottom: divider)),
        ),
        for (final cells in rows) row(cells, style: body),
        if (footer case final footer?)
          row(
            footer,
            style: body.copyWith(fontWeight: AppTypography.figure),
            decoration: BoxDecoration(border: Border(top: divider)),
          ),
      ],
    );
  }
}

/// The header button that swaps a chart for its [ChartTable] and back:
/// `table_rows` "Mostra tabella" ↔ `bar_chart` "Mostra grafico" (§11.5).
class TableToggleButton extends StatelessWidget {
  /// Creates the toggle; [showingTable] is the card's current view.
  const TableToggleButton({
    required this.showingTable,
    required this.onPressed,
    super.key,
  });

  /// Whether the card shows the table now.
  final bool showingTable;

  /// Called to switch view.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IconButton(
      onPressed: onPressed,
      iconSize: AppIconSize.dense,
      tooltip: showingTable ? l10n.reportsShowChart : l10n.reportsShowTable,
      icon: Icon(showingTable ? ReportIcons.showChart : ReportIcons.showTable),
    );
  }
}

/// Builds a section card from whether it shows its table now and the
/// [TableToggleButton] to put in its header.
typedef ChartOrTableBuilder = Widget Function(
  BuildContext context,
  bool showTable,
  Widget toggle,
);

/// Holds a chart card's chart/table choice for the session (§11.5): starts
/// on the chart, and the toggle [builder] receives flips it.
class ChartOrTable extends StatefulWidget {
  /// Creates the holder.
  const ChartOrTable({required this.builder, super.key});

  /// Builds the card.
  final ChartOrTableBuilder builder;

  @override
  State<ChartOrTable> createState() => _ChartOrTableState();
}

class _ChartOrTableState extends State<ChartOrTable> {
  bool _showTable = false;

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    _showTable,
    TableToggleButton(
      showingTable: _showTable,
      onPressed: () => setState(() => _showTable = !_showTable),
    ),
  );
}
