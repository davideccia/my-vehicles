// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'My Vehicles';

  @override
  String get navVehicles => 'Vehicles';

  @override
  String get fuelTypePetrol => 'Petrol';

  @override
  String get fuelTypeDiesel => 'Diesel';

  @override
  String get fuelTypeElectric => 'Electric';

  @override
  String get fuelTypeHybrid => 'Hybrid';

  @override
  String get fuelTypeLpg => 'LPG';

  @override
  String get fuelTypeCng => 'CNG';

  @override
  String get labelPlateNumber => 'Plate number';

  @override
  String get labelBrand => 'Brand';

  @override
  String get labelModel => 'Model';

  @override
  String get labelYear => 'Year';

  @override
  String get labelFuelType => 'Fuel type';

  @override
  String get labelPurchaseDate => 'Purchase date';

  @override
  String get labelPurchaseOdometer => 'Purchase odometer (km)';

  @override
  String get labelColor => 'Color';

  @override
  String get labelCustomColor => 'Custom color';

  @override
  String get labelOdometer => 'Odometer (km)';

  @override
  String get actionAddVehicle => 'Add vehicle';

  @override
  String get actionEditVehicle => 'Edit vehicle';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionOk => 'OK';

  @override
  String get actionDelete => 'Delete';

  @override
  String get vehiclesEmpty => 'No vehicles added';

  @override
  String get vehiclesLoadingError => 'Error loading vehicles';

  @override
  String get cdDeleteVehicle => 'Delete vehicle';

  @override
  String get cdEditVehicle => 'Edit vehicle';

  @override
  String get errorRequiredField => 'Required field';

  @override
  String get errorInvalidYear => 'Invalid year';

  @override
  String errorOdometerTooLow(int minKm) {
    final intl.NumberFormat minKmNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String minKmString = minKmNumberFormat.format(minKm);

    return 'Odometer must be at least $minKmString km';
  }

  @override
  String get navRefuels => 'Refuels';

  @override
  String get labelDate => 'Date';

  @override
  String get labelUnitPrice => 'Unit price (€/L)';

  @override
  String get labelLiters => 'Liters';

  @override
  String get labelTotalPrice => 'Total price (€)';

  @override
  String get labelTankStatus => 'Tank level';

  @override
  String get labelPlace => 'Place (optional)';

  @override
  String get labelVehicle => 'Vehicle';

  @override
  String get actionAddRefuel => 'Add refuel';

  @override
  String get actionEditRefuel => 'Edit refuel';

  @override
  String get refuelsEmpty => 'No refuels added';

  @override
  String get refuelsLoadingError => 'Error loading refuels';

  @override
  String get cdEditRefuel => 'Edit refuel';

  @override
  String get cdDeleteRefuel => 'Delete refuel';

  @override
  String get errorVehicleHasRefuels =>
      'Cannot delete: the vehicle has associated refuels';

  @override
  String get errorVehicleHasServices =>
      'Cannot delete: the vehicle has associated services';

  @override
  String get errorVehicleHasServiceReminders =>
      'Cannot delete: the vehicle has associated reminders';

  @override
  String get errorServiceTypeHasServices =>
      'Cannot delete: the service type has associated services';

  @override
  String get errorServiceTypeHasServiceReminders =>
      'Cannot delete: the service type has associated reminders';

  @override
  String get errorVehicleDuplicatePlate =>
      'A vehicle with this plate already exists';

  @override
  String get errorUnknown => 'Unknown error';

  @override
  String get errorSettingsSave => 'Could not save the setting';

  @override
  String get navServices => 'Services';

  @override
  String get navBarServices => 'Service';

  @override
  String get navServiceTypes => 'Service types';

  @override
  String get actionAddServiceType => 'Add type';

  @override
  String get actionEditServiceType => 'Edit type';

  @override
  String get actionManageServiceTypes => 'Manage types';

  @override
  String get labelServiceTypeLabel => 'Name';

  @override
  String get labelServiceTypeIcon => 'Icon';

  @override
  String get labelSearchIcons => 'Search icons';

  @override
  String get cdClearIconSearch => 'Clear search';

  @override
  String get labelNoIconsFound => 'No icons found';

  @override
  String get serviceTypesEmpty => 'No types added';

  @override
  String get servicesEmpty => 'No services added';

  @override
  String get servicesLoadingError => 'Error loading services';

  @override
  String get actionAddService => 'Add service';

  @override
  String get actionEditService => 'Edit service';

  @override
  String get actionManageServices => 'Manage services';

  @override
  String get labelServiceType => 'Service type';

  @override
  String get labelAmount => 'Amount (€)';

  @override
  String get labelNotes => 'Notes (optional)';

  @override
  String get cdEditService => 'Edit service';

  @override
  String get cdDeleteService => 'Delete service';

  @override
  String get cdEditServiceType => 'Edit type';

  @override
  String get cdDeleteServiceType => 'Delete type';

  @override
  String get cdBack => 'Back';

  @override
  String get navSettings => 'Settings';

  @override
  String get navBarSettings => 'Settings';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsThemeSection => 'Theme';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsNotificationsOverdue => 'Overdue reminders';

  @override
  String get settingsNotificationsOverdueHint =>
      'A notification at 10:00 for each overdue reminder';

  @override
  String get settingsNotificationsDenied =>
      'Notifications not allowed: turn them on in the system settings';

  @override
  String get fuelUnitLiters => 'Liters (L)';

  @override
  String get labelFuelUnit => 'Fuel unit';

  @override
  String get settingsFuelUnitSection => 'Fuel unit';

  @override
  String get settingsFuelUnitLiters => 'Liters (L)';

  @override
  String get settingsFuelUnitGallons => 'Gallons (gal)';

  @override
  String get settingsFuelUnitKwh => 'Kilowatt-hours (kWh)';

  @override
  String get navServiceReminders => 'Reminders';

  @override
  String get actionManageServiceReminders => 'Manage reminders';

  @override
  String get actionAddServiceReminder => 'Add reminder';

  @override
  String get actionEditServiceReminder => 'Edit reminder';

  @override
  String get serviceRemindersEmpty => 'No reminders added';

  @override
  String get serviceRemindersLoadingError => 'Error loading reminders';

  @override
  String get labelEveryKm => 'Every (km)';

  @override
  String get cdEditServiceReminder => 'Edit reminder';

  @override
  String get cdDeleteServiceReminder => 'Delete reminder';

  @override
  String get reminderExpired => 'Expired';

  @override
  String reminderEveryKm(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Every $kmString km';
  }

  @override
  String reminderNextDue(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Next due: $kmString km';
  }

  @override
  String reminderRemaining(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return '$kmString km remaining';
  }

  @override
  String reminderOverdueBy(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Overdue by $kmString km';
  }

  @override
  String get reminderFilterAllVehicles => 'All vehicles';

  @override
  String get reminderOverdueAlertBanner =>
      'One or more reminders require attention';

  @override
  String get reminderLastServicePrefix => 'Last service:';

  @override
  String get reminderOdometerCurrent => 'Current';

  @override
  String get reminderOdometerLastService => 'Last';

  @override
  String get reminderOdometerRecommended => 'Due';

  @override
  String get dialogDeleteTitle => 'Confirm deletion';

  @override
  String get dialogDeleteMessage =>
      'Are you sure you want to delete this item? This action cannot be undone.';

  @override
  String get dialogSeedTitle => 'Demo data reset';

  @override
  String get dialogSeedMessage =>
      'This action will delete all existing data and insert preset sample data. This action cannot be undone.';

  @override
  String get actionSeedConfirm => 'Reset';

  @override
  String get settingsBackupSection => 'Backup';

  @override
  String get settingsBackupAgentUrlLabel => 'Backup agent URL';

  @override
  String get settingsBackupAgentUrlPlaceholder =>
      'e.g. http://192.168.1.100:3000';

  @override
  String get settingsBackupUrlError =>
      'Invalid URL (must start with http:// or https://)';

  @override
  String get settingsBackupApiKeyLabel => 'API key';

  @override
  String get settingsBackupApiKeyPlaceholder => 'Enter the API key';

  @override
  String get settingsBackupApiKeyError => 'API key required';

  @override
  String get settingsBackupTestConnection => 'Test connection';

  @override
  String settingsBackupPingOk(String timestamp) {
    return 'OK — $timestamp';
  }

  @override
  String settingsBackupPingError(String message) {
    return 'Error: $message';
  }

  @override
  String get settingsBackupRun => 'Run backup';

  @override
  String settingsBackupOk(int count) {
    return 'Backup completed: $count records updated';
  }

  @override
  String settingsBackupError(String message) {
    return 'Backup failed: $message';
  }

  @override
  String get settingsBackupDialogTitle => 'Backup';

  @override
  String get settingsBackupStepPing => 'Check server connection';

  @override
  String get settingsBackupStepUpload => 'Uploading data';

  @override
  String settingsBackupStepUploadOk(int count) {
    return '$count records updated';
  }

  @override
  String get settingsBackupStatsSection => 'Remote data';

  @override
  String get settingsBackupStatsLoading => 'Loading stats…';

  @override
  String get settingsBackupStatsReload => 'Reload';

  @override
  String settingsBackupStatsError(String message) {
    return 'Stats error: $message';
  }

  @override
  String get settingsBackupStatsLabelVehicles => 'Vehicles';

  @override
  String get vehicleStatRefuels => 'Refuels';

  @override
  String get vehicleStatServices => 'Services';

  @override
  String get settingsBackupStatsLabelRefuels => 'Refuels';

  @override
  String get settingsBackupStatsLabelServices => 'Services';

  @override
  String get settingsBackupStatsLabelServiceTypes => 'Serv. types';

  @override
  String get settingsBackupStatsLabelServiceReminders => 'Reminders';

  @override
  String get settingsRestoreRun => 'Restore data';

  @override
  String get settingsRestoreDialogTitle => 'Restore data';

  @override
  String get settingsRestoreConfirmMessage =>
      'Warning: this operation will delete all local data and replace it with data from the server. This cannot be undone. Continue?';

  @override
  String get settingsRestoreStepPing => 'Check server connection';

  @override
  String get settingsRestoreStepImport => 'Download and import data';

  @override
  String settingsRestoreStepImportOk(int count) {
    return '$count records imported';
  }

  @override
  String settingsVersion(String version, int schema) {
    return 'Version $version (schema $schema)';
  }

  @override
  String get navReports => 'Reports';

  @override
  String get reportsPeriod => 'Period';

  @override
  String get reportsPeriodThisMonth => 'This month';

  @override
  String get reportsPeriodLast12Months => 'Last 12 months';

  @override
  String get reportsPeriodYearToDate => 'Year to date';

  @override
  String get reportsPeriodLastYear => 'Last year';

  @override
  String get reportsPeriodAllTime => 'All time';

  @override
  String get reportsPeriodAllTimeHint => 'From the first record to today';

  @override
  String get reportsPeriodCustom => 'Custom range…';

  @override
  String get reportsPeriodCustomShort => 'Custom';

  @override
  String get reportsPeriodCustomHint => 'Choose start and end date';

  @override
  String reportsPeriodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportsPeriodNoData => 'No data';

  @override
  String get reportsPickerTitle => 'Select range';

  @override
  String get reportsGroupSpending => 'Spending';

  @override
  String get reportsGroupFuelDistance => 'Fuel and distance';

  @override
  String get reportsGroupMaintenance => 'Maintenance';

  @override
  String get reportsSpendTitle => 'Spending';

  @override
  String get reportsSpendTotal => 'Total in period';

  @override
  String get reportsFuel => 'Fuel';

  @override
  String get reportsServices => 'Services';

  @override
  String reportsRefuelCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count refuels',
      one: '1 refuel',
    );
    return '$_temp0';
  }

  @override
  String reportsServiceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count services',
      one: '1 service',
    );
    return '$_temp0';
  }

  @override
  String get reportsPerVehicle => 'By vehicle';

  @override
  String reportsFuelAndServicesAmounts(String fuel, String services) {
    return 'Fuel $fuel · Services $services';
  }

  @override
  String get reportsTrendTitle => 'Spending over time';

  @override
  String get reportsPerMonth => 'By month';

  @override
  String get reportsPerYear => 'By year';

  @override
  String get reportsTotal => 'Total';

  @override
  String get reportsTrendTooShort =>
      'Trend available for periods of 2 months or more';

  @override
  String get reportsShowTable => 'Show table';

  @override
  String get reportsShowChart => 'Show chart';

  @override
  String get reportsTableMonth => 'Month';

  @override
  String get reportsTableYear => 'Year';

  @override
  String get reportsTablePeriod => 'Period';

  @override
  String get reportsCostPerKmTitle => 'Cost per km';

  @override
  String get reportsFuelOnly => 'Fuel only';

  @override
  String get reportsFuelAndServices => 'Fuel + services';

  @override
  String reportsCostPerKmBasis(String km) {
    return 'Over $km driven in the period';
  }

  @override
  String reportsExcludedVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles left out',
      one: '1 vehicle left out',
    );
    return '$_temp0: no distance available in the period';
  }

  @override
  String get reportsBiggestTitle => 'Biggest expenses';

  @override
  String get reportsTopRefuel => 'Most expensive refuel';

  @override
  String get reportsTopUnitPrice => 'Highest price per litre';

  @override
  String get reportsTopService => 'Most expensive service';

  @override
  String get reportsNoRecordInPeriod => 'No record in the period';

  @override
  String get reportsNoSpendingInPeriod => 'No spending in the period';

  @override
  String get reportsKmTitle => 'Distance driven';

  @override
  String reportsKmPerMonth(String km) {
    return '$km/month';
  }

  @override
  String reportsKmRange(
    String startKm,
    String startDate,
    String endKm,
    String endDate,
  ) {
    return 'From $startKm ($startDate) to $endKm ($endDate)';
  }

  @override
  String get reportsRefuelsTitle => 'Refuels';

  @override
  String get reportsAvgInterval => 'Average interval';

  @override
  String reportsDays(String days) {
    return '$days days';
  }

  @override
  String reportsEveryDays(String days) {
    return 'Every $days days';
  }

  @override
  String get reportsTotalQuantity => 'Total litres';

  @override
  String get reportsPerRefuel => 'Per refuel';

  @override
  String get reportsAvgSpend => 'Average spend';

  @override
  String reportsQuantityInTotal(String quantity) {
    return '$quantity in total';
  }

  @override
  String get reportsNoRefuelsInPeriod => 'No refuels in the period';

  @override
  String get reportsConsumptionTitle => 'Fuel economy';

  @override
  String reportsFullToFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stretches',
      one: '1 stretch',
    );
    return 'Full to full · $_temp0';
  }

  @override
  String reportsStretches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stretches',
      one: '1 stretch',
    );
    return '$_temp0';
  }

  @override
  String get reportsEstimated => 'Estimated';

  @override
  String reportsEstimatedPairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pairs of refuels',
      one: '1 pair of refuels',
    );
    return '$_temp0';
  }

  @override
  String get reportsPeriodAverage => 'Period average';

  @override
  String get reportsSelectVehicleForTrend =>
      'Select a vehicle to see the trend';

  @override
  String get reportsConsumptionHelp => 'How fuel economy is calculated';

  @override
  String get reportsConsumptionHelpFull =>
      'Full to full. Distance between two refuels that filled the tank (tank level 100%), divided by the litres added from one full tank to the next. This is the precise value.';

  @override
  String get reportsConsumptionHelpEstimated =>
      'Estimated. If the period has no stretch between two full tanks: distance between consecutive refuels, divided by the litres of the later one. For a precise value, mark full tanks when you refuel.';

  @override
  String get reportsConsumptionHelpMissing =>
      'A refuel missing from the log makes fuel economy look better than it is.';

  @override
  String get reportsFuelPriceTitle => 'Fuel price';

  @override
  String reportsPriceRange(String min, String max) {
    return 'From $min to $max';
  }

  @override
  String get reportsRemindersTitle => 'Reminders';

  @override
  String reportsOverdueCount(int count) {
    return '$count overdue';
  }

  @override
  String reportsDueSoonCount(int count) {
    return '$count due soon';
  }

  @override
  String get reportsAllUpToDate => 'All up to date';

  @override
  String reportsOutOf(String total) {
    return 'of $total';
  }

  @override
  String get reportsNextReminder => 'Next';

  @override
  String get reportsSeeReminders => 'See reminders';

  @override
  String get reportsNoReminders => 'No reminders';

  @override
  String get reportsNoRemindersVehicle => 'No reminders for this vehicle';

  @override
  String get reportsByTypeTitle => 'Spending by type';

  @override
  String get reportsNoServicesInPeriod => 'No services in the period';

  @override
  String get reportsUnknownType => 'Unknown type';

  @override
  String get reportsLastServiceTitle => 'Last service by type';

  @override
  String reportsDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String reportsKmAgo(String km) {
    return '$km ago';
  }

  @override
  String get reportsNoServicesRecorded => 'No services recorded';

  @override
  String get reportsLoadError => 'Couldn\'t load reports';

  @override
  String get reportsRetry => 'Retry';

  @override
  String get reportsNoVehicles => 'Add a vehicle to see reports';

  @override
  String get reportsGoToVehicles => 'Go to vehicles';

  @override
  String get reportsNoDataInPeriod => 'No refuels or services in the period';

  @override
  String get reportsShowAllTime => 'Show all time';

  @override
  String get reportsNotAvailable => 'Not available';

  @override
  String get reportsReasonNoReadingInPeriod =>
      'No odometer reading in the period';

  @override
  String get reportsReasonSingleReading =>
      'Only one odometer reading: two are needed';

  @override
  String get reportsReasonInconsistentOdometer =>
      'Inconsistent odometer readings';

  @override
  String get reportsReasonZeroKm => 'No distance driven in the period';

  @override
  String get reportsReasonNoConsumptionPair =>
      'Two refuels with odometer are needed';

  @override
  String get reportsReasonOneRefuel => 'More than one refuel is needed';

  @override
  String reportsChartBucket(String bucket, String values) {
    return '$bucket: $values';
  }

  @override
  String reportsChartSemantics(String series, String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'by year',
      'other': 'by month',
    });
    return '$series $_temp0';
  }

  @override
  String get reminderOverdueBadge => 'Overdue';

  @override
  String get settingsBackupPingNotExecuted => 'Ping not executed yet';

  @override
  String get errorBackupVersionMismatch =>
      'Payload version not compatible with the server';

  @override
  String errorBackupServer(String code) {
    return 'Server error: $code';
  }

  @override
  String get errorBackupEmptyResponse => 'Empty response from server';

  @override
  String get errorServerUnreachable => 'Server unreachable';

  @override
  String get cdClearBackupUrl => 'Clear URL';

  @override
  String get cdClearApiKey => 'Clear API key';

  @override
  String get backupStepRunning => 'In progress';

  @override
  String get backupStepSuccess => 'Completed';

  @override
  String get backupStepError => 'Failed';

  @override
  String cdTankStatus(int percent) {
    return 'Tank level: $percent%';
  }

  @override
  String cdSelectIcon(String icon) {
    return '$icon icon';
  }

  @override
  String get colorWhite => 'White';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorPurple => 'Purple';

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
  String get actionEdit => 'Edit';

  @override
  String get cdMoreActions => 'More actions';

  @override
  String get reminderDueSoon => 'Due soon';

  @override
  String get errorNotPositive => 'Enter a value greater than zero';

  @override
  String get cdPickDate => 'Pick date';

  @override
  String get cdClearDate => 'Clear date';

  @override
  String get helperLitersComputed => 'Computed from total and unit price';

  @override
  String reportsConsumptionTrendLegend(String unit, String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'by year',
      'other': 'by month',
    });
    return '$unit $_temp0';
  }

  @override
  String reportsAvgPricePerLitreTrend(String granularity) {
    String _temp0 = intl.Intl.selectLogic(granularity, {
      'year': 'by year',
      'other': 'by month',
    });
    return 'Average €/L $_temp0';
  }

  @override
  String reportsFuelOnlyValue(String value) {
    return 'Fuel only $value';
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
    return 'Period: $period, $range';
  }

  @override
  String reportsSpendBarSemantics(
    String fuel,
    String fuelShare,
    String services,
    String servicesShare,
  ) {
    return 'Fuel $fuel ($fuelShare), services $services ($servicesShare)';
  }

  @override
  String reportsVehicleSpendSemantics(
    String vehicle,
    String total,
    String share,
    String fuel,
    String services,
  ) {
    return '$vehicle: $total, $share of the total; fuel $fuel, services $services';
  }

  @override
  String get labelEveryTime => 'Every (time)';

  @override
  String get labelIntervalUnit => 'Unit';

  @override
  String get intervalUnitDays => 'days';

  @override
  String get intervalUnitMonths => 'months';

  @override
  String get intervalUnitYears => 'years';

  @override
  String get errorNoReminderThreshold =>
      'Enter at least one interval: in km, in time or both';

  @override
  String get errorTooLarge => 'Value too high';

  @override
  String errorIntervalTooLarge(String interval) {
    return 'At most $interval';
  }

  @override
  String reminderIntervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String reminderIntervalMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String reminderIntervalYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String reminderEveryInterval(String interval) {
    return 'Every $interval';
  }

  @override
  String reminderEveryKmOrInterval(int km, String interval) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Every $kmString km or $interval';
  }

  @override
  String reminderDueAtKm(int km) {
    final intl.NumberFormat kmNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String kmString = kmNumberFormat.format(km);

    return 'Due at $kmString km';
  }

  @override
  String reminderDueOn(String date) {
    return 'Due on $date';
  }

  @override
  String get reminderDueToday => 'Due today';

  @override
  String reminderDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days remaining',
      one: '1 day remaining',
    );
    return '$_temp0';
  }

  @override
  String reminderMonthsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months remaining',
      one: '1 month remaining',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdueByDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue by $count days',
      one: 'Overdue by 1 day',
    );
    return '$_temp0';
  }

  @override
  String reminderOverdueByMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Overdue by $count months',
      one: 'Overdue by 1 month',
    );
    return '$_temp0';
  }

  @override
  String get notificationChannelName => 'Overdue reminders';

  @override
  String get notificationChannelDescription =>
      'One alert a day for each overdue service reminder';

  @override
  String notificationOverdueTitle(String serviceType) {
    return '$serviceType overdue';
  }

  @override
  String notificationOverdueBody(String vehicle, String details) {
    return '$vehicle: $details';
  }

  @override
  String notificationOverdueKm(String km) {
    return '$km km over';
  }

  @override
  String notificationOverdueDate(String date) {
    return 'due on $date';
  }

  @override
  String notificationOverdueBoth(String km, String date) {
    return '$km and $date';
  }
}
