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
  String get reportsFilterAll => 'Tutti';

  @override
  String get reportsFilterYear => 'Anno';

  @override
  String get reportsFilterMonth => 'Mese';

  @override
  String get reportsSectionEmpty => 'Nessun dato disponibile';

  @override
  String get reportsSectionError => 'Errore nel caricamento';

  @override
  String get reportsRefuelsCostPerKm => 'Costo per km';

  @override
  String get reportsRefuelsEfficiency => 'Consumo medio (km/L)';

  @override
  String get reportsRefuelsConsumption => 'Consumo medio (L/100km)';

  @override
  String get reportsRefuelsAvgPrice => 'Prezzo medio per litro';

  @override
  String get reportsRefuelsTotalSpend => 'Spesa totale carburante';

  @override
  String get reportsRefuelsMostExpensive => 'Rifornimento più costoso';

  @override
  String get reportsRefuelsAvgInterval => 'Intervallo medio tra rifornimenti';

  @override
  String reportsKmInRange(String km) {
    return '$km km nel periodo';
  }

  @override
  String reportsAvgIntervalDays(String days) {
    return '$days gg';
  }

  @override
  String reportsAvgIntervalSample(int count) {
    return '($count rif.)';
  }

  @override
  String get reportsClusterReminders => 'Promemoria manutenzioni';

  @override
  String get reminderOverdueBadge => 'Scaduto';

  @override
  String get reportsClusterRefuels => 'Rifornimenti';

  @override
  String get reportsClusterServices => 'Manutenzioni';

  @override
  String get reportsServicesTotalSpend => 'Spesa totale manutenzioni';

  @override
  String get reportsServicesSpendByType => 'Spesa per tipo di manutenzione';

  @override
  String get reportsServicesLastPerType => 'Ultima manutenzione per tipo';

  @override
  String get reportsServicesMostExpensive => 'Manutenzione più costosa';

  @override
  String reportsServicesLastOdometer(int km) {
    return '$km km';
  }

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
}
