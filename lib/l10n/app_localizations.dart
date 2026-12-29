// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// No description provided for @appName.
  ///
  /// In it, this message translates to:
  /// **'My Vehicles'**
  String get appName;

  /// No description provided for @navVehicles.
  ///
  /// In it, this message translates to:
  /// **'Veicoli'**
  String get navVehicles;

  /// No description provided for @fuelTypePetrol.
  ///
  /// In it, this message translates to:
  /// **'Benzina'**
  String get fuelTypePetrol;

  /// No description provided for @fuelTypeDiesel.
  ///
  /// In it, this message translates to:
  /// **'Diesel'**
  String get fuelTypeDiesel;

  /// No description provided for @fuelTypeElectric.
  ///
  /// In it, this message translates to:
  /// **'Elettrico'**
  String get fuelTypeElectric;

  /// No description provided for @fuelTypeHybrid.
  ///
  /// In it, this message translates to:
  /// **'Ibrido'**
  String get fuelTypeHybrid;

  /// No description provided for @fuelTypeLpg.
  ///
  /// In it, this message translates to:
  /// **'GPL'**
  String get fuelTypeLpg;

  /// No description provided for @fuelTypeCng.
  ///
  /// In it, this message translates to:
  /// **'Metano'**
  String get fuelTypeCng;

  /// No description provided for @labelPlateNumber.
  ///
  /// In it, this message translates to:
  /// **'Targa'**
  String get labelPlateNumber;

  /// No description provided for @labelBrand.
  ///
  /// In it, this message translates to:
  /// **'Marca'**
  String get labelBrand;

  /// No description provided for @labelModel.
  ///
  /// In it, this message translates to:
  /// **'Modello'**
  String get labelModel;

  /// No description provided for @labelYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get labelYear;

  /// No description provided for @labelFuelType.
  ///
  /// In it, this message translates to:
  /// **'Carburante'**
  String get labelFuelType;

  /// No description provided for @labelPurchaseDate.
  ///
  /// In it, this message translates to:
  /// **'Data acquisto'**
  String get labelPurchaseDate;

  /// No description provided for @labelPurchaseOdometer.
  ///
  /// In it, this message translates to:
  /// **'Chilometraggio acquisto (km)'**
  String get labelPurchaseOdometer;

  /// No description provided for @labelColor.
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get labelColor;

  /// No description provided for @labelCustomColor.
  ///
  /// In it, this message translates to:
  /// **'Colore personalizzato'**
  String get labelCustomColor;

  /// No description provided for @labelOdometer.
  ///
  /// In it, this message translates to:
  /// **'Chilometraggio (km)'**
  String get labelOdometer;

  /// No description provided for @actionAddVehicle.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi veicolo'**
  String get actionAddVehicle;

  /// No description provided for @actionEditVehicle.
  ///
  /// In it, this message translates to:
  /// **'Modifica veicolo'**
  String get actionEditVehicle;

  /// No description provided for @actionAdd.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi'**
  String get actionAdd;

  /// No description provided for @actionSave.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get actionCancel;

  /// No description provided for @actionOk.
  ///
  /// In it, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionDelete.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get actionDelete;

  /// No description provided for @vehiclesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun veicolo aggiunto'**
  String get vehiclesEmpty;

  /// No description provided for @vehiclesLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento'**
  String get vehiclesLoadingError;

  /// No description provided for @cdDeleteVehicle.
  ///
  /// In it, this message translates to:
  /// **'Elimina veicolo'**
  String get cdDeleteVehicle;

  /// No description provided for @cdEditVehicle.
  ///
  /// In it, this message translates to:
  /// **'Modifica veicolo'**
  String get cdEditVehicle;

  /// No description provided for @errorRequiredField.
  ///
  /// In it, this message translates to:
  /// **'Campo obbligatorio'**
  String get errorRequiredField;

  /// No description provided for @errorInvalidYear.
  ///
  /// In it, this message translates to:
  /// **'Anno non valido'**
  String get errorInvalidYear;

  /// No description provided for @errorOdometerTooLow.
  ///
  /// In it, this message translates to:
  /// **'Il chilometraggio deve essere almeno {minKm} km'**
  String errorOdometerTooLow(int minKm);

  /// No description provided for @navRefuels.
  ///
  /// In it, this message translates to:
  /// **'Rifornimenti'**
  String get navRefuels;

  /// No description provided for @labelDate.
  ///
  /// In it, this message translates to:
  /// **'Data'**
  String get labelDate;

  /// No description provided for @labelUnitPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo unitario (€/L)'**
  String get labelUnitPrice;

  /// No description provided for @labelLiters.
  ///
  /// In it, this message translates to:
  /// **'Litri'**
  String get labelLiters;

  /// No description provided for @labelTotalPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo totale (€)'**
  String get labelTotalPrice;

  /// No description provided for @labelTankStatus.
  ///
  /// In it, this message translates to:
  /// **'Livello serbatoio'**
  String get labelTankStatus;

  /// No description provided for @labelPlace.
  ///
  /// In it, this message translates to:
  /// **'Luogo (opzionale)'**
  String get labelPlace;

  /// No description provided for @labelVehicle.
  ///
  /// In it, this message translates to:
  /// **'Veicolo'**
  String get labelVehicle;

  /// No description provided for @actionAddRefuel.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi rifornimento'**
  String get actionAddRefuel;

  /// No description provided for @actionEditRefuel.
  ///
  /// In it, this message translates to:
  /// **'Modifica rifornimento'**
  String get actionEditRefuel;

  /// No description provided for @refuelsEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun rifornimento aggiunto'**
  String get refuelsEmpty;

  /// No description provided for @refuelsLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento dei rifornimenti'**
  String get refuelsLoadingError;

  /// No description provided for @cdEditRefuel.
  ///
  /// In it, this message translates to:
  /// **'Modifica rifornimento'**
  String get cdEditRefuel;

  /// No description provided for @cdDeleteRefuel.
  ///
  /// In it, this message translates to:
  /// **'Elimina rifornimento'**
  String get cdDeleteRefuel;

  /// No description provided for @errorVehicleHasRefuels.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare: il veicolo ha rifornimenti associati'**
  String get errorVehicleHasRefuels;

  /// No description provided for @errorVehicleHasServices.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare: il veicolo ha manutenzioni associate'**
  String get errorVehicleHasServices;

  /// No description provided for @errorVehicleHasServiceReminders.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare: il veicolo ha promemoria associati'**
  String get errorVehicleHasServiceReminders;

  /// No description provided for @errorServiceTypeHasServices.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare: la tipologia ha manutenzioni associate'**
  String get errorServiceTypeHasServices;

  /// No description provided for @errorServiceTypeHasServiceReminders.
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare: la tipologia ha promemoria associati'**
  String get errorServiceTypeHasServiceReminders;

  /// No description provided for @errorVehicleDuplicatePlate.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un veicolo con questa targa'**
  String get errorVehicleDuplicatePlate;

  /// No description provided for @errorUnknown.
  ///
  /// In it, this message translates to:
  /// **'Errore sconosciuto'**
  String get errorUnknown;

  /// No description provided for @errorSettingsSave.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare l\'impostazione'**
  String get errorSettingsSave;

  /// No description provided for @navServices.
  ///
  /// In it, this message translates to:
  /// **'Manutenzioni'**
  String get navServices;

  /// Short label of the Manutenzioni destination in the navigation bar and rail; the screen title keeps navServices.
  ///
  /// In it, this message translates to:
  /// **'Interventi'**
  String get navBarServices;

  /// No description provided for @navServiceTypes.
  ///
  /// In it, this message translates to:
  /// **'Tipologie'**
  String get navServiceTypes;

  /// No description provided for @actionAddServiceType.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi tipologia'**
  String get actionAddServiceType;

  /// No description provided for @actionEditServiceType.
  ///
  /// In it, this message translates to:
  /// **'Modifica tipologia'**
  String get actionEditServiceType;

  /// No description provided for @actionManageServiceTypes.
  ///
  /// In it, this message translates to:
  /// **'Gestisci tipologie'**
  String get actionManageServiceTypes;

  /// No description provided for @labelServiceTypeLabel.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get labelServiceTypeLabel;

  /// No description provided for @labelServiceTypeIcon.
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get labelServiceTypeIcon;

  /// No description provided for @labelSearchIcons.
  ///
  /// In it, this message translates to:
  /// **'Cerca icona'**
  String get labelSearchIcons;

  /// No description provided for @cdClearIconSearch.
  ///
  /// In it, this message translates to:
  /// **'Cancella ricerca'**
  String get cdClearIconSearch;

  /// No description provided for @labelNoIconsFound.
  ///
  /// In it, this message translates to:
  /// **'Nessuna icona trovata'**
  String get labelNoIconsFound;

  /// No description provided for @serviceTypesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna tipologia aggiunta'**
  String get serviceTypesEmpty;

  /// No description provided for @servicesEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessuna manutenzione aggiunta'**
  String get servicesEmpty;

  /// No description provided for @servicesLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento delle manutenzioni'**
  String get servicesLoadingError;

  /// No description provided for @actionAddService.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi manutenzione'**
  String get actionAddService;

  /// No description provided for @actionEditService.
  ///
  /// In it, this message translates to:
  /// **'Modifica manutenzione'**
  String get actionEditService;

  /// No description provided for @actionManageServices.
  ///
  /// In it, this message translates to:
  /// **'Gestisci manutenzioni'**
  String get actionManageServices;

  /// No description provided for @labelServiceType.
  ///
  /// In it, this message translates to:
  /// **'Tipologia'**
  String get labelServiceType;

  /// No description provided for @labelAmount.
  ///
  /// In it, this message translates to:
  /// **'Importo (€)'**
  String get labelAmount;

  /// No description provided for @labelNotes.
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get labelNotes;

  /// No description provided for @cdEditService.
  ///
  /// In it, this message translates to:
  /// **'Modifica manutenzione'**
  String get cdEditService;

  /// No description provided for @cdDeleteService.
  ///
  /// In it, this message translates to:
  /// **'Elimina manutenzione'**
  String get cdDeleteService;

  /// No description provided for @cdEditServiceType.
  ///
  /// In it, this message translates to:
  /// **'Modifica tipologia'**
  String get cdEditServiceType;

  /// No description provided for @cdDeleteServiceType.
  ///
  /// In it, this message translates to:
  /// **'Elimina tipologia'**
  String get cdDeleteServiceType;

  /// No description provided for @cdBack.
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get cdBack;

  /// No description provided for @navSettings.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get navSettings;

  /// Short label of the Impostazioni destination in the navigation bar and rail; the screen title keeps navSettings.
  ///
  /// In it, this message translates to:
  /// **'Opzioni'**
  String get navBarSettings;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get settingsLanguageSection;

  /// No description provided for @settingsThemeSection.
  ///
  /// In it, this message translates to:
  /// **'Tema'**
  String get settingsThemeSection;

  /// No description provided for @themeModeSystem.
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get themeModeDark;

  /// Settings: title of the notifications section, after Tema.
  ///
  /// In it, this message translates to:
  /// **'Notifiche'**
  String get settingsNotificationsSection;

  /// Settings: label of the switch that turns the overdue reminder notifications on or off.
  ///
  /// In it, this message translates to:
  /// **'Promemoria scaduti'**
  String get settingsNotificationsOverdue;

  /// Settings: one-line explanation under the overdue reminders switch (one daily notification at 10:00 local time per overdue reminder).
  ///
  /// In it, this message translates to:
  /// **'Una notifica alle 10:00 per ogni promemoria scaduto'**
  String get settingsNotificationsOverdueHint;

  /// Settings: snackbar shown when the user turns the notifications on but denies the system permission; the switch stays off.
  ///
  /// In it, this message translates to:
  /// **'Notifiche non consentite: attivale nelle impostazioni di sistema'**
  String get settingsNotificationsDenied;

  /// No description provided for @fuelUnitLiters.
  ///
  /// In it, this message translates to:
  /// **'Litri (L)'**
  String get fuelUnitLiters;

  /// No description provided for @labelFuelUnit.
  ///
  /// In it, this message translates to:
  /// **'Unità carburante'**
  String get labelFuelUnit;

  /// No description provided for @settingsFuelUnitSection.
  ///
  /// In it, this message translates to:
  /// **'Unità carburante'**
  String get settingsFuelUnitSection;

  /// No description provided for @settingsFuelUnitLiters.
  ///
  /// In it, this message translates to:
  /// **'Litri (L)'**
  String get settingsFuelUnitLiters;

  /// No description provided for @settingsFuelUnitGallons.
  ///
  /// In it, this message translates to:
  /// **'Galloni (gal)'**
  String get settingsFuelUnitGallons;

  /// No description provided for @settingsFuelUnitKwh.
  ///
  /// In it, this message translates to:
  /// **'Kilowattora (kWh)'**
  String get settingsFuelUnitKwh;

  /// No description provided for @navServiceReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get navServiceReminders;

  /// No description provided for @actionManageServiceReminders.
  ///
  /// In it, this message translates to:
  /// **'Gestisci promemoria'**
  String get actionManageServiceReminders;

  /// No description provided for @actionAddServiceReminder.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi promemoria'**
  String get actionAddServiceReminder;

  /// No description provided for @actionEditServiceReminder.
  ///
  /// In it, this message translates to:
  /// **'Modifica promemoria'**
  String get actionEditServiceReminder;

  /// No description provided for @serviceRemindersEmpty.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria aggiunto'**
  String get serviceRemindersEmpty;

  /// No description provided for @serviceRemindersLoadingError.
  ///
  /// In it, this message translates to:
  /// **'Errore nel caricamento dei promemoria'**
  String get serviceRemindersLoadingError;

  /// No description provided for @labelEveryKm.
  ///
  /// In it, this message translates to:
  /// **'Ogni (km)'**
  String get labelEveryKm;

  /// No description provided for @cdEditServiceReminder.
  ///
  /// In it, this message translates to:
  /// **'Modifica promemoria'**
  String get cdEditServiceReminder;

  /// No description provided for @cdDeleteServiceReminder.
  ///
  /// In it, this message translates to:
  /// **'Elimina promemoria'**
  String get cdDeleteServiceReminder;

  /// No description provided for @reminderExpired.
  ///
  /// In it, this message translates to:
  /// **'Scaduto'**
  String get reminderExpired;

  /// No description provided for @reminderEveryKm.
  ///
  /// In it, this message translates to:
  /// **'Ogni {km} km'**
  String reminderEveryKm(int km);

  /// No description provided for @reminderNextDue.
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza: {km} km'**
  String reminderNextDue(int km);

  /// No description provided for @reminderRemaining.
  ///
  /// In it, this message translates to:
  /// **'Mancano {km} km'**
  String reminderRemaining(int km);

  /// No description provided for @reminderOverdueBy.
  ///
  /// In it, this message translates to:
  /// **'Scaduto di {km} km'**
  String reminderOverdueBy(int km);

  /// No description provided for @reminderFilterAllVehicles.
  ///
  /// In it, this message translates to:
  /// **'Tutti i veicoli'**
  String get reminderFilterAllVehicles;

  /// No description provided for @reminderOverdueAlertBanner.
  ///
  /// In it, this message translates to:
  /// **'Uno o più promemoria richiedono intervento'**
  String get reminderOverdueAlertBanner;

  /// No description provided for @reminderLastServicePrefix.
  ///
  /// In it, this message translates to:
  /// **'Ultima manutenzione:'**
  String get reminderLastServicePrefix;

  /// No description provided for @reminderOdometerCurrent.
  ///
  /// In it, this message translates to:
  /// **'Corrente'**
  String get reminderOdometerCurrent;

  /// No description provided for @reminderOdometerLastService.
  ///
  /// In it, this message translates to:
  /// **'Ultima'**
  String get reminderOdometerLastService;

  /// No description provided for @reminderOdometerRecommended.
  ///
  /// In it, this message translates to:
  /// **'Scadenza'**
  String get reminderOdometerRecommended;

  /// No description provided for @dialogDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Conferma eliminazione'**
  String get dialogDeleteTitle;

  /// No description provided for @dialogDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare questo elemento? L\'operazione non può essere annullata.'**
  String get dialogDeleteMessage;

  /// No description provided for @dialogSeedTitle.
  ///
  /// In it, this message translates to:
  /// **'Reset dati demo'**
  String get dialogSeedTitle;

  /// No description provided for @dialogSeedMessage.
  ///
  /// In it, this message translates to:
  /// **'Questa operazione eliminerà tutti i dati presenti e inserirà dati di esempio preimpostati. L\'operazione non può essere annullata.'**
  String get dialogSeedMessage;

  /// No description provided for @actionSeedConfirm.
  ///
  /// In it, this message translates to:
  /// **'Reimposta'**
  String get actionSeedConfirm;

  /// No description provided for @settingsBackupSection.
  ///
  /// In it, this message translates to:
  /// **'Backup'**
  String get settingsBackupSection;

  /// No description provided for @settingsBackupAgentUrlLabel.
  ///
  /// In it, this message translates to:
  /// **'URL agent di backup'**
  String get settingsBackupAgentUrlLabel;

  /// No description provided for @settingsBackupAgentUrlPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'es. http://192.168.1.100:3000'**
  String get settingsBackupAgentUrlPlaceholder;

  /// No description provided for @settingsBackupUrlError.
  ///
  /// In it, this message translates to:
  /// **'URL non valido (deve iniziare con http:// o https://)'**
  String get settingsBackupUrlError;

  /// No description provided for @settingsBackupApiKeyLabel.
  ///
  /// In it, this message translates to:
  /// **'API key'**
  String get settingsBackupApiKeyLabel;

  /// No description provided for @settingsBackupApiKeyPlaceholder.
  ///
  /// In it, this message translates to:
  /// **'Inserisci l\'API key'**
  String get settingsBackupApiKeyPlaceholder;

  /// No description provided for @settingsBackupApiKeyError.
  ///
  /// In it, this message translates to:
  /// **'API key richiesta'**
  String get settingsBackupApiKeyError;

  /// No description provided for @settingsBackupTestConnection.
  ///
  /// In it, this message translates to:
  /// **'Testa connessione'**
  String get settingsBackupTestConnection;

  /// No description provided for @settingsBackupPingOk.
  ///
  /// In it, this message translates to:
  /// **'OK — {timestamp}'**
  String settingsBackupPingOk(String timestamp);

  /// No description provided for @settingsBackupPingError.
  ///
  /// In it, this message translates to:
  /// **'Errore: {message}'**
  String settingsBackupPingError(String message);

  /// No description provided for @settingsBackupRun.
  ///
  /// In it, this message translates to:
  /// **'Esegui backup'**
  String get settingsBackupRun;

  /// No description provided for @settingsBackupOk.
  ///
  /// In it, this message translates to:
  /// **'Backup completato: {count} record aggiornati'**
  String settingsBackupOk(int count);

  /// No description provided for @settingsBackupError.
  ///
  /// In it, this message translates to:
  /// **'Backup fallito: {message}'**
  String settingsBackupError(String message);

  /// No description provided for @settingsBackupDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Backup'**
  String get settingsBackupDialogTitle;

  /// No description provided for @settingsBackupStepPing.
  ///
  /// In it, this message translates to:
  /// **'Verifica connessione al server'**
  String get settingsBackupStepPing;

  /// No description provided for @settingsBackupStepUpload.
  ///
  /// In it, this message translates to:
  /// **'Caricamento dati'**
  String get settingsBackupStepUpload;

  /// No description provided for @settingsBackupStepUploadOk.
  ///
  /// In it, this message translates to:
  /// **'{count} record aggiornati'**
  String settingsBackupStepUploadOk(int count);

  /// No description provided for @settingsBackupStatsSection.
  ///
  /// In it, this message translates to:
  /// **'Dati remoti'**
  String get settingsBackupStatsSection;

  /// No description provided for @settingsBackupStatsLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento statistiche…'**
  String get settingsBackupStatsLoading;

  /// No description provided for @settingsBackupStatsReload.
  ///
  /// In it, this message translates to:
  /// **'Aggiorna'**
  String get settingsBackupStatsReload;

  /// No description provided for @settingsBackupStatsError.
  ///
  /// In it, this message translates to:
  /// **'Errore statistiche: {message}'**
  String settingsBackupStatsError(String message);

  /// No description provided for @settingsBackupStatsLabelVehicles.
  ///
  /// In it, this message translates to:
  /// **'Veicoli'**
  String get settingsBackupStatsLabelVehicles;

  /// Vehicle card stat label: number of refuels.
  ///
  /// In it, this message translates to:
  /// **'Rifornimenti'**
  String get vehicleStatRefuels;

  /// Vehicle card stat label: number of services.
  ///
  /// In it, this message translates to:
  /// **'Manutenzioni'**
  String get vehicleStatServices;

  /// No description provided for @settingsBackupStatsLabelRefuels.
  ///
  /// In it, this message translates to:
  /// **'Rifornimenti'**
  String get settingsBackupStatsLabelRefuels;

  /// No description provided for @settingsBackupStatsLabelServices.
  ///
  /// In it, this message translates to:
  /// **'Manutenzioni'**
  String get settingsBackupStatsLabelServices;

  /// No description provided for @settingsBackupStatsLabelServiceTypes.
  ///
  /// In it, this message translates to:
  /// **'Tipi serv.'**
  String get settingsBackupStatsLabelServiceTypes;

  /// No description provided for @settingsBackupStatsLabelServiceReminders.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get settingsBackupStatsLabelServiceReminders;

  /// No description provided for @settingsRestoreRun.
  ///
  /// In it, this message translates to:
  /// **'Ripristina dati'**
  String get settingsRestoreRun;

  /// No description provided for @settingsRestoreDialogTitle.
  ///
  /// In it, this message translates to:
  /// **'Ripristina dati'**
  String get settingsRestoreDialogTitle;

  /// No description provided for @settingsRestoreConfirmMessage.
  ///
  /// In it, this message translates to:
  /// **'Attenzione: questa operazione eliminerà tutti i dati locali e li sostituirà con quelli presenti sul server. L\'operazione non è reversibile. Continuare?'**
  String get settingsRestoreConfirmMessage;

  /// No description provided for @settingsRestoreStepPing.
  ///
  /// In it, this message translates to:
  /// **'Verifica connessione al server'**
  String get settingsRestoreStepPing;

  /// No description provided for @settingsRestoreStepImport.
  ///
  /// In it, this message translates to:
  /// **'Download e importazione dati'**
  String get settingsRestoreStepImport;

  /// No description provided for @settingsRestoreStepImportOk.
  ///
  /// In it, this message translates to:
  /// **'{count} record importati'**
  String settingsRestoreStepImportOk(int count);

  /// No description provided for @settingsVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione {version} (schema {schema})'**
  String settingsVersion(String version, int schema);

  /// No description provided for @navReports.
  ///
  /// In it, this message translates to:
  /// **'Report'**
  String get navReports;

  /// No description provided for @reportsPeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo'**
  String get reportsPeriod;

  /// No description provided for @reportsPeriodThisMonth.
  ///
  /// In it, this message translates to:
  /// **'Questo mese'**
  String get reportsPeriodThisMonth;

  /// No description provided for @reportsPeriodLast12Months.
  ///
  /// In it, this message translates to:
  /// **'Ultimi 12 mesi'**
  String get reportsPeriodLast12Months;

  /// No description provided for @reportsPeriodYearToDate.
  ///
  /// In it, this message translates to:
  /// **'Da inizio anno'**
  String get reportsPeriodYearToDate;

  /// No description provided for @reportsPeriodLastYear.
  ///
  /// In it, this message translates to:
  /// **'Anno scorso'**
  String get reportsPeriodLastYear;

  /// No description provided for @reportsPeriodAllTime.
  ///
  /// In it, this message translates to:
  /// **'Tutto il periodo'**
  String get reportsPeriodAllTime;

  /// No description provided for @reportsPeriodAllTimeHint.
  ///
  /// In it, this message translates to:
  /// **'Dal primo record a oggi'**
  String get reportsPeriodAllTimeHint;

  /// No description provided for @reportsPeriodCustom.
  ///
  /// In it, this message translates to:
  /// **'Intervallo personalizzato…'**
  String get reportsPeriodCustom;

  /// No description provided for @reportsPeriodCustomShort.
  ///
  /// In it, this message translates to:
  /// **'Personalizzato'**
  String get reportsPeriodCustomShort;

  /// No description provided for @reportsPeriodCustomHint.
  ///
  /// In it, this message translates to:
  /// **'Scegli data di inizio e fine'**
  String get reportsPeriodCustomHint;

  /// No description provided for @reportsPeriodRange.
  ///
  /// In it, this message translates to:
  /// **'{from} – {to}'**
  String reportsPeriodRange(String from, String to);

  /// No description provided for @reportsPeriodNoData.
  ///
  /// In it, this message translates to:
  /// **'Nessun dato'**
  String get reportsPeriodNoData;

  /// No description provided for @reportsPickerTitle.
  ///
  /// In it, this message translates to:
  /// **'Seleziona intervallo'**
  String get reportsPickerTitle;

  /// No description provided for @reportsGroupSpending.
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get reportsGroupSpending;

  /// No description provided for @reportsGroupFuelDistance.
  ///
  /// In it, this message translates to:
  /// **'Carburante e km'**
  String get reportsGroupFuelDistance;

  /// No description provided for @reportsGroupMaintenance.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione'**
  String get reportsGroupMaintenance;

  /// No description provided for @reportsSpendTitle.
  ///
  /// In it, this message translates to:
  /// **'Spesa'**
  String get reportsSpendTitle;

  /// No description provided for @reportsSpendTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale nel periodo'**
  String get reportsSpendTotal;

  /// No description provided for @reportsFuel.
  ///
  /// In it, this message translates to:
  /// **'Carburante'**
  String get reportsFuel;

  /// No description provided for @reportsServices.
  ///
  /// In it, this message translates to:
  /// **'Manutenzioni'**
  String get reportsServices;

  /// No description provided for @reportsRefuelCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 rifornimento} other{{count} rifornimenti}}'**
  String reportsRefuelCount(int count);

  /// No description provided for @reportsServiceCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 manutenzione} other{{count} manutenzioni}}'**
  String reportsServiceCount(int count);

  /// No description provided for @reportsPerVehicle.
  ///
  /// In it, this message translates to:
  /// **'Per veicolo'**
  String get reportsPerVehicle;

  /// No description provided for @reportsFuelAndServicesAmounts.
  ///
  /// In it, this message translates to:
  /// **'Carburante {fuel} · Manutenzioni {services}'**
  String reportsFuelAndServicesAmounts(String fuel, String services);

  /// No description provided for @reportsTrendTitle.
  ///
  /// In it, this message translates to:
  /// **'Andamento della spesa'**
  String get reportsTrendTitle;

  /// No description provided for @reportsPerMonth.
  ///
  /// In it, this message translates to:
  /// **'Per mese'**
  String get reportsPerMonth;

  /// No description provided for @reportsPerYear.
  ///
  /// In it, this message translates to:
  /// **'Per anno'**
  String get reportsPerYear;

  /// No description provided for @reportsTotal.
  ///
  /// In it, this message translates to:
  /// **'Totale'**
  String get reportsTotal;

  /// No description provided for @reportsTrendTooShort.
  ///
  /// In it, this message translates to:
  /// **'Andamento disponibile con un periodo di almeno 2 mesi'**
  String get reportsTrendTooShort;

  /// No description provided for @reportsShowTable.
  ///
  /// In it, this message translates to:
  /// **'Mostra tabella'**
  String get reportsShowTable;

  /// No description provided for @reportsShowChart.
  ///
  /// In it, this message translates to:
  /// **'Mostra grafico'**
  String get reportsShowChart;

  /// No description provided for @reportsTableMonth.
  ///
  /// In it, this message translates to:
  /// **'Mese'**
  String get reportsTableMonth;

  /// No description provided for @reportsTableYear.
  ///
  /// In it, this message translates to:
  /// **'Anno'**
  String get reportsTableYear;

  /// No description provided for @reportsTablePeriod.
  ///
  /// In it, this message translates to:
  /// **'Periodo'**
  String get reportsTablePeriod;

  /// No description provided for @reportsCostPerKmTitle.
  ///
  /// In it, this message translates to:
  /// **'Costo per km'**
  String get reportsCostPerKmTitle;

  /// No description provided for @reportsFuelOnly.
  ///
  /// In it, this message translates to:
  /// **'Solo carburante'**
  String get reportsFuelOnly;

  /// No description provided for @reportsFuelAndServices.
  ///
  /// In it, this message translates to:
  /// **'Carburante + manutenzioni'**
  String get reportsFuelAndServices;

  /// No description provided for @reportsCostPerKmBasis.
  ///
  /// In it, this message translates to:
  /// **'Su {km} percorsi nel periodo'**
  String reportsCostPerKmBasis(String km);

  /// No description provided for @reportsExcludedVehicles.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 veicolo escluso} other{{count} veicoli esclusi}}: km non disponibili nel periodo'**
  String reportsExcludedVehicles(int count);

  /// No description provided for @reportsBiggestTitle.
  ///
  /// In it, this message translates to:
  /// **'Spese più alte'**
  String get reportsBiggestTitle;

  /// No description provided for @reportsTopRefuel.
  ///
  /// In it, this message translates to:
  /// **'Rifornimento più caro'**
  String get reportsTopRefuel;

  /// No description provided for @reportsTopUnitPrice.
  ///
  /// In it, this message translates to:
  /// **'Prezzo al litro più alto'**
  String get reportsTopUnitPrice;

  /// No description provided for @reportsTopService.
  ///
  /// In it, this message translates to:
  /// **'Manutenzione più cara'**
  String get reportsTopService;

  /// No description provided for @reportsNoRecordInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessun record nel periodo'**
  String get reportsNoRecordInPeriod;

  /// No description provided for @reportsNoSpendingInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa nel periodo'**
  String get reportsNoSpendingInPeriod;

  /// No description provided for @reportsKmTitle.
  ///
  /// In it, this message translates to:
  /// **'Km percorsi'**
  String get reportsKmTitle;

  /// No description provided for @reportsKmPerMonth.
  ///
  /// In it, this message translates to:
  /// **'{km}/mese'**
  String reportsKmPerMonth(String km);

  /// No description provided for @reportsKmRange.
  ///
  /// In it, this message translates to:
  /// **'Da {startKm} ({startDate}) a {endKm} ({endDate})'**
  String reportsKmRange(
    String startKm,
    String startDate,
    String endKm,
    String endDate,
  );

  /// No description provided for @reportsRefuelsTitle.
  ///
  /// In it, this message translates to:
  /// **'Rifornimenti'**
  String get reportsRefuelsTitle;

  /// No description provided for @reportsAvgInterval.
  ///
  /// In it, this message translates to:
  /// **'Intervallo medio'**
  String get reportsAvgInterval;

  /// No description provided for @reportsDays.
  ///
  /// In it, this message translates to:
  /// **'{days} giorni'**
  String reportsDays(String days);

  /// No description provided for @reportsEveryDays.
  ///
  /// In it, this message translates to:
  /// **'Ogni {days} giorni'**
  String reportsEveryDays(String days);

  /// No description provided for @reportsTotalQuantity.
  ///
  /// In it, this message translates to:
  /// **'Litri totali'**
  String get reportsTotalQuantity;

  /// No description provided for @reportsPerRefuel.
  ///
  /// In it, this message translates to:
  /// **'Per rifornimento'**
  String get reportsPerRefuel;

  /// No description provided for @reportsAvgSpend.
  ///
  /// In it, this message translates to:
  /// **'Spesa media'**
  String get reportsAvgSpend;

  /// No description provided for @reportsQuantityInTotal.
  ///
  /// In it, this message translates to:
  /// **'{quantity} in totale'**
  String reportsQuantityInTotal(String quantity);

  /// No description provided for @reportsNoRefuelsInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessun rifornimento nel periodo'**
  String get reportsNoRefuelsInPeriod;

  /// No description provided for @reportsConsumptionTitle.
  ///
  /// In it, this message translates to:
  /// **'Consumo'**
  String get reportsConsumptionTitle;

  /// No description provided for @reportsFullToFull.
  ///
  /// In it, this message translates to:
  /// **'Da pieno a pieno · {count, plural, =1{1 tratto} other{{count} tratti}}'**
  String reportsFullToFull(int count);

  /// No description provided for @reportsStretches.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 tratto} other{{count} tratti}}'**
  String reportsStretches(int count);

  /// No description provided for @reportsEstimated.
  ///
  /// In it, this message translates to:
  /// **'Stimato'**
  String get reportsEstimated;

  /// No description provided for @reportsEstimatedPairs.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 coppia di rifornimenti} other{{count} coppie di rifornimenti}}'**
  String reportsEstimatedPairs(int count);

  /// No description provided for @reportsPeriodAverage.
  ///
  /// In it, this message translates to:
  /// **'Media del periodo'**
  String get reportsPeriodAverage;

  /// No description provided for @reportsSelectVehicleForTrend.
  ///
  /// In it, this message translates to:
  /// **'Seleziona un veicolo per vedere l\'andamento'**
  String get reportsSelectVehicleForTrend;

  /// No description provided for @reportsConsumptionHelp.
  ///
  /// In it, this message translates to:
  /// **'Come si calcola il consumo'**
  String get reportsConsumptionHelp;

  /// No description provided for @reportsConsumptionHelpFull.
  ///
  /// In it, this message translates to:
  /// **'Da pieno a pieno. Km fra due rifornimenti col pieno (livello serbatoio 100%), diviso i litri messi da un pieno all\'altro. È il valore preciso.'**
  String get reportsConsumptionHelpFull;

  /// No description provided for @reportsConsumptionHelpEstimated.
  ///
  /// In it, this message translates to:
  /// **'Stimato. Se nel periodo non c\'è un tratto fra due pieni: km fra rifornimenti consecutivi, diviso i litri dell\'ultimo. Per un valore preciso segna il pieno quando fai rifornimento.'**
  String get reportsConsumptionHelpEstimated;

  /// No description provided for @reportsConsumptionHelpMissing.
  ///
  /// In it, this message translates to:
  /// **'Un rifornimento non registrato fa sembrare il consumo migliore del reale.'**
  String get reportsConsumptionHelpMissing;

  /// No description provided for @reportsFuelPriceTitle.
  ///
  /// In it, this message translates to:
  /// **'Prezzo del carburante'**
  String get reportsFuelPriceTitle;

  /// No description provided for @reportsPriceRange.
  ///
  /// In it, this message translates to:
  /// **'Da {min} a {max}'**
  String reportsPriceRange(String min, String max);

  /// No description provided for @reportsRemindersTitle.
  ///
  /// In it, this message translates to:
  /// **'Promemoria'**
  String get reportsRemindersTitle;

  /// No description provided for @reportsOverdueCount.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 scaduto} other{{count} scaduti}}'**
  String reportsOverdueCount(int count);

  /// No description provided for @reportsDueSoonCount.
  ///
  /// In it, this message translates to:
  /// **'{count} in scadenza'**
  String reportsDueSoonCount(int count);

  /// No description provided for @reportsAllUpToDate.
  ///
  /// In it, this message translates to:
  /// **'Tutti in regola'**
  String get reportsAllUpToDate;

  /// No description provided for @reportsOutOf.
  ///
  /// In it, this message translates to:
  /// **'su {total}'**
  String reportsOutOf(String total);

  /// No description provided for @reportsNextReminder.
  ///
  /// In it, this message translates to:
  /// **'Prossimo'**
  String get reportsNextReminder;

  /// No description provided for @reportsSeeReminders.
  ///
  /// In it, this message translates to:
  /// **'Vedi promemoria'**
  String get reportsSeeReminders;

  /// No description provided for @reportsNoReminders.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria'**
  String get reportsNoReminders;

  /// No description provided for @reportsNoRemindersVehicle.
  ///
  /// In it, this message translates to:
  /// **'Nessun promemoria per questo veicolo'**
  String get reportsNoRemindersVehicle;

  /// No description provided for @reportsByTypeTitle.
  ///
  /// In it, this message translates to:
  /// **'Spesa per tipo'**
  String get reportsByTypeTitle;

  /// No description provided for @reportsNoServicesInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna manutenzione nel periodo'**
  String get reportsNoServicesInPeriod;

  /// No description provided for @reportsUnknownType.
  ///
  /// In it, this message translates to:
  /// **'Tipo sconosciuto'**
  String get reportsUnknownType;

  /// No description provided for @reportsLastServiceTitle.
  ///
  /// In it, this message translates to:
  /// **'Ultima manutenzione per tipo'**
  String get reportsLastServiceTitle;

  /// No description provided for @reportsDaysAgo.
  ///
  /// In it, this message translates to:
  /// **'{days, plural, =0{oggi} =1{1 giorno fa} other{{days} giorni fa}}'**
  String reportsDaysAgo(int days);

  /// No description provided for @reportsKmAgo.
  ///
  /// In it, this message translates to:
  /// **'{km} fa'**
  String reportsKmAgo(String km);

  /// No description provided for @reportsNoServicesRecorded.
  ///
  /// In it, this message translates to:
  /// **'Nessuna manutenzione registrata'**
  String get reportsNoServicesRecorded;

  /// No description provided for @reportsLoadError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare i report'**
  String get reportsLoadError;

  /// No description provided for @reportsRetry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get reportsRetry;

  /// No description provided for @reportsNoVehicles.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un veicolo per vedere i report'**
  String get reportsNoVehicles;

  /// No description provided for @reportsGoToVehicles.
  ///
  /// In it, this message translates to:
  /// **'Vai ai veicoli'**
  String get reportsGoToVehicles;

  /// No description provided for @reportsNoDataInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessun rifornimento o manutenzione nel periodo'**
  String get reportsNoDataInPeriod;

  /// No description provided for @reportsShowAllTime.
  ///
  /// In it, this message translates to:
  /// **'Mostra tutto il periodo'**
  String get reportsShowAllTime;

  /// No description provided for @reportsNotAvailable.
  ///
  /// In it, this message translates to:
  /// **'Non disponibile'**
  String get reportsNotAvailable;

  /// No description provided for @reportsReasonNoReadingInPeriod.
  ///
  /// In it, this message translates to:
  /// **'Nessuna lettura del contachilometri nel periodo'**
  String get reportsReasonNoReadingInPeriod;

  /// No description provided for @reportsReasonSingleReading.
  ///
  /// In it, this message translates to:
  /// **'Una sola lettura del contachilometri: ne servono due'**
  String get reportsReasonSingleReading;

  /// No description provided for @reportsReasonInconsistentOdometer.
  ///
  /// In it, this message translates to:
  /// **'Letture del contachilometri incoerenti'**
  String get reportsReasonInconsistentOdometer;

  /// No description provided for @reportsReasonZeroKm.
  ///
  /// In it, this message translates to:
  /// **'Nessun km percorso nel periodo'**
  String get reportsReasonZeroKm;

  /// No description provided for @reportsReasonNoConsumptionPair.
  ///
  /// In it, this message translates to:
  /// **'Servono due rifornimenti con chilometraggio'**
  String get reportsReasonNoConsumptionPair;

  /// No description provided for @reportsReasonOneRefuel.
  ///
  /// In it, this message translates to:
  /// **'Serve più di un rifornimento'**
  String get reportsReasonOneRefuel;

  /// No description provided for @reportsChartBucket.
  ///
  /// In it, this message translates to:
  /// **'{bucket}: {values}'**
  String reportsChartBucket(String bucket, String values);

  /// Accessible name of a chart: the series names, then by month or by year (granularity: month or year).
  ///
  /// In it, this message translates to:
  /// **'{series} {granularity, select, year{per anno} other{per mese}}'**
  String reportsChartSemantics(String series, String granularity);

  /// No description provided for @reminderOverdueBadge.
  ///
  /// In it, this message translates to:
  /// **'Scaduto'**
  String get reminderOverdueBadge;

  /// No description provided for @settingsBackupPingNotExecuted.
  ///
  /// In it, this message translates to:
  /// **'Ping non ancora eseguito'**
  String get settingsBackupPingNotExecuted;

  /// No description provided for @errorBackupVersionMismatch.
  ///
  /// In it, this message translates to:
  /// **'Versione payload non compatibile con il server'**
  String get errorBackupVersionMismatch;

  /// No description provided for @errorBackupServer.
  ///
  /// In it, this message translates to:
  /// **'Errore server: {code}'**
  String errorBackupServer(String code);

  /// No description provided for @errorBackupEmptyResponse.
  ///
  /// In it, this message translates to:
  /// **'Risposta vuota dal server'**
  String get errorBackupEmptyResponse;

  /// No description provided for @errorServerUnreachable.
  ///
  /// In it, this message translates to:
  /// **'Server non raggiungibile'**
  String get errorServerUnreachable;

  /// No description provided for @cdClearBackupUrl.
  ///
  /// In it, this message translates to:
  /// **'Cancella URL'**
  String get cdClearBackupUrl;

  /// No description provided for @cdClearApiKey.
  ///
  /// In it, this message translates to:
  /// **'Cancella API key'**
  String get cdClearApiKey;

  /// No description provided for @backupStepRunning.
  ///
  /// In it, this message translates to:
  /// **'In corso'**
  String get backupStepRunning;

  /// No description provided for @backupStepSuccess.
  ///
  /// In it, this message translates to:
  /// **'Completato'**
  String get backupStepSuccess;

  /// No description provided for @backupStepError.
  ///
  /// In it, this message translates to:
  /// **'Non riuscito'**
  String get backupStepError;

  /// No description provided for @cdTankStatus.
  ///
  /// In it, this message translates to:
  /// **'Livello serbatoio: {percent}%'**
  String cdTankStatus(int percent);

  /// No description provided for @cdSelectIcon.
  ///
  /// In it, this message translates to:
  /// **'Icona {icon}'**
  String cdSelectIcon(String icon);

  /// No description provided for @colorWhite.
  ///
  /// In it, this message translates to:
  /// **'Bianco'**
  String get colorWhite;

  /// No description provided for @colorRed.
  ///
  /// In it, this message translates to:
  /// **'Rosso'**
  String get colorRed;

  /// No description provided for @colorBlue.
  ///
  /// In it, this message translates to:
  /// **'Blu'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In it, this message translates to:
  /// **'Verde'**
  String get colorGreen;

  /// No description provided for @colorYellow.
  ///
  /// In it, this message translates to:
  /// **'Giallo'**
  String get colorYellow;

  /// No description provided for @colorBrown.
  ///
  /// In it, this message translates to:
  /// **'Marrone'**
  String get colorBrown;

  /// No description provided for @colorOrange.
  ///
  /// In it, this message translates to:
  /// **'Arancione'**
  String get colorOrange;

  /// No description provided for @colorPink.
  ///
  /// In it, this message translates to:
  /// **'Rosa'**
  String get colorPink;

  /// No description provided for @colorPurple.
  ///
  /// In it, this message translates to:
  /// **'Viola'**
  String get colorPurple;

  /// No description provided for @vehicleLabelWithPlate.
  ///
  /// In it, this message translates to:
  /// **'{brand} {model} ({plate})'**
  String vehicleLabelWithPlate(String brand, String model, String plate);

  /// No description provided for @vehicleLabel.
  ///
  /// In it, this message translates to:
  /// **'{brand} {model}'**
  String vehicleLabel(String brand, String model);

  /// No description provided for @vehicleStatValue.
  ///
  /// In it, this message translates to:
  /// **': {value}'**
  String vehicleStatValue(String value);

  /// No description provided for @unitKm.
  ///
  /// In it, this message translates to:
  /// **'{value} km'**
  String unitKm(String value);

  /// No description provided for @unitCostPerKm.
  ///
  /// In it, this message translates to:
  /// **'{value} {currency}/km'**
  String unitCostPerKm(String value, String currency);

  /// No description provided for @unitDistancePerFuel.
  ///
  /// In it, this message translates to:
  /// **'{value} km/{fuelUnit}'**
  String unitDistancePerFuel(String value, String fuelUnit);

  /// No description provided for @unitFuelPer100km.
  ///
  /// In it, this message translates to:
  /// **'{value} {fuelUnit}/100km'**
  String unitFuelPer100km(String value, String fuelUnit);

  /// No description provided for @unitPricePerFuel.
  ///
  /// In it, this message translates to:
  /// **'{value} {currency}/{fuelUnit}'**
  String unitPricePerFuel(String value, String currency, String fuelUnit);

  /// Record card overflow menu item that opens the edit form.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get actionEdit;

  /// Tooltip of the record card overflow (more_vert) button.
  ///
  /// In it, this message translates to:
  /// **'Altre azioni'**
  String get cdMoreActions;

  /// Reminder status chip when at least 90% of the interval has been driven (design decision 5).
  ///
  /// In it, this message translates to:
  /// **'In scadenza'**
  String get reminderDueSoon;

  /// Form field error when a price, quantity or amount is zero or negative (decision D4).
  ///
  /// In it, this message translates to:
  /// **'Inserisci un valore maggiore di zero'**
  String get errorNotPositive;

  /// Tooltip of the calendar button of a form date field.
  ///
  /// In it, this message translates to:
  /// **'Scegli data'**
  String get cdPickDate;

  /// Tooltip of the clear button of an optional form date field.
  ///
  /// In it, this message translates to:
  /// **'Cancella data'**
  String get cdClearDate;

  /// Supporting text of the refuel quantity field while it is computed from the total and unit price.
  ///
  /// In it, this message translates to:
  /// **'Calcolato da prezzo totale e unitario'**
  String get helperLitersComputed;

  /// Legend of the consumption trend line, e.g. km/L per mese (granularity: month or year).
  ///
  /// In it, this message translates to:
  /// **'{unit} {granularity, select, year{per anno} other{per mese}}'**
  String reportsConsumptionTrendLegend(String unit, String granularity);

  /// Caption above the fuel price chart (granularity: month or year).
  ///
  /// In it, this message translates to:
  /// **'Media €/L {granularity, select, year{per anno} other{per mese}}'**
  String reportsAvgPricePerLitreTrend(String granularity);

  /// Per-vehicle cost per km subtitle: the fuel-only cost per km.
  ///
  /// In it, this message translates to:
  /// **'Solo carburante {value}'**
  String reportsFuelOnlyValue(String value);

  /// Two facts on one line, separated by a middle dot.
  ///
  /// In it, this message translates to:
  /// **'{first} · {second}'**
  String reportsDotSeparated(String first, String second);

  /// A series and its value in a chart bucket's accessible label, e.g. Carburante €93,05.
  ///
  /// In it, this message translates to:
  /// **'{series} {value}'**
  String reportsSeriesValue(String series, String value);

  /// A chart table column header: a series name and its unit, e.g. Benzina €/L.
  ///
  /// In it, this message translates to:
  /// **'{name} {unit}'**
  String reportsNameWithUnit(String name, String unit);

  /// Accessible label of the period button.
  ///
  /// In it, this message translates to:
  /// **'Periodo: {period}, {range}'**
  String reportsPeriodButtonSemantics(String period, String range);

  /// Accessible label of the fuel vs services bar: amounts and shares.
  ///
  /// In it, this message translates to:
  /// **'Carburante {fuel} ({fuelShare}), manutenzioni {services} ({servicesShare})'**
  String reportsSpendBarSemantics(
    String fuel,
    String fuelShare,
    String services,
    String servicesShare,
  );

  /// Accessible label of a vehicle's spend bar: total, share of the period total, and the amounts.
  ///
  /// In it, this message translates to:
  /// **'{vehicle}: {total}, {share} del totale; carburante {fuel}, manutenzioni {services}'**
  String reportsVehicleSpendSemantics(
    String vehicle,
    String total,
    String share,
    String fuel,
    String services,
  );

  /// Reminder form: the time interval field, next to the unit dropdown.
  ///
  /// In it, this message translates to:
  /// **'Ogni (tempo)'**
  String get labelEveryTime;

  /// No description provided for @labelIntervalUnit.
  ///
  /// In it, this message translates to:
  /// **'Unità'**
  String get labelIntervalUnit;

  /// No description provided for @intervalUnitDays.
  ///
  /// In it, this message translates to:
  /// **'giorni'**
  String get intervalUnitDays;

  /// No description provided for @intervalUnitMonths.
  ///
  /// In it, this message translates to:
  /// **'mesi'**
  String get intervalUnitMonths;

  /// No description provided for @intervalUnitYears.
  ///
  /// In it, this message translates to:
  /// **'anni'**
  String get intervalUnitYears;

  /// Reminder form error when both the km and the time interval are empty.
  ///
  /// In it, this message translates to:
  /// **'Inserisci almeno un intervallo: in km, di tempo o entrambi'**
  String get errorNoReminderThreshold;

  /// No description provided for @errorTooLarge.
  ///
  /// In it, this message translates to:
  /// **'Valore troppo alto'**
  String get errorTooLarge;

  /// Reminder form: the time interval is above the unit's limit; interval is e.g. '120 mesi'.
  ///
  /// In it, this message translates to:
  /// **'Al massimo {interval}'**
  String errorIntervalTooLarge(String interval);

  /// No description provided for @reminderIntervalDays.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 giorno} other{{count} giorni}}'**
  String reminderIntervalDays(int count);

  /// No description provided for @reminderIntervalMonths.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mese} other{{count} mesi}}'**
  String reminderIntervalMonths(int count);

  /// No description provided for @reminderIntervalYears.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 anno} other{{count} anni}}'**
  String reminderIntervalYears(int count);

  /// No description provided for @reminderEveryInterval.
  ///
  /// In it, this message translates to:
  /// **'Ogni {interval}'**
  String reminderEveryInterval(String interval);

  /// A reminder due at whichever comes first, e.g. 'Ogni 15.000 km o 1 anno'.
  ///
  /// In it, this message translates to:
  /// **'Ogni {km} km o {interval}'**
  String reminderEveryKmOrInterval(int km, String interval);

  /// No description provided for @reminderDueAtKm.
  ///
  /// In it, this message translates to:
  /// **'Scade a {km} km'**
  String reminderDueAtKm(int km);

  /// No description provided for @reminderDueOn.
  ///
  /// In it, this message translates to:
  /// **'Scade il {date}'**
  String reminderDueOn(String date);

  /// No description provided for @reminderDueToday.
  ///
  /// In it, this message translates to:
  /// **'Scade oggi'**
  String get reminderDueToday;

  /// No description provided for @reminderDaysLeft.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Manca 1 giorno} other{Mancano {count} giorni}}'**
  String reminderDaysLeft(int count);

  /// No description provided for @reminderMonthsLeft.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Manca 1 mese} other{Mancano {count} mesi}}'**
  String reminderMonthsLeft(int count);

  /// No description provided for @reminderOverdueByDays.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Scaduto da 1 giorno} other{Scaduto da {count} giorni}}'**
  String reminderOverdueByDays(int count);

  /// No description provided for @reminderOverdueByMonths.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Scaduto da 1 mese} other{Scaduto da {count} mesi}}'**
  String reminderOverdueByMonths(int count);

  /// Name of the Android notification channel of overdue reminders, shown in the system settings.
  ///
  /// In it, this message translates to:
  /// **'Promemoria scaduti'**
  String get notificationChannelName;

  /// Description of the Android notification channel of overdue reminders, shown in the system settings.
  ///
  /// In it, this message translates to:
  /// **'Un avviso al giorno per ogni promemoria di manutenzione scaduto'**
  String get notificationChannelDescription;

  /// Title of the daily notification of an overdue service reminder.
  ///
  /// In it, this message translates to:
  /// **'{serviceType} scaduto'**
  String notificationOverdueTitle(String serviceType);

  /// Body of the daily notification of an overdue service reminder: the vehicle, then which thresholds are overdue.
  ///
  /// In it, this message translates to:
  /// **'{vehicle}: {details}'**
  String notificationOverdueBody(String vehicle, String details);

  /// Overdue km part of a reminder notification body; km is already formatted.
  ///
  /// In it, this message translates to:
  /// **'superato di {km} km'**
  String notificationOverdueKm(String km);

  /// Overdue date part of a reminder notification body; date is dd/MM/yyyy.
  ///
  /// In it, this message translates to:
  /// **'scaduto il {date}'**
  String notificationOverdueDate(String date);

  /// Joins the km part and the date part of a reminder notification body when both thresholds are overdue.
  ///
  /// In it, this message translates to:
  /// **'{km} e {date}'**
  String notificationOverdueBoth(String km, String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
