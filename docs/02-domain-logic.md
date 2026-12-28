# 02 - Domain / business logic spec (Kotlin -> Flutter)

Scope: repositories (except Backup), report repositories + `data/reports`, ViewModels (except Settings), `util/DecimalInput|Formatters|RunCatchingCancellable`, form-dialog validation that carries business rules, and the existing tests.
Source of truth: `~/Downloads/my-vehicles-an/app/src/main/java/com/davideccia/myvehicles/` (read-only).
Out of scope here (other docs): Room/DAO SQL implementation, backup, settings, i18n strings, Compose UI.

> **Behaviour spec, not an implementation template.** What the user can see and do, and data compatibility (DB layout, backup JSON), must match. Kotlin structure, naming, page sizes and other internals are reference only: the Flutter code follows Flutter/Dart best practices (see `00-roadmap.md`).

> Discrepancy to know: `DB.md` says `vehicle_refuels.date` is a `LocalDateTime` epoch-millis (schema v7). The actual code (`VehicleRefuel.date: LocalDate`, `VehicleTypeConverters`, DAO queries comparing `date` with epoch-day bounds, AGENTS.md "schema v6") uses **LocalDate stored as epoch-day**. This spec follows the code. The DAO/DB agent must confirm and use epoch-day everywhere (a millis column would silently break every date-range report query).

---

## 1. Domain model (fields that logic depends on)

| Entity | Fields (Dart name) | Notes |
|---|---|---|
| `Vehicle` | `id` (UUID v4 string), `plateNumber`, `brand`, `model`, `year:int`, `fuelType` (PETROL/DIESEL), `fuelUnit` (LITERS; `physicalUnit()` = "L"), `purchaseDate: DateTime?` (date only), `purchaseOdometer: int?`, `color` (hex string, default `#4CAF50`) | `plate_number` UNIQUE |
| `VehicleRefuel` | `id`, `vehicleId`, `date` (date only), `unitPrice`, `liters`, `totalPrice` (doubles), `tankStatus: int?` (0-100), `place: String?`, `odometer: int?` | |
| `VehicleService` | `id`, `vehicleId`, `vehicleServiceTypeId`, `date`, `amount`, `place?`, `notes?`, `odometer?` | |
| `VehicleServiceType` | `id`, `icon` (key string), `label` | |
| `VehicleServiceReminder` | `id`, `vehicleId`, `vehicleServiceTypeId`, `every:int` (km interval, > 0) | despite DB.md "km or days", logic is km only |
| Projections | `VehicleCount(vehicleId,count)`, `VehicleMaxOdometer(vehicleId,maxOdometer)`, `ServiceTypeLastService(vehicleId, vehicleServiceTypeId, lastOdometer:int, lastDate?, lastAmount?)` | `ServiceTypeLastOdometer` exists but is unused |

All ids are client-generated `UUID.randomUUID().toString()` (use `package:uuid` v4). "Date" values are calendar dates with no time zone: model as `DateTime` normalised to local midnight/UTC date-only, or a tiny `typedef`; persist as epoch-day int (days since 1970-01-01). Never persist time-of-day.

Entities are immutable; edits use `copyWith`. Implement `==`/`hashCode` (value semantics, Kotlin data class), e.g. with `freezed`-free manual code or Dart records/`equatable`-like by hand (prefer no codegen).

---

## 2. Repositories - complete operation list

All repositories are thin pass-throughs to a DAO; **no business logic lives in them** except the two report repositories. Insert uses ABORT on conflict (throws on duplicate PK/unique); update/delete are by primary key.

| Repository | Operations |
|---|---|
| `VehicleRepository` | `getAllPaged()` (page 7, order `brand ASC, model ASC`), `getAll(): Stream<List<Vehicle>>` (same order, live), `getById(id): Vehicle?`, `insert`, `update`, `delete` |
| `VehicleRefuelRepository` | `getAllPaged(vehicleId?)` (page 7, `date DESC`, null = all vehicles), `insert`, `update`, `delete`, `countByVehicleId(id): int`, `getMaxOdometerForVehicle(id): int?` (MAX(odometer) ignoring NULL, null if none) |
| `VehicleServiceRepository` | same shape as refuel (`date DESC`) |
| `VehicleServiceTypeRepository` | `getAll(): Stream<List<VehicleServiceType>>`, `insert`, `update`, `delete` (DAO ordering: see DAO doc) |
| `VehicleServiceReminderRepository` | `getAllPaged(vehicleId?)` (page 7, no ORDER BY - insertion/rowid order), `insert`, `update`, `delete`, `countByVehicleId(id)` |
| `RefuelReportsRepository` | `costPerKm(filters)`, `averageConsumption(filters)`, `averagePriceByFuelUnit(filters)`, `totalSpendByVehicle(year, month)`, `mostExpensiveRefuel(filters)`, `averageRefuelInterval(vehicleId?)` (specified in section 5) |
| `ServiceReportsRepository` | `totalSpendByVehicle(year, month)`, `spendByServiceType(filters)`, `lastServicePerType(vehicleId?)`, `mostExpensiveService(filters)` |

Extra DAO streams used directly by ViewModels (bypassing repositories; in Flutter wrap them in repositories for layering):
`refuelDao.getCountByVehicle()`, `serviceDao.getCountByVehicle()` (live `List<VehicleCount>`), `refuelDao.getMaxOdometerByVehicle()`, `serviceDao.getMaxOdometerByVehicle()` (live `List<VehicleMaxOdometer>`, NULL odometers excluded, grouped by vehicle), `serviceDao.getLastServiceByVehicleAndType()` (live `List<ServiceTypeLastService>`).

`getLastServiceByVehicleAndType` semantics (SQL, port exactly): for each (vehicleId, typeId) take the service row whose `date` equals `MAX(date)` for that pair; select `lastOdometer = COALESCE(odometer, 0)`, `lastDate = date`, `lastAmount = amount`; `GROUP BY vehicle_id, type_id`. If two services share the max date, SQLite picks an arbitrary one of them (not deterministic) - recommended tie-break in port: highest `odometer`, then highest `id`. The `...Snapshot()` variant is `stream.first`.

Paging (Pager pageSize 7, initialLoadSize 7): in Flutter use a `limit`-based incremental load (start 7... see Step 2.9) - do not port Paging3.

### 2.1 `runCatchingCancellable`
Rule: catch-all error handling must never swallow coroutine cancellation. Dart has no cooperative cancellation exception for futures; mapping: there is nothing to port except the intent. In Dart: (a) ignore results from stale requests with a request-token/generation counter (see ReportsViewModel), (b) cancel `StreamSubscription`s on dispose, (c) check `if (_disposed) return;` before `notifyListeners()`. Do not create a Dart helper named `runCatchingCancellable`. NOTE the original `ReportsViewModel` actually uses plain `runCatching` (swallows cancellation; harmless there because `loadJob.cancel()` happens and results are discarded) - the Dart token approach replaces it.

---

## 3. Input parsing & number/date formatting

### 3.1 `util/DecimalInput.kt`
```
formatDecimal(value, decimals) = String.format(Locale.US, "%.{decimals}f", value)   // always '.' separator, no grouping, rounds HALF_UP
String.parseDecimal(): Double? = trim().replace(',', '.').toDoubleOrNull()
```
- Dart: `formatDecimal(v, d) => v.toStringAsFixed(d)` (locale-independent; note `toStringAsFixed` rounds half away from zero on the binary value - same visible result as Java for typical inputs; test the cases below).
- `parseDecimal(String s) => double.tryParse(s.trim().replaceAll(',', '.'))`. Behaviours to preserve: `"12,34"`, `"12.34"`, `" 12.34 "` -> 12.34; `""`, `"abc"` -> null. Known Kotlin quirks that carry over (document, don't "fix" silently): `"1,234.5"` -> replace gives `"1.234.5"` -> null; `"-5"` parses (negative accepted, no sign validation anywhere); Kotlin `toDoubleOrNull` also accepts `"1e3"`, `"NaN"`, `"Infinity"`, hex-float - Dart `double.tryParse` also accepts `NaN`/`Infinity`/`1e3`; recommended hardening: reject non-finite results and (optionally) negatives - add as a deliberate, tested deviation.
- Integer fields (odometer, year, purchase odometer) use `toLongOrNull/toIntOrNull` on text already filtered to digits (`it.filter { it.isDigit() }` in `onValueChange`) -> in Flutter use `FilteringTextInputFormatter.digitsOnly` + `int.tryParse`. Reminder `every`: `toIntOrNull()` and must be `> 0`; that field is NOT digit-filtered in Kotlin (add digitsOnly in Flutter; result identical).
- Edit-form prefill formats: unit price `formatDecimal(x, 3)`, liters `formatDecimal(x, 2)`, total `formatDecimal(x, 2)`, service amount `formatDecimal(x, 2)`, odometer `toString()`.

### 3.2 `util/Formatters.kt`
- `CURRENCY_SYMBOL = "€"` (constant; no currency setting).
- `LocalDate.formatDate()` = pattern `dd/MM/yyyy` (zero padded, e.g. `07/04/2026`). Dart: `DateFormat('dd/MM/yyyy')` - pattern is locale-independent for digits in Latin locales; pass explicit locale `'en'`/`'it'`-agnostic is fine, but if the app ever adds Arabic locales `intl` would emit Arabic-Indic digits (Java's `DateTimeFormatter.ofPattern` uses default locale digits too) - acceptable.
- Exception in original: `VehicleFormDialog` shows `purchaseDate.toString()` (ISO `yyyy-MM-dd`) in the purchase date field - treat as a UI inconsistency; use `dd/MM/yyyy` in Flutter.
- `vehicle_label_with_plate` = `"{brand} {model} ({plate})"`; `vehicle_label` = `"{brand} {model}"` (strings.xml, i18n doc owns the ARB entries). Unknown vehicle id in a report row -> display falls back to the raw vehicleId, colour fallback `#4CAF50`, fuel unit fallback `"L"`. Unknown service type id -> label falls back to the raw id.

### 3.3 Display number formats (all use `String.format` with the DEFAULT locale = the app's active locale, so on `it` they render with a decimal comma)

| Where | Format | Example (en / it) |
|---|---|---|
| Refuel/service money in list rows | `€` + `%.2f` (symbol glued in front, no space) | `€74.00` / `€74,00` |
| Refuel list line | `{date dd/MM/yyyy} · {liters raw Double.toString}{unit} · €{%.2f total}` - liters printed with Kotlin `Double.toString` (e.g. `40.0L`, `12.34L`) | `15/01/2024 · 40.0L · €74.00` |
| Avg price per fuel unit | `€%.3f / L` | `€1.850 / L` |
| Cost per km | `unit_cost_per_km`= `"%1$s %2$s/km"` with `%.3f` value and `€` -> `0.086 €/km` |
| Efficiency km/L | `unit_distance_per_fuel` `"%s km/%s"`, value `%.2f` of `totalKm / totalLiters` -> `18.00 km/L` |
| Consumption | `unit_fuel_per_100km` `"%s %s/100km"` value `%.1f` -> `5.6 L/100km` |
| Km in period | `reports_km_in_range` `"%s km nel periodo"` with the integer km |
| Most expensive refuel | `unit_price_per_fuel` `"%s %s/%s"` `%.3f`, `€`, unit -> `1.989 €/L` |
| Avg refuel interval | `"%.1f gg"` and `"(%d rif.)"` (sample size) |
| Totals (fuel/service/by type/most expensive service) | `€%.2f` |
| Reminder odometers | `unit_km` `"%s km"` with integer; `Ogni %d km`, `Mancano %d km`, `Scaduto di %d km` |
| Last service line in reminder card | `{label} {dd/MM/yyyy} · €{%.2f lastAmount}` (amount part only if non-null; whole line only if `lastDate != null`) |
| Last service per type row | type label; `lastDate` (dd/MM/yyyy) if non-null; `"%d km"` only if `lastOdometer > 0` |
| Odometer too low | `"Il chilometraggio deve essere almeno %d km"` with `maxOdometer` |
| Month names | `Month.of(m).getDisplayName(FULL, Locale.getDefault())` -> `DateFormat.MMMM(locale).format(DateTime(2000,m))` |
| Year filter list | `2020..currentYear` descending (hard-coded start 2020) |

Flutter `intl`: create one `Formatters` class built from the active `Locale`: `NumberFormat.decimalPatternDigits(locale: loc, decimalDigits: n)` for `n`=1,2,3 (note: `decimalPattern` ADDS thousands grouping while Java `%.2f` does NOT group - to be faithful use `NumberFormat('0.00', loc)` / `'0.000'` / `'0.0'` patterns which have no grouping but are locale-aware for the decimal separator), `DateFormat('dd/MM/yyyy')`, and `money(x) => '€${n2.format(x)}'`. Never feed these display strings back into `parseDecimal` (Section 3.1 uses locale-independent strings for inputs).

---

## 4. Validation rules & write-side business logic

### 4.1 Common form pattern
Each form has a `submitAttempted` flag; field errors are shown only after the first submit tap; `submit` re-validates everything and returns silently if any check fails (no partial writes). Error text for empty/unparsable: "Campo obbligatorio" (`error_required_field`); year: "Anno non valido" (`error_invalid_year`). In Flutter put this in a `FormState`/ViewModel `validate()` returning a record of per-field error enums (testable without widgets).

### 4.2 Vehicle form
| Field | Rule |
|---|---|
| plate | `isNotBlank` after raw input; typed text is forced `.uppercase()` on every change; saved `trim()`med. (Uppercase uses default locale rules; use `toUpperCase()`.) |
| brand, model | not blank; saved trimmed |
| year | digits only input; must parse as int; NO range check (0 or 99999 accepted) - recommend adding 1886..currentYear+1 as deliberate hardening only if product agrees; keep unit tests for the original behaviour |
| fuelType | enum, default PETROL; `fuelUnit` enum default LITERS |
| purchaseOdometer | digits only; **required in the form** (`toLongOrNull() == null` is an error) although the DB column is nullable (imports/seed data may have null) |
| purchaseDate | optional date, nullable |
| color | one of the predefined hex palette (UI doc owns the list); default = first palette entry; entity default `#4CAF50` |
| id | `existing?.id ?? uuid` |
Duplicate plate: no pre-check; the DB UNIQUE index makes insert/update throw (`SQLiteConstraintException`) -> `SaveVehicleError.DuplicatePlate`; any other exception -> `SaveVehicleError.Unknown`. Case sensitivity: SQLite unique on text is case-sensitive but plates are uppercased in UI, so effectively case-insensitive for UI input. Editing a vehicle to its own plate is fine (update by PK). In Dart catch the driver's constraint exception (`SqliteException` with `extendedResultCode == 2067` UNIQUE, `1555` PRIMARYKEY - map UNIQUE to DuplicatePlate; anything else Unknown). Also acceptable to add a pre-check `existsByPlate(plate, excludeId)`, but keep the exception mapping as the source of truth.

### 4.3 Refuel form
| Field | Rule |
|---|---|
| vehicle | required (blank id error); default = first vehicle in list or `""` (shown as error when empty list) |
| date | default today; picker converts the UTC-millis picked to a date (UTC date) |
| unitPrice | `parseDecimal != null` |
| totalPrice | `parseDecimal != null` |
| liters | `parseDecimal != null` |
| odometer | **required**, digits only, int |
| place | optional, `trim`, blank -> null |
| tankStatus | optional toggle (default OFF for new; ON if existing has value); slider 0..100 (default 50), saved `toInt()`; shown by a 4-segment gauge (`TankStatusBar`: segment i covers [25i, 25(i+1)], fill fraction `1` if status >= end, `0` if <= start, else `(status-start)/25`) |
No validation that values are positive, that `unitPrice*liters ~ total`, or that date is not in the future.

**Total/liters auto-compute (unit price + total -> liters)**: state flag `userEditedLiters` (initially false, even in edit mode). On every change of unit price or total price call `recalcLiters()`:
```
if (!userEditedLiters) {
  up = parseDecimal(unitPriceStr); tp = parseDecimal(totalPriceStr)
  if (up != null && up != 0.0 && tp != null)
     liters = ceil(tp / up * 100) / 100          // round UP to 2 decimals
     litersStr = formatDecimal(liters, 2)
}
```
Typing in the liters field sets `userEditedLiters = true` permanently for that dialog session (liters are never overridden again, even if cleared). If unit price is empty/0 or total unparsable, liters is left unchanged. Examples: tp=74, up=1.85 -> 40.0 -> "40.00"; tp=50, up=1.999 -> 25.0125.. -> ceil(2501.25..)/100 = 25.02. Floating pitfall: `ceil(tp/up*100)` can be off by one ULP (e.g. tp=74.0, up=1.85: 74/1.85 = 40.00000000000001?) - verify in tests; the original has the same behaviour, so port 1:1 and pin test values computed by running the Kotlin formula (`ceil` of the double product) rather than by hand. Direction is only price+total -> liters; there is no total auto-compute from liters*price in this app ("total price override" = user types total directly, liters follow until user edits liters).

### 4.4 Service form
vehicle required; service type required (default first type or `""`); date default today; `amount` `parseDecimal != null`; odometer **required** digits int; place/notes optional trimmed-blank->null. If there are zero service types the form cannot be submitted (empty id).

### 4.5 Service type form
label not blank (saved `trim`); icon key from `allServiceIconOptions` (UI doc), default first; icon search = case-insensitive `contains` on `key` of the trimmed query (blank query shows all). No uniqueness check on label. No delete guard (see 4.8).

### 4.6 Reminder form
vehicle required, type required, `every` = int `> 0` (else field error). No uniqueness per (vehicle,type): duplicates allowed.

### 4.7 Odometer monotonicity (ADD only)
Used by `VehicleRefuelViewModel.addRefuel` and `VehicleServiceViewModel.addService` (identical logic, mirrored repos):
```
maxOdometerForVehicle(vehicleId) =
   max( vehicle?.purchaseOdometer, refuelRepo.getMaxOdometerForVehicle(vehicleId),
        serviceRepo.getMaxOdometerForVehicle(vehicleId) )   // over non-null values; null if all null
addX(record):
  n = record.odometer
  if (n != null):
     max = maxOdometerForVehicle(record.vehicleId)
     if (max != null && n < max) { emit OdometerTooLow(max); return }   // STRICT less-than: n == max is allowed
  repository.insert(record)
  emit Success
```
Important details: (1) refuel and service odometers share ONE sequence per vehicle plus the purchase odometer; (2) comparison is strict, equal is OK; (3) a null odometer skips the check (DB allows null; the forms always supply one); (4) **editing never validates odometer** (`editRefuel/editService` just `update`) and edits do not emit any result; (5) deleting never validates; (6) the "max" includes the record being added only if already saved - n/a for add; (7) check-then-insert is not atomic (single-user app; ignore, or wrap in one DB transaction in the data layer for safety); (8) failing result is shown in the dialog as `odometer too low` text and the dialog stays open; `Success` closes the dialog and clears the error. Clear the error when the user resubmits or dismisses.

### 4.8 Delete rules
| Entity | Rule |
|---|---|
| Vehicle | Guards in this exact order, first hit wins: refuels exist -> `DeleteVehicleError.HasRefuels`; else services exist -> `HasServices`; else reminders exist -> `HasServiceReminders`; else `vehicleRepository.delete(vehicle)`. Error -> snackbar (`error_vehicle_has_refuels/_services/_service_reminders`). No DB cascade/FK, so these guards are the only integrity. |
| Refuel | delete immediately (after the generic confirmation dialog) |
| Service | delete immediately |
| Service type | **No guard**: deleting a type used by services/reminders leaves orphans; screens then show the raw type id as label (reports) or no icon/label (`serviceType?.label ?: vehicleName` in reminder card). Port as-is but consider (flagged, not in original) a guard `HasServices/HasReminders`. |
| Reminder | delete immediately |
All deletions are preceded by `DeleteConfirmationDialog` (UI). Exceptions during add/edit/delete other than vehicle save are NOT caught in the original (uncaught crash in viewModelScope); in Dart return a failure state/result instead of throwing into the void.

### 4.9 Sealed result types (Dart 3 `sealed class`)
```
sealed class SaveRecordResult: Success | OdometerTooLow(int maxOdometer)
sealed class DeleteVehicleError: HasRefuels | HasServices | HasServiceReminders
sealed class SaveVehicleError: DuplicatePlate | Unknown
sealed class ReportSection<T>: Idle | Loading | Ready(T value) | Empty | Error(messageKey)
```
UI maps them with exhaustive `switch` expressions (compile-time exhaustiveness replaces Kotlin `when`).

---

## 5. Reports - exact definitions

> **Reports are redesigned from scratch in the Flutter app** (see `00-roadmap.md`, phase Reports). Sections 5.1-5.9 and 5.11 describe the Kotlin behavior only as input for that redesign; do not port them 1:1. Section 5.10 (reminder progress) is still needed by the reminders screen.

`ReportFilters{vehicleId: String?, year: int?, month: int?}`; all null = no restriction.

**Date range** `toEpochDayRange(year, month)`:
- `year == null` -> `null` (no date restriction; **month is ignored if year is null**, e.g. month=3,year=null = all time).
- `month != null` -> from = `LocalDate(year, month, 1)`, to = `from + 1 month - 1 day` (inclusive last day of month, leap years handled by date math).
- else from = Jan 1, to = Dec 31 of year.
- Queries apply `(from IS NULL OR date >= from) AND (to IS NULL OR date <= to)` on the epoch-day `date` column (inclusive both ends).

**Which filters each report honours** (surprising points flagged):

| Report | vehicle | year/month | Notes |
|---|---|---|---|
| costPerKm | yes | on `curr.date` only (see below) | |
| averageConsumption | yes | on `curr.date` only | |
| averagePriceByFuelUnit | yes | yes | |
| refuel totalSpendByVehicle | **NO (ignored; all vehicles listed even when a vehicle is selected)** | yes | UI passes only year, month |
| mostExpensiveRefuel | yes | yes | |
| averageRefuelInterval | yes | **NO (ignores year/month)** | |
| service totalSpendByVehicle | **NO** | yes | |
| spendByServiceType | yes | yes | |
| lastServicePerType | yes (post-filter in memory) | **NO** | |
| mostExpensiveService | yes | yes | |
| Reminders cluster | **NOT affected by the Reports filters** - uses the reminders list/stream of `VehicleServiceReminderViewModel` with its own vehicle filter (shows all unless that VM's filter was set) | | |
Keep this behaviour (or consciously fix and document).

### 5.1 costPerKm (`CostPerKmRow{vehicleId,totalKm:int,totalCost,costPerKm}`)
Input: all refuels with `odometer != null` for the vehicle filter (or all vehicles), **not date-filtered**, sorted by `vehicle_id ASC, date ASC` (ties on date: DB order undefined -> port: add secondary sort by odometer ASC then id for determinism).
```
for each vehicle group (refuels sorted):
  totalKm = 0; totalCost = 0.0
  for each consecutive pair (prev, curr):
     kmDelta = curr.odometer - prev.odometer
     if (kmDelta > 0 && curr.date matches (year, month)):   // matches: year==null||curr.year==year, month==null||curr.month==month
        totalKm += kmDelta; totalCost += curr.totalPrice
  if totalKm == 0 -> vehicle omitted
  else row(costPerKm = totalCost / totalKm)
result sorted by costPerKm DESCENDING
```
Semantics: the cost of refuel `curr` is attributed to the km driven since `prev` (so the first-ever refuel contributes nothing - it is only an anchor). Pairs with `kmDelta <= 0` (equal/decreasing odometer, possible after edits) are skipped entirely (neither km nor cost). The anchor `prev` may fall outside the selected period; the whole delta is credited to the period of `curr`. Note: `month` filter without `year` is honoured here (`inRange` checks each independently), unlike SQL reports. Division is safe (totalKm > 0). Output unit: EUR/km, displayed `%.3f`.

### 5.2 averageConsumption (`ConsumptionRow{vehicleId,totalKm,totalLiters,litersPer100Km}`)
Identical loop, accumulating `curr.liters` instead of cost. `litersPer100Km = totalLiters / totalKm * 100`; omitted if `totalKm == 0`; sorted by `litersPer100Km` DESCENDING. Same repo method feeds two cards: "Consumo medio (km/L)" shows `row.totalKm / row.totalLiters` (`%.2f`; if `totalLiters == 0` this is +Infinity -> guard in Dart: show "-"), and "Consumo medio (L/100km)" shows `litersPer100Km` (`%.1f`). Both cards share the same `avgConsumption` section state.
Limitation preserved: partial fills / tank_status are NOT used (full-tank method not implemented).

### 5.3 averagePriceByFuelUnit (`{fuelUnit, avgPrice}`)
SQL: join refuels to vehicles on `vehicle_id`; filter vehicle + date range; `GROUP BY vehicles.fuel_unit`; `avgPrice = SUM(total_price) / NULLIF(SUM(liters),0)`; `HAVING SUM(liters) > 0`. i.e. weighted average, not mean of unit prices. Displayed `€%.3f / L`. Refuels whose vehicle row is missing are dropped by the inner join. Only LITERS exists today so at most one row.

### 5.4 totalSpendByVehicle (refuel: `{vehicleId,total}`; service: `{vehicleId,total}`)
`SUM(total_price)` (refuels, no ORDER BY) / `SUM(amount)` (services, `ORDER BY total DESC`) per vehicle within date range; vehicle filter not applied (see table). Vehicles with no rows in range are absent.

### 5.5 mostExpensiveRefuel (`{vehicleId,date?,place?,unitPrice}`)
Single row `ORDER BY unit_price DESC LIMIT 1` within vehicle + date filters - i.e. highest **unit price** (price per liter), not highest total. Ties: DB-arbitrary (port: tie-break by latest date). `null` -> section Empty.

### 5.6 averageRefuelInterval (`{vehicleId, avgDays: double, sampleSize: int}`)
Refuel dates per vehicle ordered by `vehicle_id, date ASC` (all refuels, odometer not needed, vehicle filter only). For each vehicle with `>= 2` dates: `deltas[i] = daysBetween(date[i], date[i+1])` (calendar days; same-day refuels give 0 and are counted); `avgDays = mean(deltas)`; `sampleSize = deltas.length` (= refuels-1). Vehicles with < 2 refuels omitted. Result order = group order (vehicle id ascending after groupBy on a sorted list, i.e. encounter order). Displayed `"%.1f gg"` plus `"(n rif.)"`.

### 5.7 spendByServiceType (`{vehicleServiceTypeId,total}`)
`SUM(amount) GROUP BY vehicle_service_type_id` filtered by vehicle + date range, `ORDER BY total DESC`. Label lookup by type id, fallback raw id.

### 5.8 lastServicePerType
All rows of the "last service per (vehicle,type)" query (section 2); if `vehicleId != null` filter in memory by `vehicleId`. No date filter. Row shows type label, `lastDate`, and `lastOdometer` only when `> 0` (so null odometer -> 0 -> hidden).

### 5.9 mostExpensiveService (`{vehicleId,vehicleServiceTypeId,date?,place?,amount}`)
`ORDER BY amount DESC LIMIT 1` within vehicle + date filters; `null` -> Empty.

### 5.10 Reminder progress (computed in UI layer, `ReminderOdometers` - move to a domain function in Dart)
Inputs per vehicle: `maxRefuelOdo[vehicleId]`, `maxServiceOdo[vehicleId]` (live maps; missing = 0) and `lastService[(vehicleId,typeId)]`.
```
currentOdometer     = max(maxRefuelOdo[v] ?: 0, maxServiceOdo[v] ?: 0)      // NOTE: purchaseOdometer is NOT included here
lastServiceOdometer = lastService?.lastOdometer ?: 0                          // 0 if no service of that type ever done / odometer null
recommendedOdometer = lastServiceOdometer + reminder.every
isOverdue           = currentOdometer >= recommendedOdometer                  // inclusive: exactly at the limit counts as overdue
progress            = every > 0 ? clamp((currentOdometer - lastServiceOdometer) / every, 0.0, 1.0) : 1.0
status text         = isOverdue ? "Scaduto di {current - recommended} km" : "Mancano {recommended - current} km"
```
Edge cases: no service ever -> lastOdometer 0 -> recommended = every; a vehicle with 0 refuels/services -> current 0 -> not overdue (every > 0) and progress 0; `current == recommended` -> overdue with text "Scaduto di 0 km" and progress 1.0; `current < last` (bad data) -> progress clamped 0 (negative numerator); `every <= 0` (bad import) -> progress 1.0 and overdue only if current >= last+every. Overdue banner is shown in the Reports reminders cluster if ANY visible reminder is overdue (computed over the paged items currently loaded). Reminder is km-based only (no date-based due logic). The progress bar uses error colour when overdue.

### 5.11 ReportsViewModel loading protocol
State `ReportsUiState{filters, + 10 sections}` each `ReportSection<...>` initialised `Idle`. Sections: costPerKm, avgConsumption, avgPriceByFuelUnit, totalSpend, mostExpensive, avgInterval (refuels); serviceTotalSpend, spendByServiceType, lastServicePerType, mostExpensiveService (services).
- `init` calls `reload()`; `setVehicleFilter/setYearFilter/setMonthFilter` copy filters then `reload()`; `refresh()` = `reload()`. Filters are independent and combine with AND; setting year to null does NOT reset month (month is then ignored by SQL reports but still honoured by costPerKm/consumption - consider resetting month when year is cleared, deliberate deviation).
- `reload()`: cancel previous job; set all 10 sections to `Loading` in one state update; then launch ONE coroutine that runs the 10 queries **sequentially** in the order listed above, publishing each section's result as soon as it completes. Section result mapping: `List` -> empty => `Empty`, else `Ready(list)`; nullable single (mostExpensive*) -> null => `Empty`, else `Ready(value)`; exception => `Error(R.string.reports_section_error)` ("Errore nel caricamento"). Empty text: "Nessun dato disponibile".
- Also exposes live `vehicles` (all vehicles) and `serviceTypes` streams (initial `[]`, subscription kept 5 s after last listener).
Dart: keep a `_loadGeneration` int; `reload()` increments it, sets Loading, then awaits each query (optionally `Future.wait` since SQLite reads are cheap - order of publication is not part of the contract) and drops results whose generation != current.

---

## 6. ViewModels - state, filters, events

General: the original has 8 app-scoped `AndroidViewModel`s created once in `MainActivity` and passed as parameters. `stateIn(WhileSubscribed(5000))` = stream stays hot 5 s after last collector (keeps data across rotation); in Flutter app-scoped ViewModels that live for the app lifetime make this unnecessary - subscribe once in the constructor (or lazily on first listener) and cancel in `dispose()`.

| ViewModel | Exposes | Behaviour |
|---|---|---|
| `VehicleViewModel` | `vehicles` (paged, `brand,model` order, cached in scope), `allVehicles: List<Vehicle>` (live, initial `[]`), `refuelCountByVehicle`, `serviceCountByVehicle` (live lists, initial `[]`), events `deleteError: DeleteVehicleError`, `saveError: SaveVehicleError` | `addVehicle`, `editVehicle` -> `try { insert/update } catch(constraint) -> DuplicatePlate; catch(other) -> Unknown`, cancellation re-thrown; `deleteVehicle` per 4.8. Success of save emits nothing (dialog is closed by UI right after calling onConfirm) |
| `VehicleRefuelViewModel` | `vehicleFilter: String?` (initial null = all), `refuels` (paged; `flatMapLatest` over filter), event `addRefuelResult: SaveRecordResult` | `setVehicleFilter(id?)`; `addRefuel` per 4.7; `editRefuel`; `deleteRefuel` |
| `VehicleServiceViewModel` | `vehicleFilter`, `services` (paged, flatMapLatest), event `addServiceResult` | `addService` per 4.7; `editService`; `deleteService` |
| `VehicleServiceTypeViewModel` | `serviceTypes: List<VehicleServiceType>` (live, initial `[]`) | `add/edit/delete` pass-through |
| `VehicleServiceReminderViewModel` | `vehicleFilter`, `reminders` (paged flatMapLatest), `maxRefuelOdometerByVehicle`, `maxServiceOdometerByVehicle`, `lastServiceByVehicleAndType` (live lists) | add/edit/delete; progress computed by UI with 5.10 |
| `ReportsViewModel` | `state: ReportsUiState`, `vehicles`, `serviceTypes` | see 5.11 |
Vehicle filter semantic: `null` = "all vehicles" (dropdown entry "Tutti i veicoli"); each tab has its OWN independent filter (refuel tab, service tab, reminder screen, reports); changing a filter swaps the underlying paged query (`flatMapLatest`: previous collection cancelled), list restarts from page 1. Filters are not persisted. Reminder list is a sub-screen reachable from Services/Reports (back button).

One-shot events (SharedFlow, replay 0, default `emit` suspends if no active collector buffer - effectively events are dropped if nobody collects): `deleteError`, `saveError`, `addRefuelResult`, `addServiceResult`. The UI collects in `LaunchedEffect`. Dart: see mapping 7.3.

Not covered here: `SettingsViewModel`.

---

## 7. Flutter mapping

### 7.1 Architecture and state management recommendation
Follow the official guide (UI layer = Views + ViewModels; Data layer = Repositories + Services; optional Domain layer for logic reused by several ViewModels):
```
lib/
  data/  services/ (drift/sqflite DAOs - DB doc)  repositories/ (Vehicle, VehicleRefuel, VehicleService, VehicleServiceType, VehicleServiceReminder, RefuelReports, ServiceReports)
  domain/ models/ (immutable entities, report rows)  use_cases or plain pure functions: OdometerGuard, ReminderProgress, RefuelCalculator (liters), DecimalInput, ReportPeriod
  ui/    <feature>/view_models/*.dart + views/*.dart
```
> Superseded: architecture follows the official Flutter architecture guide (roadmap Step 0.1), not the Kotlin "no DI" structure. The analysis below is kept as input.

**Recommendation: `ChangeNotifier` ViewModels + manually wired repositories (constructor injection from `main()`), consumed with `ListenableBuilder`/`ListenableBuilder`-free plain widgets; `Command`-style methods that return `Future<Result>` for one-shot outcomes.** Why: (1) it is exactly the pattern in the official architecture guide/case study (ViewModel extends ChangeNotifier, repositories injected); (2) the original is "MVVM + Repository, no DI, deps wired manually" - this is the 1:1 translation and needs zero extra packages (no codegen, no DI framework); (3) the app has 6 small ViewModels and no cross-cutting async graph, so Riverpod's benefits (auto-dispose, provider graph, overrides) don't pay for a new paradigm + build_runner; (4) trivially unit-testable with fakes. If a tiny provider lookup is wanted, `package:provider` is acceptable but optional; passing the VMs down via constructors/`go_router` extras mirrors the original ("ViewModels created once at Activity level, passed down as params"). Riverpod is the documented alternative if the team later wants DI/auto-dispose; the domain functions and repositories in this spec are framework-agnostic so switching later is cheap.

Rules: ViewModels hold no `BuildContext`; repositories expose `Stream`/`Future`; ViewModels own `StreamSubscription`s and cancel in `dispose()`; the UI never calls repositories directly; screens receive callbacks only when it helps reuse (matches the original "screens receive callbacks" rule) but may call VM methods.

### 7.2 Kotlin -> Dart construct map
| Kotlin | Dart/Flutter |
|---|---|
| `StateFlow<T>` (screen state, `.value`) | field + `notifyListeners()` in a `ChangeNotifier`; for a single value `ValueNotifier<T>`; read with `ListenableBuilder`/`ValueListenableBuilder` |
| `repo.getAll().stateIn(...)` (live DB list) | repository returns `Stream<List<T>>` (drift `watch()`); VM does `_sub = repo.getAll().listen((v){ _items=v; notifyListeners(); })`; initial `[]` |
| `MutableStateFlow<String?>` filter + `flatMapLatest { repo.getAllPaged(it) }` | `setVehicleFilter(id)`: `_filter = id; _sub?.cancel(); _page = 1; _sub = repo.watchAll(vehicleId: id, limit: _page*7).listen(...)` (or `rxdart` `BehaviorSubject.switchMap`) - cancelling the previous subscription == `flatMapLatest` |
| `Flow<PagingData<T>>` `cachedIn` | `limit` growth: initial 7, `loadMore()` adds 7 when the list nears its end (`ListView.builder` + scroll controller) or just load all (local SQLite, small data) - recommended: stream with `limit`; expose `hasMore = items.length == limit` |
| `SharedFlow<Event>` one-shot | preferred: the action returns the result: `Future<SaveRecordResult> addRefuel(r)`, `Future<DeleteVehicleError?> deleteVehicle(v)`, `Future<SaveVehicleError?> saveVehicle(v)` (UI awaits and reacts; no lost events, trivial tests). Alternative for fan-out: `StreamController<Event>.broadcast()` exposed as `Stream` (events dropped with no listener, same as SharedFlow replay 0) |
| `sealed class` + `when` | Dart 3 `sealed class` + `switch` expression / pattern matching (exhaustive); small enums for payload-less errors are fine |
| `data class` + `copy()` | immutable class with `final` fields + `copyWith` + `==`/`hashCode` (or `package:freezed` if codegen accepted - not required) |
| `viewModelScope.launch {}` | `async` methods; guard with `_disposed`; stale-result guard via generation counter |
| `runCatching` + `Result<T>` | `try/catch` in the VM mapping to `ReportSection.Error`; or a small `sealed Result<T>` (Ok/Err) as in the architecture guide |
| `Dispatchers`/`MainDispatcherRule` in tests | not needed; use `fakeAsync`/`await` and in-memory fakes |
| `LocalDate` | `DateTime` truncated to date, or `({int y,int m,int d})`; epoch day = `DateTime.utc(y,m,d).millisecondsSinceEpoch ~/ 86400000`; days between = difference of epoch days (avoid `Duration.inDays` across DST) |
| `Month.of(m).getDisplayName` | `DateFormat.MMMM(locale).format(DateTime(2000, m))` |
| `UUID.randomUUID()` | `Uuid().v4()` |

### 7.3 Events in detail
`VehicleViewModel.saveVehicle(vehicle, {isEdit})` returns `SaveVehicleError?` (null = ok); `deleteVehicle` returns `DeleteVehicleError?`. The view shows a `SnackBar` for non-null results. `addRefuel/addService` return `SaveRecordResult`; the dialog (a `StatefulWidget`) keeps `int? odometerTooLow` state and closes on `Success`.

### 7.4 intl usage
Add `intl` + `flutter_localizations` (i18n doc). Provide `Formatters(Locale)` with: `date` = `DateFormat('dd/MM/yyyy')`, `n1/n2/n3` = `NumberFormat('0.0'|'0.00'|'0.000', locale.toString())`, `money(x)` = `'€' + n2`, `moneyUnit(x)` = `'€' + n3`, `km(int)` = `'$v km'` (via ARB placeholder `{value}` with `int`; `NumberFormat` grouping NOT used, matching `%d`). Locale = the user-selected app locale (settings), not just the device default, since the original relies on per-app `Locale.getDefault()`. Input formatting (`formatDecimal`) must stay locale-independent (`toStringAsFixed`).

---

## 8. Implementation steps (build order)

Prerequisite: the DB agent's Dart data-source interfaces (DAOs) exist (Step 1.x in the DB doc). Domain code depends only on abstract DAO interfaces so it is testable with in-memory fakes.

- [x] Step 2.1 *(entities, enums, projections done in Steps 1.2–1.5; report rows and `ReportFilters` move to phase R)* Create `lib/domain/models/`: `Vehicle`, `VehicleRefuel`, `VehicleService`, `VehicleServiceType`, `VehicleServiceReminder`, `FuelType`, `FuelUnit` (+`physicalUnit` 'L'), projections `VehicleCount`, `VehicleMaxOdometer`, `ServiceTypeLastService`; report rows `CostPerKmRow`, `ConsumptionRow`, `AveragePriceByFuelUnitRow`, `AverageIntervalRow`, `VehicleSpendRow`, `VehicleServiceSpendRow`, `ServiceTypeSpendRow`, `MostExpensiveRefuelRow`, `MostExpensiveServiceRow`, `ReportFilters`. Immutable, `copyWith`, value equality. Verify: `dart analyze` clean; equality tests.
- [x] Step 2.2 `lib/domain/decimal_input.dart` (`formatDecimal`, `parseDecimal`) + test (Step 2.20). Verify: round-trip under comma locale.
- [x] Step 2.3 `lib/domain/formatters.dart` (`currencySymbol`, `formatDate`, `Formatters(Locale)` per 7.4). Verify with `initializeDateFormatting`.
- [ ] Step 2.4 `lib/domain/report_range.dart`: `toEpochDayRange(year, month)` (+ `ReportFilters.toEpochDayRange`), epoch-day helpers, `inRange(date, year, month)`. Verify: Feb leap year, Dec, year-only, null year with month.
- [x] Step 2.5 *(superseded: repositories are interfaces over the drift DAOs directly, per AGENTS.md § Architecture)* Define abstract DAO/data-source interfaces consumed by repositories (coordinate names with DB agent): vehicle, refuel (incl. `getRefuelsWithOdometer`, `getRefuelDates`, avg price, total spend, most expensive), service, serviceType, reminder, counts/max-odometer/last-service streams.
- [x] Step 2.6 *(done in roadmap Step 1.12)* Repositories (`Vehicle`, `VehicleRefuel`, `VehicleService`, `VehicleServiceType`, `VehicleServiceReminder`) - pass-through per section 2 incl. `watchAll(vehicleId?, limit)` replacing paging; add repository wrappers for the count / max-odometer / last-service streams. Verify: repository tests (Step 2.21).
- [ ] Step 2.7 `RefuelReportsRepository` (5.1-5.6) as pure Dart over the DAO methods; keep `groupBy` on sorted input + deterministic tie-break. Verify with Step 2.22 tests.
- [ ] Step 2.8 `ServiceReportsRepository` (5.7-5.9, `lastServicePerType` in-memory vehicle filter).
- [x] Step 2.9 Domain functions: `OdometerGuard.maxFor(vehicle, maxRefuel, maxService)` (4.7), `ReminderProgress.compute(...)` + `ReminderOdometers` index (5.10), `RefuelCalculator.litersFromTotal(total, unitPrice)` = `ceil(tp/up*100)/100` (4.3), tank gauge `segmentFill(status, i)`. Verify with Step 2.23 tests.
- [x] Step 2.10 *(`SaveRecordResult` became `Result<T>` + sealed `SaveRecordError`; `ReportSection` moves to phase R)* Sealed types: `SaveRecordResult`, `DeleteVehicleError`, `SaveVehicleError`, `ReportSection<T>`.
  - Done: `SaveRecordResult` as `Result<T>` + sealed `SaveRecordError` (`OdometerTooLowError(maxOdometer)`) in `lib/domain/models/save_record_error.dart`; `DeleteVehicleError`, `SaveVehicleError` exist. Open: `ReportSection<T>` (phase R).
- [x] Step 2.11 `VehicleViewModel` (ChangeNotifier): streams `allVehicles`, counts; paged vehicles; `saveVehicle` (maps constraint exception to DuplicatePlate/Unknown), `deleteVehicle` (guard order). Verify tests 2.24.
- [x] Step 2.12 `VehicleRefuelViewModel` and `VehicleServiceViewModel`: filter, limit-based list, `addX` with odometer guard returning `SaveRecordResult`, `editX`, `deleteX`. Verify tests 2.25/2.26.
- [x] Step 2.13 `VehicleServiceTypeViewModel`, `VehicleServiceReminderViewModel` (filter + three odometer streams + `progressFor(reminder)` using 2.9).
- [ ] Step 2.14 `ReportsViewModel` with generation-token reload, 10 sections, Idle/Loading/Ready/Empty/Error mapping, filter setters. Verify tests 2.27.
- [x] Step 2.15 Form validators (pure): `VehicleFormValidator`, `RefuelFormValidator` (incl. auto-liters state machine class `RefuelFormState` with `userEditedLiters`), `ServiceFormValidator`, `ServiceTypeFormValidator`, `ReminderFormValidator` returning field-error enums + the built entity. Verify tests 2.28.
- [ ] Step 2.16 *(removed: Android Auto out of scope)*
- [x] Step 2.17 *(done as `providersLocal()` in `lib/config/dependencies.dart`, a `MultiProvider` in `main()`; ViewModels are created per route, see AGENTS.md)* Manual wiring: `AppDependencies` (db -> daos -> repositories -> view models) built in `main()`, ViewModels disposed with the app; expose through constructors (or `provider`). Document in AGENTS.md.
- [x] Step 2.18 Decide and document deliberate deviations (positive-number validation, year range, month reset when year cleared, service-type delete guard, edit odometer validation). Default = keep original behaviour; each deviation needs its own test.
  - D4(2) service-type delete guard: implemented in `VehicleServiceTypeRepository.delete` (`DeleteServiceTypeError`: `ServiceTypeHasServicesError`, then `ServiceTypeHasServiceRemindersError`); tests named `D4 deviation: ...` in `test/data/repositories/vehicle_service_type_repository_local_test.dart` and `test/domain/models/delete_service_type_error_test.dart`.
  - D4(3) positive numbers and year range: implemented in the pure form validators `lib/domain/forms/` (`FieldError.notPositive` for refuel unit price, total price, liters and service amount <= 0; `FieldError.invalidYear` for a vehicle year outside 1886..current year + 1, clock injectable via `VehicleFormValidator(now:)`); tests named `D4 deviation: ...` in `test/domain/forms/{refuel,service,vehicle}_form_test.dart`.
  - D4(1) edit odometer validation: kept as in Kotlin (only add is guarded, `lib/domain/use_cases/add_*_use_case.dart`).
  - `parseDecimal` rejects NaN/Infinity (Kotlin accepts them); test in `test/domain/decimal_input_test.dart`.
  - `litersFromTotal` returns null on a non-finite result, leaving the liters field unchanged (Kotlin writes "NaN"/"Infinity"); test in `test/domain/refuel_calculator_test.dart`.
  - Month reset when year cleared: belongs to phase R (reports). Backup URL/API key state resets: phase 5 (D4, still open).
- [x] Step 2.19 Wire ViewModels into the UI agent's screens (cross-agent checkpoint): verify filter change swaps list, odometer error shows, snackbar errors show. Done in roadmap Step 4.17 (`test/app_flows_test.dart`); the Reports part moves to phase R.

### Unit tests to port (and new ones)

Port of existing Kotlin tests (JUnit4 + fakes -> `package:test`/`flutter_test` + in-memory fake DAOs; the Kotlin repository tests only exercise the fake DAO, port them anyway as repository contract tests - they should run against BOTH the fake and the real in-memory DB implementation):

- [x] Step 2.20 `decimal_input_test.dart` (from `DecimalInputTest`):
  - `formatted value round-trips under a comma-decimal locale`: with an `it` default locale active, `formatDecimal(1.234*10, 2) == "12.34"` and `parseDecimal("12.34") == 12.34`.
  - `parseDecimal accepts both separators and rejects junk`: `"12,34"`,`"12.34"`,`" 12.34 "` -> 12.34; `""`,`"abc"` -> null.
  - `formatters_test.dart` (from `FormattersTest`): `formatDate(2026-04-07) == "07/04/2026"` (zero-pads day and month); `currencySymbol == "€"`.
- [x] Step 2.21 *(done in roadmap Step 1.12)* Repository tests (from `*RepositoryTest`):
  - `VehicleRepositoryTest`: `create_insertsVehicle` (1 item after insert); `read_returnsInsertedVehicle` (`getAll().first` has 1, id v1); `update_changesVehicle` (brand Fiat->Alfa Romeo); `delete_removesVehicle` (empty after); `getById_returnsVehicleWhenExists` (non-null, id v1); `getById_returnsNullWhenNotFound`.
  - `VehicleRefuelRepositoryTest`: `create_insertsRefuel`; `read_countReturnsInsertedRefuel` (`countByVehicleId("v1") == 1`); `update_changesRefuel` (liters 40->55); `delete_removesRefuel`; `getMaxOdometerForVehicle_delegatesToDao` (12000); `getMaxOdometerForVehicle_returnsNullWhenNoneSet`.
  - `VehicleServiceRepositoryTest`: `create_insertsService`; `read_countReturnsInsertedService`; `update_changesService`; `delete_removesService` (same shape; plus max odometer pass-through if present in the Kotlin file).
  - `VehicleServiceTypeRepositoryTest`: `create_insertsServiceType`; `read_returnsInsertedServiceType`; `update_changesServiceType`; `delete_removesServiceType`.
  - `VehicleServiceReminderRepositoryTest`: `create_insertsReminder`; `read_countReturnsInsertedReminder`; `update_changesReminder`; `delete_removesReminder`.
- [x] Step 2.25 `VehicleRefuelViewModelOdometerTest` (Kotlin instrumented -> plain Dart unit test, no emulator needed); fixture refuel `date 2024-01-15, unitPrice 1.85, liters 40, total 74`, vehicle Fiat 500 AA000AA PETROL LITERS:
  - `addRefuel_blocksWhenOdometerBelowMax`: existing refuel odo 15000, add odo 10000 -> `OdometerTooLow(15000)`; item count stays 1.
  - `addRefuel_savesWhenOdometerEqualToMax`: existing 15000, add 15000 -> `Success`, 2 items.
  - `addRefuel_savesWhenOdometerAboveMax`: add 20000 -> `Success`, 2 items.
  - `addRefuel_considersVehiclePurchaseOdometer`: vehicle purchaseOdometer 50000, add 30000 -> `OdometerTooLow(50000)`.
  - `addRefuel_considersServiceOdometer`: service max odometer 25000, add 10000 -> `OdometerTooLow(25000)`.
  - `addRefuel_savesFirstRecordWithNoMax`: nothing existing, add 5000 -> `Success`, 1 item.
- [x] Step 2.26 `VehicleServiceViewModelOdometerTest` (mirror): `addService_blocksWhenOdometerBelowMax`, `addService_savesWhenOdometerEqualToMax`, `addService_savesWhenOdometerAboveMax`, `addService_considersVehiclePurchaseOdometer`, `addService_considersRefuelOdometer`, `addService_savesFirstRecordWithNoMax` - same assertions with roles of refuel/service swapped.
  - Done as use-case tests (in-memory drift): `test/domain/use_cases/add_{refuel,service}_use_case_test.dart` over `AddRefuelUseCase`/`AddServiceUseCase` (`lib/domain/use_cases/`); `Success` = `Ok`, `OdometerTooLow` = `Error(OdometerTooLowError(max))`.
  - (`ExampleUnitTest`: not ported - template. `MainDispatcherRule`: not needed in Dart.)

New tests (the Kotlin project has NONE for these; they are mandatory because this is where the logic is most intricate):
- [ ] Step 2.22 `refuel_reports_test.dart` with fixture vehicle v1 refuels: (2026-01-10, odo 1000, 40 L, 60.00), (2026-02-10, odo 1500, 30 L, 45.00), (2026-02-20, odo 1900, 20 L, 32.00):
  - no filter: pairs are (1->2) 500 km and (2->3) 400 km, so totalKm 900, totalCost 45+32=77 => costPerKm 0.08556; totalLiters 30+20=50 => 5.5556 L/100km (the first refuel only anchors).
  - `year=2026, month=2`: same as above (both `curr` in Feb).
  - `month=1,year=2026`: row omitted (first refuel is anchor only; no `curr` in January).
  - `month=3`: omitted. `year=2025`: omitted.
  - anchor outside range: filter `month=2` still uses the January refuel as prev for the first Feb refuel (km 500 counted).
  - delta `<= 0` skipped: add refuel odometer 1900 -> equal, excluded from km and cost.
  - refuels with null odometer ignored (not in anchor chain).
  - two vehicles sorted by costPerKm descending; vehicle filter restricts.
  - single refuel -> omitted; empty -> empty list.
  - `averageRefuelInterval`: dates Jan 10, Feb 10, Feb 20 -> deltas 31, 10 -> avg 20.5, sample 2; single refuel omitted; same-day refuels produce delta 0; vehicle filter; ignores year/month.
  - `toEpochDayRange`: `(2024,2)` -> 2024-02-01..2024-02-29; `(2025,2)` -> ..28; `(2026,12)` -> Dec 1..Dec 31; `(2026,null)` -> Jan 1..Dec 31; `(null,3)` -> null.
  - avg price per fuel unit weighted: refuels (40 L, 60) and (20 L, 45) -> 105/60 = 1.75 (not mean of unit prices); zero-liters group excluded; most expensive refuel picks max `unitPrice`; spend sums honour date range inclusive on both bounds (refuel on 1st and last day included).
- [x] Step 2.23 `reminder_progress_test.dart`: every 10000, last 20000: current 25000 -> recommended 30000, not overdue, progress 0.5, remaining 5000; current 30000 -> overdue (inclusive), "overdue by 0", progress 1.0; current 31000 -> overdue by 1000, progress 1.0 (clamped); no service of that type -> last 0 (recommended = every); no refuel/service for vehicle -> current 0; current = max(refuel max, service max) and purchase odometer NOT included; current < last -> progress 0.0; every = 0 -> progress 1.0; last-service lookup keyed by (vehicle,type); `any overdue` banner.
  - `last service per (vehicle,type)`: picks latest date; null odometer -> 0; tie on date deterministic (highest odometer).
  - `odometer_guard_test`: max of nulls = null; mix of purchase/refuel/service picks the maximum; equal allowed; null new odometer skips check.
  - `refuel_calculator_test`: `(tp 74, up 1.85) -> 40.0` (pin the double result), `(50, 1.999) -> 25.02`, `up = 0` -> unchanged, unparsable -> unchanged, `userEditedLiters` locks liters, comma input `"1,85"` accepted.
  - tank gauge: status 60 -> segments `[1,1,0.4,0]`; 0 -> all 0; 100 -> all 1; 25 -> `[1,0,0,0]`.
  - Done in `test/domain/{reminder_progress,odometer_guard,refuel_calculator,tank_gauge}_test.dart`; last-service-per-(vehicle,type) SQL is covered by `vehicle_service_dao_test.dart`. The `userEditedLiters` lock and comma input belong to `RefuelFormState` (Step 2.15/2.28).
- [x] Step 2.24 `vehicle_view_model_test.dart`: delete guard order (refuel+service+reminder -> HasRefuels; service+reminder -> HasServices; reminder only -> HasServiceReminders; none -> vehicle deleted); duplicate plate insert -> `DuplicatePlate` (fake DAO throwing the constraint exception) and generic exception -> `Unknown`; edit own plate OK; filter swap on refuel/service/reminder VMs cancels previous subscription and resets to the first page.
- [ ] Step 2.27 `reports_view_model_test.dart`: initial `reload()` goes Idle->Loading->Ready/Empty/Error per section; empty list -> `Empty`, null single -> `Empty`, thrown exception -> `Error` for that section only (others unaffected); rapid filter changes: results of the earlier load are discarded (generation token); `setVehicleFilter/Year/Month` combine (AND) and each triggers a reload; `refresh()` reloads with the same filters.
- [x] Step 2.28 `form_validation_test.dart`: refuel/service/vehicle/reminder required-field matrix (each missing field -> its error, nothing saved), `every` 0/-1/"abc" invalid, plate uppercased and trimmed, blank place -> null, odometer digits-only, `submitAttempted` gating (errors hidden before first submit).
  - Done in `test/domain/forms/{form_validation,vehicle_form,refuel_form,service_form,service_type_form,reminder_form}_test.dart`.
- [x] Step 2.29 `formatters_locale_test.dart`: `money(1234.5)` in `en` = `€1234.50` (no grouping) and in `it` = `€1234,50`; `n3(0.0855)` etc.; month names in `it` ("gennaio"); date `dd/MM/yyyy` for single-digit day/month.

### Done criteria for this module
`flutter test test/domain test/data test/ui/view_models` green; `dart analyze` clean; no `BuildContext`/Flutter imports in `lib/domain` and `lib/data/repositories`; every rule in sections 4-5 is covered by at least one test whose name quotes the rule.
