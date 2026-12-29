import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The Reports glyphs (`docs/07-design-system.md` §11.1–§11.2): one per
/// section header plus the chart and filter controls. Rounded Material
/// Symbols, like `AppIcons`.
abstract final class ReportIcons {
  /// Spesa (4.1).
  static const IconData spend = Symbols.payments_rounded;

  /// Andamento della spesa (4.2); also the "Mostra grafico" toggle.
  static const IconData trend = Symbols.bar_chart_rounded;

  /// Costo per km (4.4).
  static const IconData costPerKm = Symbols.euro_rounded;

  /// Spese più alte (4.10).
  static const IconData biggest = Symbols.receipt_long_rounded;

  /// Km percorsi (4.3).
  static const IconData km = Symbols.route_rounded;

  /// Rifornimenti (4.7).
  static const IconData refuels = Symbols.repeat_rounded;

  /// Consumo (4.5).
  static const IconData consumption = Symbols.local_gas_station_rounded;

  /// Prezzo del carburante (4.6).
  static const IconData fuelPrice = Symbols.sell_rounded;

  /// Promemoria (4.11).
  static const IconData reminders = Symbols.event_repeat_rounded;

  /// Spesa per tipo (4.8).
  static const IconData byType = Symbols.category_rounded;

  /// Ultima manutenzione per tipo (4.9).
  static const IconData lastService = Symbols.history_rounded;

  /// Reasons, notes, the "Stimato" chip and the consumption help button.
  static const IconData info = Symbols.info_rounded;

  /// The "Mostra tabella" toggle.
  static const IconData showTable = Symbols.table_rows_rounded;

  /// The "Mostra grafico" toggle.
  static const IconData showChart = Symbols.bar_chart_rounded;

  /// The "Seleziona un veicolo per vedere l'andamento" note.
  static const IconData lineChart = Symbols.show_chart_rounded;

  /// The period selector button.
  static const IconData period = Symbols.date_range_rounded;

  /// The period selector's trailing arrow.
  static const IconData expand = Symbols.expand_more_rounded;

  /// The custom range row of the period picker.
  static const IconData customRange = Symbols.calendar_month_rounded;

  /// The "Vedi promemoria ›" link.
  static const IconData chevron = Symbols.chevron_right_rounded;
}
