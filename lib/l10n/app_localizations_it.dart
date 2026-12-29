// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'My Vehicles';

  @override
  String get navVehicles => 'Veicoli';

  @override
  String get fuelTypePetrol => 'Benzina';

  @override
  String get fuelTypeDiesel => 'Diesel';

  @override
  String get fuelTypeElectric => 'Elettrico';

  @override
  String get fuelTypeHybrid => 'Ibrido';

  @override
  String get fuelTypeLpg => 'GPL';

  @override
  String get fuelTypeCng => 'Metano';

  @override
  String get labelPlateNumber => 'Targa';

  @override
  String get labelBrand => 'Marca';

  @override
  String get labelModel => 'Modello';

  @override
  String get labelYear => 'Anno';

  @override
  String get labelFuelType => 'Carburante';

  @override
  String get labelPurchaseDate => 'Data acquisto';

  @override
  String get labelPurchaseOdometer => 'Chilometraggio acquisto (km)';

  @override
  String get labelColor => 'Colore';

  @override
  String get labelCustomColor => 'Colore personalizzato';

  @override
  String get labelOdometer => 'Chilometraggio (km)';

  @override
  String get actionAddVehicle => 'Aggiungi veicolo';

  @override
  String get actionEditVehicle => 'Modifica veicolo';

  @override
  String get actionAdd => 'Aggiungi';

  @override
  String get actionSave => 'Salva';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionOk => 'OK';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get vehiclesEmpty => 'Nessun veicolo aggiunto';

  @override
  String get vehiclesLoadingError => 'Errore nel caricamento';

  @override
  String get cdDeleteVehicle => 'Elimina veicolo';

  @override
  String get cdEditVehicle => 'Modifica veicolo';

  @override
  String get errorRequiredField => 'Campo obbligatorio';

  @override
  String get errorInvalidYear => 'Anno non valido';

  @override
  String errorOdometerTooLow(int minKm) {
    final intl.NumberFormat minKmNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minKmString = minKmNumberFormat.format(minKm);

    return 'Il chilometraggio deve essere almeno $minKmString km';
  }

  @override
  String get navRefuels => 'Rifornimenti';

  @override
  String get labelDate => 'Data';

  @override
  String get labelUnitPrice => 'Prezzo unitario (€/L)';

  @override
  String get labelLiters => 'Litri';

  @override
  String get labelTotalPrice => 'Prezzo totale (€)';

  @override
  String get labelTankStatus => 'Livello serbatoio';

  @override
  String get labelPlace => 'Luogo (opzionale)';

  @override
  String get labelVehicle => 'Veicolo';

  @override
  String get actionAddRefuel => 'Aggiungi rifornimento';

  @override
  String get actionEditRefuel => 'Modifica rifornimento';

  @override
  String get refuelsEmpty => 'Nessun rifornimento aggiunto';

  @override
  String get refuelsLoadingError => 'Errore nel caricamento dei rifornimenti';

  @override
  String get cdEditRefuel => 'Modifica rifornimento';

  @override
  String get cdDeleteRefuel => 'Elimina rifornimento';

  @override
  String get errorVehicleHasRefuels =>
      'Impossibile eliminare: il veicolo ha rifornimenti associati';

  @override
  String get errorVehicleHasServices =>
      'Impossibile eliminare: il veicolo ha manutenzioni associate';

  @override
  String get errorVehicleHasServiceReminders =>
      'Impossibile eliminare: il veicolo ha promemoria associati';

  @override
  String get errorServiceTypeHasServices =>
      'Impossibile eliminare: la tipologia ha manutenzioni associate';

  @override
  String get errorServiceTypeHasServiceReminders =>
      'Impossibile eliminare: la tipologia ha promemoria associati';

  @override
  String get errorVehicleDuplicatePlate =>
      'Esiste già un veicolo con questa targa';

  @override
  String get errorUnknown => 'Errore sconosciuto';

  @override
  String get errorSettingsSave => 'Impossibile salvare l\'impostazione';

  @override
  String get navServices => 'Manutenzioni';

  @override
  String get navBarServices => 'Interventi';

  @override
  String get navServiceTypes => 'Tipologie';

  @override
  String get actionAddServiceType => 'Aggiungi tipologia';

  @override
  String get actionEditServiceType => 'Modifica tipologia';

  @override
  String get actionManageServiceTypes => 'Gestisci tipologie';

  @override
  String get labelServiceTypeLabel => 'Nome';

  @override
  String get labelServiceTypeIcon => 'Icona';

  @override
  String get labelSearchIcons => 'Cerca icona';

  @override
  String get cdClearIconSearch => 'Cancella ricerca';

  @override
  String get labelNoIconsFound => 'Nessuna icona trovata';

  @override
  String get serviceTypesEmpty => 'Nessuna tipologia aggiunta';

  @override
  String get servicesEmpty => 'Nessuna manutenzione aggiunta';

  @override
  String get servicesLoadingError =>
      'Errore nel caricamento delle manutenzioni';

  @override
  String get actionAddService => 'Aggiungi manutenzione';

  @override
  String get actionEditService => 'Modifica manutenzione';

  @override
  String get actionManageServices => 'Gestisci manutenzioni';

  @override
  String get labelServiceType => 'Tipologia';

  @override
  String get labelAmount => 'Importo (€)';

  @override
  String get labelNotes => 'Note (opzionale)';

  @override
  String get cdEditService => 'Modifica manutenzione';

  @override
  String get cdDeleteService => 'Elimina manutenzione';

  @override
  String get cdEditServiceType => 'Modifica tipologia';

  @override
  String get cdDeleteServiceType => 'Elimina tipologia';

  @override
  String get cdBack => 'Indietro';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get navBarSettings => 'Opzioni';

  @override
  String get settingsLanguageSection => 'Lingua';

  @override
  String get settingsThemeSection => 'Tema';

  @override
  String get themeModeSystem => 'Sistema';

  @override
  String get themeModeLight => 'Chiaro';

  @override
  String get themeModeDark => 'Scuro';

  @override
  String get settingsNotificationsSection => 'Notifiche';

  @override
  String get settingsNotificationsOverdue => 'Promemoria scaduti';

  @override
  String get settingsNotificationsOverdueHint =>
      'Una notifica alle 10:00 per ogni promemoria scaduto';

  @override
  String get settingsNotificationsDenied =>
      'Notifiche non consentite: attivale nelle impostazioni di sistema';

  @override
  String get fuelUnitLiters => 'Litri (L)';

  @override
  String get labelFuelUnit => 'Unità carburante';

  @override
  String get settingsFuelUnitSection => 'Unità carburante';

  @override
  String get settingsFuelUnitLiters => 'Litri (L)';

  @override
  String get settingsFuelUnitGallons => 'Galloni (gal)';

  @override
  String get settingsFuelUnitKwh => 'Kilowattora (kWh)';

  @override
  String get navServiceReminders => 'Promemoria';

  @override
  String get actionManageServiceReminders => 'Gestisci promemoria';

  @override
  String get actionAddServiceReminder => 'Aggiungi promemoria';

  @override
  String get actionEditServiceReminder => 'Modifica promemoria';

  @override
  String get serviceRemindersEmpty => 'Nessun promemoria aggiunto';

  @override
  String get serviceRemindersLoadingError =>
      'Errore nel caricamento dei promemoria';

  @override
  String get labelEveryKm => 'Ogni (km)';

  @override
  String get cdEditServiceReminder => 'Modifica promemoria';

  @override
  String get cdDeleteServiceReminder => 'Elimina promemoria';

  @override
  String get reminderExpired => 'Scaduto';

  @override
  String reminderEveryKm(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Ogni $kmString km';
  }

  @override
  String reminderNextDue(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Prossima scadenza: $kmString km';
  }

  @override
  String reminderRemaining(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Mancano $kmString km';
  }

  @override
  String reminderOverdueBy(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Scaduto di $kmString km';
  }

  @override
  String get reminderFilterAllVehicles => 'Tutti i veicoli';

  @override
  String get reminderOverdueAlertBanner =>
      'Uno o più promemoria richiedono intervento';

  @override
  String get reminderLastServicePrefix => 'Ultima manutenzione:';

  @override
  String get reminderOdometerCurrent => 'Corrente';

  @override
  String get reminderOdometerLastService => 'Ultima';

  @override
  String get reminderOdometerRecommended => 'Scadenza';

  @override
  String get dialogDeleteTitle => 'Conferma eliminazione';

  @override
  String get dialogDeleteMessage =>
      'Sei sicuro di voler eliminare questo elemento? L\'operazione non può essere annullata.';

  @override
  String get dialogSeedTitle => 'Reset dati demo';

  @override
  String get dialogSeedMessage =>
      'Questa operazione eliminerà tutti i dati presenti e inserirà dati di esempio preimpostati. L\'operazione non può essere annullata.';

  @override
  String get actionSeedConfirm => 'Reimposta';

  @override
  String get settingsBackupSection => 'Backup';

  @override
  String get settingsBackupAgentUrlLabel => 'URL agent di backup';

  @override
  String get settingsBackupAgentUrlPlaceholder =>
      'es. http://192.168.1.100:3000';

  @override
  String get settingsBackupUrlError =>
      'URL non valido (deve iniziare con http:// o https://)';

  @override
  String get settingsBackupApiKeyLabel => 'API key';

  @override
  String get settingsBackupApiKeyPlaceholder => 'Inserisci l\'API key';

  @override
  String get settingsBackupApiKeyError => 'API key richiesta';

  @override
  String get settingsBackupTestConnection => 'Testa connessione';

  @override
  String settingsBackupPingOk(String timestamp) {
    return 'OK — $timestamp';
  }

  @override
  String settingsBackupPingError(String message) {
    return 'Errore: $message';
  }

  @override
  String get settingsBackupRun => 'Esegui backup';

  @override
  String settingsBackupOk(int count) {
    return 'Backup completato: $count record aggiornati';
  }

  @override
  String settingsBackupError(String message) {
    return 'Backup fallito: $message';
  }

  @override
  String get settingsBackupDialogTitle => 'Backup';

  @override
  String get settingsBackupStepPing => 'Verifica connessione al server';

  @override
  String get settingsBackupStepUpload => 'Caricamento dati';

  @override
  String settingsBackupStepUploadOk(int count) {
    return '$count record aggiornati';
  }

  @override
  String get settingsBackupStatsSection => 'Dati remoti';

  @override
  String get settingsBackupStatsLoading => 'Caricamento statistiche…';

  @override
  String get settingsBackupStatsReload => 'Aggiorna';

  @override
  String settingsBackupStatsError(String message) {
    return 'Errore statistiche: $message';
  }

  @override
  String get settingsBackupStatsLabelVehicles => 'Veicoli';

  @override
  String get vehicleStatRefuels => 'Rifornimenti';

  @override
  String get vehicleStatServices => 'Manutenzioni';

  @override
  String get settingsBackupStatsLabelRefuels => 'Rifornimenti';

  @override
  String get settingsBackupStatsLabelServices => 'Manutenzioni';

  @override
  String get settingsBackupStatsLabelServiceTypes => 'Tipi serv.';

  @override
  String get settingsBackupStatsLabelServiceReminders => 'Promemoria';

  @override
  String get settingsRestoreRun => 'Ripristina dati';

  @override
  String get settingsRestoreDialogTitle => 'Ripristina dati';

  @override
  String get settingsRestoreConfirmMessage =>
      'Attenzione: questa operazione eliminerà tutti i dati locali e li sostituirà con quelli presenti sul server. L\'operazione non è reversibile. Continuare?';

  @override
  String get settingsRestoreStepPing => 'Verifica connessione al server';

  @override
  String get settingsRestoreStepImport => 'Download e importazione dati';

  @override
  String settingsRestoreStepImportOk(int count) {
    return '$count record importati';
  }

  @override
  String settingsVersion(String version, int schema) {
    return 'Versione $version (schema $schema)';
  }

  @override
  String get navReports => 'Report';

  @override
  String get reportsPeriod => 'Periodo';

  @override
  String get reportsPeriodThisMonth => 'Questo mese';

  @override
  String get reportsPeriodLast12Months => 'Ultimi 12 mesi';

  @override
  String get reportsPeriodYearToDate => 'Da inizio anno';

  @override
  String get reportsPeriodLastYear => 'Anno scorso';

  @override
  String get reportsPeriodAllTime => 'Tutto il periodo';

  @override
  String get reportsPeriodAllTimeHint => 'Dal primo record a oggi';

  @override
  String get reportsPeriodCustom => 'Intervallo personalizzato…';

  @override
  String get reportsPeriodCustomShort => 'Personalizzato';

  @override
  String get reportsPeriodCustomHint => 'Scegli data di inizio e fine';

  @override
  String reportsPeriodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportsPeriodNoData => 'Nessun dato';

  @override
  String get reportsPickerTitle => 'Seleziona intervallo';

  @override
  String get reportsGroupSpending => 'Spese';

  @override
  String get reportsGroupFuelDistance => 'Carburante e km';

  @override
  String get reportsGroupMaintenance => 'Manutenzione';

  @override
  String get reportsSpendTitle => 'Spesa';

  @override
  String get reportsSpendTotal => 'Totale nel periodo';

  @override
  String get reportsFuel => 'Carburante';

  @override
  String get reportsServices => 'Manutenzioni';

  @override
  String reportsRefuelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rifornimenti',
      one: '1 rifornimento',
    );
    return '$_temp0';
  }

  @override
  String reportsServiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manutenzioni',
      one: '1 manutenzione',
    );
    return '$_temp0';
  }

  @override
  String get reportsPerVehicle => 'Per veicolo';

  @override
  String reportsFuelAndServicesAmounts(String fuel, String services) {
    return 'Carburante $fuel · Manutenzioni $services';
  }

  @override
  String get reportsTrendTitle => 'Andamento della spesa';

  @override
  String get reportsPerMonth => 'Per mese';

  @override
  String get reportsPerYear => 'Per anno';

  @override
  String get reportsTotal => 'Totale';

  @override
  String get reportsTrendTooShort =>
      'Andamento disponibile con un periodo di almeno 2 mesi';

  @override
  String get reportsShowTable => 'Mostra tabella';

  @override
  String get reportsShowChart => 'Mostra grafico';

  @override
  String get reportsTableMonth => 'Mese';

  @override
  String get reportsTableYear => 'Anno';

  @override
  String get reportsTablePeriod => 'Periodo';

  @override
  String get reportsCostPerKmTitle => 'Costo per km';

  @override
  String get reportsFuelOnly => 'Solo carburante';

  @override
  String get reportsFuelAndServices => 'Carburante + manutenzioni';

  @override
  String reportsCostPerKmBasis(String km) {
    return 'Su $km percorsi nel periodo';
  }

  @override
  String reportsExcludedVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veicoli esclusi',
      one: '1 veicolo escluso',
    );
    return '$_temp0: km non disponibili nel periodo';
  }

  @override
  String get reportsBiggestTitle => 'Spese più alte';

  @override
  String get reportsTopRefuel => 'Rifornimento più caro';

  @override
  String get reportsTopUnitPrice => 'Prezzo al litro più alto';

  @override
  String get reportsTopService => 'Manutenzione più cara';

  @override
  String get reportsNoRecordInPeriod => 'Nessun record nel periodo';

  @override
  String get reportsNoSpendingInPeriod => 'Nessuna spesa nel periodo';

  @override
  String get reportsKmTitle => 'Km percorsi';

  @override
  String reportsKmPerMonth(String km) {
    return '$km/mese';
  }

  @override
  String reportsKmRange(
    String startKm,
    String startDate,
    String endKm,
    String endDate,
  ) {
    return 'Da $startKm ($startDate) a $endKm ($endDate)';
  }

  @override
  String get reportsRefuelsTitle => 'Rifornimenti';

  @override
  String get reportsAvgInterval => 'Intervallo medio';

  @override
  String reportsDays(String days) {
    return '$days giorni';
  }

  @override
  String reportsEveryDays(String days) {
    return 'Ogni $days giorni';
  }

  @override
  String get reportsTotalQuantity => 'Litri totali';

  @override
  String get reportsPerRefuel => 'Per rifornimento';

  @override
  String get reportsAvgSpend => 'Spesa media';

  @override
  String reportsQuantityInTotal(String quantity) {
    return '$quantity in totale';
  }

  @override
  String get reportsNoRefuelsInPeriod => 'Nessun rifornimento nel periodo';

  @override
  String get reportsConsumptionTitle => 'Consumo';

  @override
  String reportsFullToFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tratti',
      one: '1 tratto',
    );
    return 'Da pieno a pieno · $_temp0';
  }

  @override
  String reportsStretches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tratti',
      one: '1 tratto',
    );
    return '$_temp0';
  }

  @override
  String get reportsEstimated => 'Stimato';

  @override
  String reportsEstimatedPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coppie di rifornimenti',
      one: '1 coppia di rifornimenti',
    );
    return '$_temp0';
  }

  @override
  String get reportsPeriodAverage => 'Media del periodo';

  @override
  String get reportsSelectVehicleForTrend =>
      'Seleziona un veicolo per vedere l\'andamento';

  @override
  String get reportsConsumptionHelp => 'Come si calcola il consumo';

  @override
  String get reportsConsumptionHelpFull =>
      'Da pieno a pieno. Km fra due rifornimenti col pieno (livello serbatoio 100%), diviso i litri messi da un pieno all\'altro. È il valore preciso.';

  @override
  String get reportsConsumptionHelpEstimated =>
      'Stimato. Se nel periodo non c\'è un tratto fra due pieni: km fra rifornimenti consecutivi, diviso i litri dell\'ultimo. Per un valore preciso segna il pieno quando fai rifornimento.';

  @override
  String get reportsConsumptionHelpMissing =>
      'Un rifornimento non registrato fa sembrare il consumo migliore del reale.';

  @override
  String get reportsFuelPriceTitle => 'Prezzo del carburante';

  @override
  String reportsPriceRange(String min, String max) {
    return 'Da $min a $max';
  }

  @override
  String get reportsRemindersTitle => 'Promemoria';

  @override
  String reportsOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scaduti',
      one: '1 scaduto',
    );
    return '$_temp0';
  }

  @override
  String reportsDueSoonCount(int count) {
    return '$count in scadenza';
  }

  @override
  String get reportsAllUpToDate => 'Tutti in regola';

  @override
  String reportsOutOf(String total) {
    return 'su $total';
  }

  @override
  String get reportsNextReminder => 'Prossimo';

  @override
  String get reportsSeeReminders => 'Vedi promemoria';

  @override
  String get reportsNoReminders => 'Nessun promemoria';

  @override
  String get reportsNoRemindersVehicle =>
      'Nessun promemoria per questo veicolo';

  @override
  String get reportsByTypeTitle => 'Spesa per tipo';

  @override
  String get reportsNoServicesInPeriod => 'Nessuna manutenzione nel periodo';

  @override
  String get reportsUnknownType => 'Tipo sconosciuto';

  @override
  String get reportsLastServiceTitle => 'Ultima manutenzione per tipo';

  @override
  String reportsDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days giorni fa',
      one: '1 giorno fa',
      zero: 'oggi',
    );
    return '$_temp0';
  }

  @override
  String reportsKmAgo(String km) {
    return '$km fa';
  }

  @override
  String get reportsNoServicesRecorded => 'Nessuna manutenzione registrata';

  @override
  String get reportsLoadError => 'Impossibile caricare i report';

  @override
  String get reportsRetry => 'Riprova';

  @override
  String get reportsNoVehicles => 'Aggiungi un veicolo per vedere i report';

  @override
  String get reportsGoToVehicles => 'Vai ai veicoli';

  @override
  String get reportsNoDataInPeriod =>
      'Nessun rifornimento o manutenzione nel periodo';

  @override
  String get reportsShowAllTime => 'Mostra tutto il periodo';

  @override
  String get reportsNotAvailable => 'Non disponibile';

  @override
  String get reportsReasonNoReadingInPeriod =>
      'Nessuna lettura del contachilometri nel periodo';

  @override
  String get reportsReasonSingleReading =>
      'Una sola lettura del contachilometri: ne servono due';

  @override
  String get reportsReasonInconsistentOdometer =>
      'Letture del contachilometri incoerenti';

  @override
  String get reportsReasonZeroKm => 'Nessun km percorso nel periodo';

  @override
  String get reportsReasonNoConsumptionPair =>
      'Servono due rifornimenti con chilometraggio';

  @override
  String get reportsReasonOneRefuel => 'Serve più di un rifornimento';

  @override
  String reportsChartBucket(String bucket, String values) {
    return '$bucket: $values';
  }

  @override
  String reportsChartSemantics(String series, String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'per anno',
      'other': 'per mese',
    });
    return '$series $_temp0';
  }

  @override
  String get reminderOverdueBadge => 'Scaduto';

  @override
  String get settingsBackupPingNotExecuted => 'Ping non ancora eseguito';

  @override
  String get errorBackupVersionMismatch =>
      'Versione payload non compatibile con il server';

  @override
  String errorBackupServer(String code) {
    return 'Errore server: $code';
  }

  @override
  String get errorBackupEmptyResponse => 'Risposta vuota dal server';

  @override
  String get errorServerUnreachable => 'Server non raggiungibile';

  @override
  String get cdClearBackupUrl => 'Cancella URL';

  @override
  String get cdClearApiKey => 'Cancella API key';

  @override
  String get backupStepRunning => 'In corso';

  @override
  String get backupStepSuccess => 'Completato';

  @override
  String get backupStepError => 'Non riuscito';

  @override
  String cdTankStatus(int percent) {
    return 'Livello serbatoio: $percent%';
  }

  @override
  String cdSelectIcon(String icon) {
    return 'Icona $icon';
  }

  @override
  String get colorWhite => 'Bianco';

  @override
  String get colorRed => 'Rosso';

  @override
  String get colorBlue => 'Blu';

  @override
  String get colorGreen => 'Verde';

  @override
  String get colorYellow => 'Giallo';

  @override
  String get colorBrown => 'Marrone';

  @override
  String get colorOrange => 'Arancione';

  @override
  String get colorPink => 'Rosa';

  @override
  String get colorPurple => 'Viola';

  @override
  String vehicleLabelWithPlate(String brand, String model, String plate) {
    return '$brand $model ($plate)';
  }

  @override
  String vehicleLabel(String brand, String model) {
    return '$brand $model';
  }

  @override
  String vehicleStatValue(String value) {
    return ': $value';
  }

  @override
  String unitKm(String value) {
    return '$value km';
  }

  @override
  String unitCostPerKm(String value, String currency) {
    return '$value $currency/km';
  }

  @override
  String unitDistancePerFuel(String value, String fuelUnit) {
    return '$value km/$fuelUnit';
  }

  @override
  String unitFuelPer100km(String value, String fuelUnit) {
    return '$value $fuelUnit/100km';
  }

  @override
  String unitPricePerFuel(String value, String currency, String fuelUnit) {
    return '$value $currency/$fuelUnit';
  }

  @override
  String get actionEdit => 'Modifica';

  @override
  String get cdMoreActions => 'Altre azioni';

  @override
  String get reminderDueSoon => 'In scadenza';

  @override
  String get errorNotPositive => 'Inserisci un valore maggiore di zero';

  @override
  String get cdPickDate => 'Scegli data';

  @override
  String get cdClearDate => 'Cancella data';

  @override
  String get helperLitersComputed => 'Calcolato da prezzo totale e unitario';

  @override
  String reportsConsumptionTrendLegend(String unit, String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'per anno',
      'other': 'per mese',
    });
    return '$unit $_temp0';
  }

  @override
  String reportsAvgPricePerLitreTrend(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'per anno',
      'other': 'per mese',
    });
    return 'Media €/L $_temp0';
  }

  @override
  String reportsFuelOnlyValue(String value) {
    return 'Solo carburante $value';
  }

  @override
  String reportsDotSeparated(String first, String second) {
    return '$first · $second';
  }

  @override
  String reportsSeriesValue(String series, String value) {
    return '$series $value';
  }

  @override
  String reportsNameWithUnit(String name, String unit) {
    return '$name $unit';
  }

  @override
  String reportsPeriodButtonSemantics(String period, String range) {
    return 'Periodo: $period, $range';
  }

  @override
  String reportsSpendBarSemantics(
    String fuel,
    String fuelShare,
    String services,
    String servicesShare,
  ) {
    return 'Carburante $fuel ($fuelShare), manutenzioni $services ($servicesShare)';
  }

  @override
  String reportsVehicleSpendSemantics(
    String vehicle,
    String total,
    String share,
    String fuel,
    String services,
  ) {
    return '$vehicle: $total, $share del totale; carburante $fuel, manutenzioni $services';
  }

  @override
  String get labelEveryTime => 'Ogni (tempo)';

  @override
  String get labelIntervalUnit => 'Unità';

  @override
  String get intervalUnitDays => 'giorni';

  @override
  String get intervalUnitMonths => 'mesi';

  @override
  String get intervalUnitYears => 'anni';

  @override
  String get errorNoReminderThreshold =>
      'Inserisci almeno un intervallo: in km, di tempo o entrambi';

  @override
  String get errorTooLarge => 'Valore troppo alto';

  @override
  String errorIntervalTooLarge(String interval) {
    return 'Al massimo $interval';
  }

  @override
  String reminderIntervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String reminderIntervalMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String reminderIntervalYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String reminderEveryInterval(String interval) {
    return 'Ogni $interval';
  }

  @override
  String reminderEveryKmOrInterval(int km, String interval) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Ogni $kmString km o $interval';
  }

  @override
  String reminderDueAtKm(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Scade a $kmString km';
  }

  @override
  String reminderDueOn(String date) {
    return 'Scade il $date';
  }

  @override
  String get reminderDueToday => 'Scade oggi';

  @override
  String reminderDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count giorni',
      one: 'Manca 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String reminderMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $count mesi',
      one: 'Manca 1 mese',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdueByDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scaduto da $count giorni',
      one: 'Scaduto da 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdueByMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Scaduto da $count mesi',
      one: 'Scaduto da 1 mese',
    );
    return '$_temp0';
  }

  @override
  String get notificationChannelName => 'Promemoria scaduti';

  @override
  String get notificationChannelDescription =>
      'Un avviso al giorno per ogni promemoria di manutenzione scaduto';

  @override
  String notificationOverdueTitle(String serviceType) {
    return '$serviceType scaduto';
  }

  @override
  String notificationOverdueBody(String vehicle, String details) {
    return '$vehicle: $details';
  }

  @override
  String notificationOverdueKm(String km) {
    return 'superato di $km km';
  }

  @override
  String notificationOverdueDate(String date) {
    return 'scaduto il $date';
  }

  @override
  String notificationOverdueBoth(String km, String date) {
    return '$km e $date';
  }
}
