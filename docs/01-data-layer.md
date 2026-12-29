# 01 - Data layer (local SQLite)

Source of truth: Kotlin code in `~/Downloads/my-vehicles-an/app/src/main/java/com/davideccia/myvehicles/data/`. Where the code and the docs disagree, the code wins (see "Truth about the schema version").

> **Behaviour spec, not an implementation template.** What the user can see and do, and data compatibility (DB layout, backup JSON), must match. Kotlin structure, naming, page sizes and other internals are reference only: the Flutter code follows Flutter/Dart best practices (see `00-roadmap.md`).

## 0. Truth about the schema version

- `AppDatabase.kt`: `const val DB_SCHEMA_VERSION = 6`, migrations 1->2 ... 5->6 only. There is NO migration 6->7.
- `DB.md` mentions "v7: vehicle_refuels.date moved to LocalDateTime/epoch-milli". That is **stale/aspirational and NOT in the code**. In the code `VehicleRefuel.date` is a `LocalDate` stored as **epoch-day**, and the refuel report queries compare it with `fromEpochDay`/`toEpochDay`. `AGENTS.md` ("v6") is correct.
- Consequence for Flutter: all three date columns (`vehicles.purchase_date`, `vehicle_refuels.date`, `vehicle_services.date`) are **epoch-day integers** (days since 1970-01-01, no time-of-day, no timezone).
- DB file name on Android: `myvehicles.db`. The Flutter app is a fresh install (no in-place migration from the Android file is needed); start the Flutter schema at `schemaVersion = 1` in drift but keep the same logical v6 table layout. Backup/restore compatibility is by JSON, see section 2.4. The backup `version` string sent to the server is `DB_SCHEMA_VERSION.toString()` = `"6"`; the Flutter app should keep sending `"6"` as a constant (`kBackupSchemaVersion = 6`) independent of drift's own schemaVersion, otherwise the server answers 409.

## 1. Spec

### 1.1 Tables

All ids are `TEXT` UUID v4 strings generated app-side (`UUID.randomUUID().toString()`). No foreign keys, no CASCADE, no CHECK constraints, no defaults other than `vehicles.color`. `Room` default conflict strategy is ABORT on `@Insert`.

#### vehicles
| column | SQL type | null | default | notes |
|---|---|---|---|---|
| id | TEXT | NOT NULL | | PK |
| plate_number | TEXT | NOT NULL | | **UNIQUE index** `index_vehicles_plate_number` (Room auto name) |
| brand | TEXT | NOT NULL | | |
| model | TEXT | NOT NULL | | |
| year | INTEGER | NOT NULL | | |
| fuel_type | TEXT | NOT NULL | | enum name: `PETROL` or `DIESEL` |
| fuel_unit | TEXT | NOT NULL | | enum name: `LITERS` |
| purchase_date | INTEGER | NULL | null | epoch-day |
| purchase_odometer | INTEGER | NULL | null | km (Long) |
| color | TEXT | NOT NULL | `'#4CAF50'` (Kotlin default value only, not an SQL DEFAULT) | hex string `#RRGGBB` |

Duplicate plate insert/update throws `SQLiteConstraintException`; the app maps it to `SaveVehicleError.DuplicatePlate` (any other exception -> `Unknown`).
Predefined colour palette (UI/seeder): `#FFFFFF #FF0000 #0000FF #008000 #FFFF00 #A52A2A #FFA500 #FFC0CB #800080` (white, red, blue, green, yellow, brown, orange, pink, purple).

#### vehicle_refuels
| column | type | null | notes |
|---|---|---|---|
| id | TEXT | NOT NULL | PK |
| vehicle_id | TEXT | NOT NULL | logical ref vehicles.id |
| date | INTEGER | NOT NULL | epoch-day |
| unit_price | REAL | NOT NULL | EUR per litre |
| liters | REAL | NOT NULL | |
| total_price | REAL | NOT NULL | stored, not computed by DB |
| tank_status | INTEGER | NULL | 0-100 (%), seeder uses 25/50/75/100 |
| place | TEXT | NULL | |
| odometer | INTEGER | NULL | km |

No indexes.

#### vehicle_service_types
`id TEXT PK NOT NULL`, `icon TEXT NOT NULL` (a string key such as `mdi-car-wrench`; the UI resolves it through an IconRegistry - the UI agent must map these keys to Flutter icons; tests also use `build`, `engineering`), `label TEXT NOT NULL`. No unique constraint on label.

#### vehicle_services
| column | type | null | notes |
|---|---|---|---|
| id | TEXT | NOT NULL | PK |
| vehicle_id | TEXT | NOT NULL | |
| vehicle_service_type_id | TEXT | NOT NULL | |
| date | INTEGER | NOT NULL | epoch-day |
| amount | REAL | NOT NULL | EUR |
| place | TEXT | NULL | |
| notes | TEXT | NULL | |
| odometer | INTEGER | NULL | km |

#### vehicle_service_reminders
`id TEXT PK`, `vehicle_id TEXT NOT NULL`, `vehicle_service_type_id TEXT NOT NULL`, `every INTEGER NOT NULL` (interval in km; seeder uses 10000).

#### Logical relations (app-enforced only)
refuels.vehicle_id -> vehicles.id; services.vehicle_id -> vehicles.id; services.vehicle_service_type_id -> service_types.id; reminders.vehicle_id -> vehicles.id; reminders.vehicle_service_type_id -> service_types.id.

### 1.2 Enums and storage
| enum | values | stored as | notes |
|---|---|---|---|
| FuelType | `PETROL`, `DIESEL` | TEXT = enum `name` | converter uses `valueOf` (throws on unknown) |
| FuelUnit | `LITERS` | TEXT = enum `name` | `physicalUnit()` returns `"L"` |
| ThemeMode | `SYSTEM`, `LIGHT`, `DARK` | (DataStore, not DB) | settings agent's scope |

`AppSettings(locale="", themeMode=SYSTEM, backupAgentUrl="", backupApiKey="")` is the DataStore snapshot (not in the DB).

Date converter (`VehicleTypeConverters`): `LocalDate? <-> Long?` via `toEpochDay()` / `LocalDate.ofEpochDay()`. In Dart: `DateTime.utc(y,m,d).millisecondsSinceEpoch ~/ 86400000` and `DateTime.fromMillisecondsSinceEpoch(days*86400000, isUtc:true)`; always build dates in UTC (or via `DateTime.utc`) so the day number is timezone-independent. Never store local-time midnight.

### 1.3 Migrations (history; Flutter starts fresh but must reproduce the v6 layout of the 5 tables below)
- 1->2 create `vehicle_refuels`; 2->3 create `vehicle_service_types`; 3->4 create `vehicle_services`; 4->5 create `vehicle_service_reminders`. (5->6 adds a table the Flutter app does not create.) (v1 had only `vehicles`.) All `CREATE TABLE IF NOT EXISTS`; no data transformations.
- `exportSchema = false`.

### 1.4 DAO methods (SQL verbatim)

Conventions: `Flow<List<T>>` = reactive stream re-emitting on table change; `PagingSource` = Paging 3 source (re-queries on table change); `suspend` = one-shot. `Insert(ABORT)` = fail on PK/unique conflict. `insertAll` uses REPLACE (upsert by PK; note REPLACE also resolves a unique-plate conflict by deleting the other row). `@Update`/`@Delete` match by primary key (Delete removes by PK of the passed entity).

#### VehicleDao
| method | SQL / annotation | returns |
|---|---|---|
| getAllPaged() | `SELECT * FROM vehicles ORDER BY brand ASC, model ASC` | PagingSource |
| getAll() | `SELECT * FROM vehicles ORDER BY brand ASC, model ASC` | Flow<List> |
| insert(v) | @Insert ABORT | one-shot |
| update(v) | @Update | one-shot |
| delete(v) | @Delete | one-shot |
| getById(id) | `SELECT * FROM vehicles WHERE id = :id` | Vehicle? |
| backupData() | `SELECT * FROM vehicles` | List |
| deleteAll() | `DELETE FROM vehicles` | |
| insertAll(items) | @Insert REPLACE | |

#### VehicleRefuelDao
```sql
-- getAllPaged(vehicleId: String?)  PagingSource
SELECT * FROM vehicle_refuels WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId) ORDER BY date DESC
-- countByVehicleId(vehicleId): Int
SELECT COUNT(*) FROM vehicle_refuels WHERE vehicle_id = :vehicleId
-- getCountByVehicle(): Flow<List<VehicleCount(vehicleId,count)>>
SELECT vehicle_id AS vehicleId, COUNT(*) AS count FROM vehicle_refuels GROUP BY vehicle_id
-- getMaxOdometerByVehicle(): Flow<List<VehicleMaxOdometer(vehicleId,maxOdometer)>>
SELECT vehicle_id AS vehicleId, MAX(odometer) AS maxOdometer FROM vehicle_refuels WHERE odometer IS NOT NULL GROUP BY vehicle_id
-- getMaxOdometerForVehicle(vehicleId): Long?
SELECT MAX(odometer) FROM vehicle_refuels WHERE vehicle_id = :vehicleId AND odometer IS NOT NULL
-- backupData(): List  /  deleteAll()
SELECT * FROM vehicle_refuels
DELETE FROM vehicle_refuels
```
Plus `insert` (ABORT), `update`, `delete`, `insertAll` (REPLACE).

Report queries (one-shot snapshots; `fromEpochDay`/`toEpochDay` are inclusive bounds, nullable = unbounded):
```sql
-- getRefuelsWithOdometer(vehicleId?): List<VehicleRefuel>
SELECT * FROM vehicle_refuels
WHERE odometer IS NOT NULL
  AND (:vehicleId IS NULL OR vehicle_id = :vehicleId)
ORDER BY vehicle_id ASC, date ASC

-- getAveragePriceByFuelUnit(vehicleId?, fromEpochDay?, toEpochDay?): List<AveragePriceByFuelUnitRow(fuelUnit: FuelUnit, avgPrice: Double)>
SELECT v.fuel_unit AS fuelUnit,
       CAST(SUM(r.total_price) AS REAL) * 1.0 / NULLIF(CAST(SUM(r.liters) AS REAL), 0) AS avgPrice
FROM vehicle_refuels r
INNER JOIN vehicles v ON v.id = r.vehicle_id
WHERE (:vehicleId IS NULL OR r.vehicle_id = :vehicleId)
  AND (:fromEpochDay IS NULL OR r.date >= :fromEpochDay)
  AND (:toEpochDay IS NULL OR r.date <= :toEpochDay)
GROUP BY v.fuel_unit
HAVING SUM(r.liters) > 0

-- getTotalSpendByVehicle(from?, to?): List<VehicleSpendRow(vehicleId,total)>
SELECT vehicle_id AS vehicleId, SUM(total_price) AS total
FROM vehicle_refuels
WHERE (:fromEpochDay IS NULL OR date >= :fromEpochDay)
  AND (:toEpochDay IS NULL OR date <= :toEpochDay)
GROUP BY vehicle_id

-- getMostExpensiveRefuel(vehicleId?, from?, to?): MostExpensiveRefuelRow?(vehicleId, date: LocalDate?, place: String?, unitPrice)
SELECT vehicle_id AS vehicleId, date, place, unit_price AS unitPrice
FROM vehicle_refuels
WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId)
  AND (:fromEpochDay IS NULL OR date >= :fromEpochDay)
  AND (:toEpochDay IS NULL OR date <= :toEpochDay)
ORDER BY unit_price DESC
LIMIT 1

-- getRefuelDates(vehicleId?): List<RefuelDateRow(vehicleId, date: LocalDate?)>
SELECT vehicle_id AS vehicleId, date
FROM vehicle_refuels
WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId)
ORDER BY vehicle_id ASC, date ASC
```

#### VehicleServiceDao
```sql
-- getAllPaged(vehicleId?): PagingSource
SELECT * FROM vehicle_services WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId) ORDER BY date DESC
-- countByVehicleId
SELECT COUNT(*) FROM vehicle_services WHERE vehicle_id = :vehicleId
-- getCountByVehicle(): Flow<List<VehicleCount>>
SELECT vehicle_id AS vehicleId, COUNT(*) AS count FROM vehicle_services GROUP BY vehicle_id
-- getMaxOdometerByVehicle(): Flow<List<VehicleMaxOdometer>>
SELECT vehicle_id AS vehicleId, MAX(odometer) AS maxOdometer FROM vehicle_services WHERE odometer IS NOT NULL GROUP BY vehicle_id
-- getLastServiceByVehicleAndType(): Flow<List<ServiceTypeLastService>>
SELECT vs.vehicle_id AS vehicleId,
       vs.vehicle_service_type_id AS vehicleServiceTypeId,
       COALESCE(vs.odometer, 0) AS lastOdometer,
       vs.date AS lastDate,
       vs.amount AS lastAmount
FROM vehicle_services vs
WHERE vs.date = (
    SELECT MAX(s2.date)
    FROM vehicle_services s2
    WHERE s2.vehicle_id = vs.vehicle_id
      AND s2.vehicle_service_type_id = vs.vehicle_service_type_id
)
GROUP BY vs.vehicle_id, vs.vehicle_service_type_id
-- getLastServiceByVehicleAndTypeSnapshot(): default Kotlin method = getLastServiceByVehicleAndType().first()  (-> in Dart: `.get()` of the same select, or `.watch().first`)
-- getMaxOdometerForVehicle(vehicleId): Long?
SELECT MAX(odometer) FROM vehicle_services WHERE vehicle_id = :vehicleId AND odometer IS NOT NULL
-- backupData / deleteAll
SELECT * FROM vehicle_services
DELETE FROM vehicle_services
```
Notes: the last-service query returns, per (vehicle, type), the row at the latest date; when two rows tie on date, the Kotlin GROUP BY picked an arbitrary one (SQLite bare columns); the port breaks the tie by highest odometer (null lowest), then highest id, the reports' §3.2 order (`06-reports.md`), so the Reminders screen and the Reports reminders summary agree. A null odometer becomes 0.

Reports:
```sql
-- getSpendByServiceType(vehicleId?, from?, to?): List<ServiceTypeSpendRow(vehicleServiceTypeId,total)>
SELECT vehicle_service_type_id AS vehicleServiceTypeId, SUM(amount) AS total
FROM vehicle_services
WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId)
  AND (:fromEpochDay IS NULL OR date >= :fromEpochDay)
  AND (:toEpochDay   IS NULL OR date <= :toEpochDay)
GROUP BY vehicle_service_type_id
ORDER BY total DESC

-- getTotalSpendByVehicle(from?, to?): List<VehicleServiceSpendRow(vehicleId,total)>
SELECT vehicle_id AS vehicleId, SUM(amount) AS total
FROM vehicle_services
WHERE (:fromEpochDay IS NULL OR date >= :fromEpochDay)
  AND (:toEpochDay   IS NULL OR date <= :toEpochDay)
GROUP BY vehicle_id
ORDER BY total DESC

-- getMostExpensiveService(vehicleId?, from?, to?): MostExpensiveServiceRow?(vehicleId, vehicleServiceTypeId, date: LocalDate?, place?, amount)
SELECT vehicle_id AS vehicleId, vehicle_service_type_id AS vehicleServiceTypeId, date, place, amount
FROM vehicle_services
WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId)
  AND (:fromEpochDay IS NULL OR date >= :fromEpochDay)
  AND (:toEpochDay IS NULL OR date <= :toEpochDay)
ORDER BY amount DESC
LIMIT 1
```
Plus `insert` (ABORT), `update`, `delete`, `insertAll` (REPLACE).

#### VehicleServiceReminderDao
```sql
-- getAllPaged(vehicleId?): PagingSource   (NO ORDER BY: rowid order)
SELECT * FROM vehicle_service_reminders WHERE (:vehicleId IS NULL OR vehicle_id = :vehicleId)
-- countByVehicleId
SELECT COUNT(*) FROM vehicle_service_reminders WHERE vehicle_id = :vehicleId
-- backupData / deleteAll
SELECT * FROM vehicle_service_reminders
DELETE FROM vehicle_service_reminders
```
Plus `insert` (ABORT), `update`, `delete`, `insertAll` (REPLACE). Suggest adding `ORDER BY id` in Dart only if a deterministic order is needed (not in original).

#### VehicleServiceTypeDao
```sql
-- getAll(): Flow<List>   (no paging)
SELECT * FROM vehicle_service_types ORDER BY label ASC
-- backupData / deleteAll
SELECT * FROM vehicle_service_types
DELETE FROM vehicle_service_types
```
Plus `insert` (ABORT), `update`, `delete`, `insertAll` (REPLACE).

#### Projections (read-only, not tables)
| class | fields |
|---|---|
| VehicleCount | vehicleId: String, count: Int |
| VehicleMaxOdometer | vehicleId: String, maxOdometer: Long |
| ServiceTypeLastOdometer | vehicleId, vehicleServiceTypeId, lastOdometer: Long (declared, currently unused by any DAO) |
| ServiceTypeLastService | vehicleId, vehicleServiceTypeId, lastOdometer: Long, lastDate: LocalDate?, lastAmount: Double? |
| VehicleSpendRow / VehicleServiceSpendRow | vehicleId, total: Double |
| ServiceTypeSpendRow | vehicleServiceTypeId, total |
| MostExpensiveRefuelRow | vehicleId, date: LocalDate?, place: String?, unitPrice: Double |
| MostExpensiveServiceRow | vehicleId, vehicleServiceTypeId, date: LocalDate?, place?, amount |
| RefuelDateRow | vehicleId, date: LocalDate? |
| AveragePriceByFuelUnitRow | fuelUnit: FuelUnit, avgPrice: Double |
| Derived in repositories (not DAO; reports agent's scope, defined in `data/reports/`): CostPerKmRow, ConsumptionRow, AverageIntervalRow, ReportFilters(vehicleId?, year?, month?) |

`toEpochDayRange(year, month)`: null if year null; with month -> `[first of month, last of month]`; else `[Jan 1, Dec 31]`, both as epoch-days, inclusive. Port this helper into the data layer (e.g. `lib/data/reports/epoch_day_range.dart`).

### 1.5 App-enforced integrity rules
1. **Vehicle deletion** (VehicleViewModel.deleteVehicle), checked in this order, first failure emits an error and aborts: refuels count > 0 -> `HasRefuels`; services count > 0 -> `HasServices`; reminders count > 0 -> `HasServiceReminders`. Otherwise delete the vehicle.
2. **Service deletion**: delete the row directly.
3. **Duplicate plate**: unique index -> constraint exception -> UI error `DuplicatePlate`.
4. No guard exists in the data layer for deleting a service type that is still referenced (verify in the services/types UI agent's scope; recommended: add the same count-guard in Flutter, but note it is a behaviour addition).
5. Odometer helpers: UI uses `max(refuel max odometer, service max odometer)` per vehicle (`getMaxOdometerForVehicle` on both DAOs and the Flow variants) to validate/suggest odometer values.

### 1.6 Backup/restore data semantics (affects DB operations)
- Restore (`BackupRepository.restore`): fetch all 5 tables first (network), then in ONE transaction: delete in order reminders -> services -> refuels -> vehicles -> service_types; then `insertAll` (REPLACE) in order types -> vehicles -> refuels -> services -> reminders. Returns the total row count.
- Backup upload order: vehicles, vehicle_refuels, vehicle_services, vehicle_service_types, vehicle_service_reminders.

### 1.7 Seeder (`seedDatabase(db)`, triggered from Settings, destructive)
Calls `db.clearAllTables()` first (all tables), then inserts (all ids random UUIDs, `color` = random pick from the 9 predefined hex colours, tank_status = random of 25/50/75/100):
- 1 service type: `icon "mdi-car-wrench"`, `label "Tagliando"`.
- Vehicle 1: `AA123BB`, Fiat Punto, 2019, DIESEL, LITERS, purchase 2019-06-01, purchase_odometer 0. Reminder every 10000 for Tagliando. 8 refuels (date, odometer, liters, unit_price, total_price) with M2 = now-2 months, M1 = now-1 month (day set by `withDayOfMonth`):
  M2-10 50000 40.0 1.82 72.80; M2-11 51200 38.5 1.79 68.92; M2-12 52500 42.0 1.85 77.70; M1-01 53800 39.0 1.80 70.20; M1-02 55000 41.5 1.83 75.95; M1-03 56300 38.0 1.78 67.64; M1-04 57500 40.0 1.86 74.40; M1-05 58700 37.5 1.81 67.88. One service: Tagliando, date M1-10, amount 150.0, odometer 50000.
- Vehicle 2: `CC456DD`, Alfa Romeo Giulia, 2021, PETROL, LITERS, purchase 2021-03-15, odometer 0. Reminder every 10000. 8 refuels: M2-10 80000 45.0 1.82 81.90; M2-11 81500 43.5 1.79 77.87; M2-12 83200 46.0 1.85 85.10; M1-01 85000 44.0 1.80 79.20; M1-02 87000 47.5 1.83 86.93; M1-03 89000 45.0 1.78 80.10; M1-04 91000 46.5 1.86 86.49; M1-05 92500 44.0 1.81 79.64. One service: Tagliando, date M1-08, amount 250.0, odometer 80000.
- Totals: 1 type, 2 vehicles, 2 reminders, 16 refuels, 2 services. Refuels have no `place`. Only non-deterministic parts: UUIDs, colours, tank_status, and "now".
- Port as a Dart function `seedDatabase(AppDatabase db)` in one `db.transaction`. Put the colour list in the data/theme layer (shared constant).

### 1.8 Behaviours asserted by the DAO tests (port all as Dart tests)
Test setup: in-memory DB, fresh per test; vehicle fixture `id v1, plate AA000AA, Fiat 500, 2020, PETROL, LITERS`; second vehicle `v2 / BB111BB`.
- VehicleDao: insert then getAll has 1 row; read returns id/plate; update changes brand+model (`Alfa Romeo`/`Giulia`); delete removes; getById returns entity; getById unknown -> null.
- VehicleRefuelDao (fixture r1, v1, 2024-01-15, unit 1.85, 40.0 L, total 74.0, tank 100, odo 10000): insert -> 1 row in the paged query (vehicleId null); read id + liters; update liters 55.0 / total 101.75; delete -> 0; `getMaxOdometerForVehicle` returns max (10000/15000/12000 -> 15000); ignores other vehicles (v1 10000 vs v2 99000 -> 10000); null when no data.
- VehicleServiceDaoTest (fixture s1, v1, st1, 2024-03-10, 89.50, odo 20000; prerequisite type `st1 build "Oil Change"`): insert/read/update (amount 120.0, place "Officina Roma")/delete; max odometer (20000/35000/28000 -> 35000); ignores other vehicles; null when none.
- VehicleServiceReminderDao (rem1, v1, st1, every 10000): insert/read/update (every 15000)/delete.
- VehicleServiceTypeDao (st1, "build", "Oil Change"): insert/read/update (label "Engine Oil", icon "engineering")/delete.
- Note: existing tests do NOT cover count/aggregate/report queries, unique plate, ordering, or replace-on-insertAll. Add these (section 3).
- Repository unit tests exist under `app/src/test/.../data/repository/*Test.kt` (mock-based; the Dart repo tests can mirror them).

### 1.9 Paging facts
Paged DAO queries: vehicles (brand, model ASC), refuels (date DESC), services (date DESC), reminders (unordered). All four repositories use `PagingConfig(pageSize = 7, initialLoadSize = 7)` (AGENTS.md/DB.md saying 20 is wrong; the code uses **7**). Filter by vehicle is a nullable param (null = all), driven by a `StateFlow<String?>` + `flatMapLatest` in the ViewModel. Tests load a single refresh page of size 10 with `vehicleId = null`.

## 2. Flutter mapping

### 2.1 Packages
| need | package | why |
|---|---|---|
| SQLite + typed queries + reactive streams | `drift` + `drift_flutter` (runtime), `drift_dev` + `build_runner` (dev) | Closest analogue of Room: typed tables, raw `customSelect(...).watch()` for the verbatim SQL, transactions, stream invalidation by table, in-memory DB for tests (`NativeDatabase.memory()`), schema migrations/step-by-step helpers. `drift_flutter`'s `driftDatabase(name: 'myvehicles')` handles the path and isolates. |
| sqlite binaries | `sqlite3_flutter_libs` (pulled by drift_flutter) | bundled SQLite, consistent behaviour across platforms |
| IDs | `uuid` (`const Uuid().v4()`) | same format as Kotlin UUID strings |
| tests | `drift_dev` testing utils, `flutter_test`/`test` | in-memory DB |

Check current versions with `flutter pub add` (Dart SDK ^3.14 is very new; if `drift_dev`'s generator conflicts with the SDK, see the `dart-resolve-package-conflicts` skill). Alternative considered: `sqflite` + hand-written streams (more boilerplate, no reactive queries), `floor` (poorly maintained), `isar`/`objectbox` (not SQL; the project spec is SQL queries and JSON backup in snake_case rows). Drift is the recommendation. Do not use `LocalDate`-like packages: use `int epochDay` in the table and a tiny Dart value class / extension (`DateTime.utc`) in the domain layer.

### 2.2 Modelling in drift
- Files: `lib/data/local/tables.dart` (tables), `lib/data/local/app_database.dart` (`@DriftDatabase(tables: [...], daos: [...])`), `lib/data/local/daos/*.dart`, `lib/data/local/converters.dart`, `lib/data/models/*` (enums, projections), `lib/data/repositories/*`.
- Table class names plural CamelCase but force exact SQL names: `class Vehicles extends Table { ... }` -> drift snake_cases class names (`vehicles`, `vehicle_refuels`, `vehicle_service_types`, `vehicle_services`, `vehicle_service_reminders`). Column getters in lowerCamel become snake_case (`plateNumber` -> `plate_number`) - matches exactly; override with `.named('...')` if in doubt. Verify against the generated `CREATE TABLE`.
- Types: `TextColumn get id => text()();` primary key via `@override Set<Column> get primaryKey => {id};` (do NOT use autoIncrement). `IntColumn` for year, epoch-day, odometer, tank_status, every (SQLite INTEGER is 64-bit; Dart int is 64-bit on native). `RealColumn` for prices/liters/amount. Nullable via `.nullable()`.
- Enums: `TextColumn get fuelType => textEnum<FuelType>()();` (stores enum `name`, matching Room). Dart enums use idiomatic lowerCamel values (`enum FuelType { petrol, diesel }`) with a `wireName` (`PETROL`/`DIESEL`/`LITERS`) and a custom `TypeConverter<FuelType,String>`; the stored and backup value MUST remain `PETROL`/`DIESEL`/`LITERS`.
- Dates: keep as `IntColumn` named exactly as before; expose domain accessors. Recommended helper in `lib/data/local/epoch_day.dart`: `int toEpochDay(DateTime d)` using `DateTime.utc(d.year, d.month, d.day)` and `DateTime fromEpochDay(int n)` (UTC). Option: `TypeConverter<DateTime,int>` named `EpochDayConverter` applied with `.map(...)`; but raw SQL report queries compare integers, so keep the raw int for report params and convert only at the entity boundary.
- Vehicle color: `TextColumn get color => text().withDefault(const Constant('#4CAF50'))();` (a SQL default is harmless and compatible).
- Unique plate: `@TableIndex(name: 'index_vehicles_plate_number', unique: true, columns: {#plateNumber})` or `List<Set<Column>> get uniqueKeys => [{plateNumber}]`.
- Conflict strategies: `insert(...)` default `InsertMode.insert` = ABORT (throws `SqliteException`; map code 2067/1555 constraint to `DuplicatePlate` when the message contains `vehicles.plate_number`). `insertAll` = `batch((b) => b.insertAll(table, rows, mode: InsertMode.insertOrReplace))`.
- Update/delete by PK: `update(t).replace(row)` (throws if row missing? it returns bool; fine) or `(update(t)..where((x) => x.id.equals(id))).write(...)`; `delete(t).delete(row)` / `(delete(t)..where(id)).go()`.
- Foreign keys: do NOT declare `references()`; keep logical refs only (drift enables `PRAGMA foreign_keys` by default only when you add FKs; to avoid surprises, nothing to declare).

### 2.3 Flow -> Stream, Paging -> offset pages
- Room `Flow<List<T>>` -> `Stream<List<T>>` via `select(table).watch()` or `customSelect(sql, variables:[...], readsFrom:{table1, table2}).watch().map(...)`. `readsFrom` MUST list every table the SQL touches, otherwise the stream will not refresh. One-shot `suspend` -> `Future` via `.get()` / `.getSingleOrNull()`.
- Nullable-filter SQL: reuse the verbatim queries with numbered placeholders so each parameter is bound once and used many times, e.g.
  ```dart
  customSelect(
    'SELECT * FROM vehicle_refuels WHERE (?1 IS NULL OR vehicle_id = ?1) ORDER BY date DESC LIMIT ?2 OFFSET ?3',
    variables: [Variable<String>(vehicleId), Variable<int>(limit), Variable<int>(offset)],
    readsFrom: {vehicleRefuels},
  )
  ```
  (`Variable<String>(null)` binds NULL.) Replace `:name` by `?N`.
- Paging 3 replacement: no package required. Implement a small `PagedQuery<T>` controller (in the data or presentation layer) holding `List<T> items`, `bool hasMore`, `pageSize = 7` (original value; UI agent may raise it to 20 for tall lists - keep configurable, default 7 for parity... consider `initialLoad = 7`), `loadMore()` reading `LIMIT pageSize OFFSET items.length`, and `reset()` when the vehicle filter changes (equivalent to `flatMapLatest`). Invalidation: listen to `customSelect(...).watch()` of a `COUNT(*)`/"latest" query (or `select(table).watch()` with `readsFrom`) to re-run the pages loaded so far (re-query `LIMIT items.length`) when a row is inserted/updated/deleted, mirroring PagingSource invalidation. Simplest robust design: expose `Stream<List<T>> watchPage({String? vehicleId, required int limit})` (OFFSET 0, LIMIT = pages*pageSize) and let the UI increase `limit` as the list scrolls (ListView near-end trigger); `hasMore = rows.length == limit`. This keeps drift's reactive updates for free and is what we recommend.
- Add a stable tie-breaker for paging: `ORDER BY date DESC, id` (the original has none, which can make offset pages unstable for equal dates; adding `id` does not change visible ordering semantics beyond ties). For vehicles: `ORDER BY brand ASC, model ASC, id`.
- State layer is outside this file; repositories should expose Streams/Futures only (no UI types), so any state library (Riverpod/Bloc/ChangeNotifier) can be used.

### 2.4 Data-compat note (backup/restore JSON)
`BackupRepository` builds Gson with `FieldNamingPolicy.LOWER_CASE_WITH_UNDERSCORES` and serialises the Room entities directly, so the wire format equals the **entity fields converted to snake_case**, which equals the SQL column names:
- vehicles: `id, plate_number, brand, model, year, fuel_type ("PETROL"|"DIESEL"), fuel_unit ("LITERS"), purchase_date (epoch-day int | null), purchase_odometer (int|null), color`
- vehicle_refuels: `id, vehicle_id, date (epoch-day), unit_price, liters, total_price, tank_status, place, odometer`
- vehicle_services: `id, vehicle_id, vehicle_service_type_id, date (epoch-day), amount, place, notes, odometer`
- vehicle_service_types: `id, icon, label`
- vehicle_service_reminders: `id, vehicle_id, vehicle_service_type_id, every`
Request: `POST backup/<table>` body `{"version":"6","data":[ ...rows... ]}`; restore `GET backup/<table>?version=6` -> `{"data":[...]}`. Header `x-api-key`. HTTP 409 = version mismatch. `LocalDate` <-> epoch-day int via a custom adapter; enums by name. Null fields: Gson omits nulls by default on serialisation (no `serializeNulls`), so absent keys must be accepted as null on restore (`Map['x']` null-safe parsing). Nulls omitted on upload is the Android behaviour; sending explicit nulls is probably harmless but unverified against the reference server (`my-vehicles-an-backup-agent`).
Therefore: **keep identical table names, column names, enum strings and epoch-day encoding**. Then `toJson`/`fromJson` of the drift row classes (use `@JsonKey`-free default; drift's generated `toJson` uses camelCase by default, so either set `DriftDatabase`'s `build.yaml` option `use_column_name_as_json_key: true` or write explicit backup mappers `Map<String,Object?> toBackupJson()` / `fromBackupJson`) is a 1:1 mapping. Recommended: explicit mapper functions in `lib/data/backup/backup_mappers.dart` (backup agent owns usage; this layer exposes `backupData()` + `deleteAll()` + `insertAll()` on each DAO and a `restoreAll({types, vehicles, refuels, services, reminders})` transaction on the database implementing the order in 1.6).

## 3. Implementation steps (build order)

- [x] Step 1.1 Add dependencies: `flutter pub add drift drift_flutter uuid` and `flutter pub add --dev drift_dev build_runner`. Verify `flutter pub get` resolves on Dart ^3.14 (else apply `dart-resolve-package-conflicts`). Create `build.yaml` if needed (`drift_dev: options: { sql: { dialects: [sqlite] } }`).
- [x] Step 1.2 Create domain enums `FuelType {PETROL, DIESEL}`, `FuelUnit {LITERS}` (+ `physicalUnit` -> "L") in `lib/data/models/`, lowerCamel values with a `wireName`. Unit test: `wireName` values equal `PETROL/DIESEL/LITERS`.
- [x] Step 1.3 Add `epoch_day.dart` (`toEpochDay(DateTime)`, `fromEpochDay(int)`, `epochDayRange(year, month)` port of `toEpochDayRange`). Unit tests: 1970-01-01 -> 0; 2024-01-15 -> 19737; round trip; timezone independence (construct from local DateTime near midnight); range for Feb leap year, December, whole year, null year.
- [x] Step 1.4 Define the 5 drift tables in `tables.dart` exactly per section 1.1 (names, nullability, unique plate index, color default). Run `dart run build_runner build`. Inspect the generated SQL (`schema` dump or a test that reads `sqlite_master`) and assert table/column/index names.
- [x] Step 1.5 `AppDatabase` with `schemaVersion = 1`, `driftDatabase(name: 'myvehicles')` for runtime, a named constructor taking a `QueryExecutor` for tests (`NativeDatabase.memory()`), `kBackupSchemaVersion = 6` constant, and a `MigrationStrategy` with `onCreate: createAll`. Enable `PRAGMA foreign_keys` untouched (no FKs).
- [x] Step 1.6 `VehicleDao`: watchAll (ordered `brand ASC, model ASC, id`), `watchPage(limit)`, insert (ABORT), update, delete, getById, backupData, deleteAll, insertAll(REPLACE). Tests (port of VehicleDaoTest): create, read, update, delete, getById found, getById null. New tests: duplicate plate insert throws; ordering by brand then model; insertAll replaces same id; stream emits again after insert.
- [x] Step 1.7 `VehicleServiceTypeDao`: watchAll ordered `label ASC`, CRUD, backup/deleteAll/insertAll. Port VehicleServiceTypeDaoTest + ordering test.
- [x] Step 1.8 `VehicleRefuelDao` CRUD + `watchPage({vehicleId, limit})` (`date DESC`), `countByVehicleId`, `watchCountByVehicle`, `watchMaxOdometerByVehicle`, `getMaxOdometerForVehicle`, backup/deleteAll/insertAll. Port VehicleRefuelDaoTest (max across refuels, ignores other vehicles, null when none) + tests for filter by vehicleId, DESC ordering, count, grouping, null-odometer exclusion, stream re-emission.
- [ ] Step 1.9 *(superseded by the Reports redesign, see `00-roadmap.md`)* Refuel report queries (verbatim SQL with `?N` params): `getRefuelsWithOdometer`, `getAveragePriceByFuelUnit`, `getTotalSpendByVehicle`, `getMostExpensiveRefuel`, `getRefuelDates` + projection classes. Tests with small fixtures: inclusive from/to bounds, null bounds = unbounded, avg price = sum(total)/sum(liters) grouped by fuel unit (map TEXT -> FuelUnit), HAVING excludes zero liters, most-expensive picks max unit_price, results ordered `vehicle_id, date ASC`.
- [x] Step 1.10 `VehicleServiceDao` CRUD + `watchPage`, counts, max odometers, `watchLastServiceByVehicleAndType` (+ snapshot `getLast...()`), report queries (`getSpendByServiceType`, `getTotalSpendByVehicle`, `getMostExpensiveService`), backup/deleteAll/insertAll. Port VehicleServiceDaoTest + tests: last-service picks latest date per (vehicle,type), null odometer -> 0, spend sorted DESC, date bounds inclusive, most expensive LIMIT 1. *(Report queries moved to phase R, Reports redesign; backup/deleteAll/insertAll owned by Step 1.14.)*
- [x] Step 1.11 `VehicleServiceReminderDao` CRUD + `watchPage(vehicleId, limit)`, `countByVehicleId`, backup/deleteAll/insertAll. Port VehicleServiceReminderDaoTest + filter test.
- [x] Step 1.12 Repositories in `lib/data/repositories/` (Vehicle, VehicleRefuel, VehicleService, VehicleServiceType, VehicleServiceReminder) thin wrappers over DAOs exposing Streams/Futures. Port `VehicleRefuelRepositoryTest`, `VehicleServiceRepositoryTest`, `VehicleServiceReminderRepositoryTest`, `VehicleRepositoryTest`, `VehicleServiceTypeRepositoryTest` (read them in the Kotlin repo for exact cases).
- [x] Step 1.13 Vehicle delete guard in `VehicleRepositoryLocal.delete`: one transaction, checks refuels → services → reminders and returns `Result.error` with `VehicleHasRefuelsError` / `VehicleHasServicesError` / `VehicleHasServiceRemindersError` (sealed `DeleteVehicleError`), else deletes. Save maps the unique-plate violation to `DuplicatePlateError`, anything else to `UnknownSaveVehicleError` (sealed `SaveVehicleError`). Tests for each branch.
- [x] Step 1.14 `restoreAll`/`backup` data hooks on `AppDatabase`: single-transaction clear + reinsert in the order of 1.6; mappers `toBackupJson`/`fromBackupJson` for 5 tables (snake_case keys, epoch-day ints, enum names, omit-or-null nulls; accept missing keys). Tests: JSON round trip for every table; restore wipes previous rows; transaction rollback when an insert fails (old data preserved). Coordinate the file contract with the backup agent.
- [x] Step 1.15 `seedDatabase(AppDatabase)` per section 1.7 in one transaction (clear all tables first, then insert). Test: counts (1 type, 2 vehicles, 2 reminders, 16 refuels, 2 services), plates `AA123BB`/`CC456DD`, odometer series, `fuel_type` values, all dates within the previous two months relative to an injectable `now` (inject `DateTime now` param for determinism), idempotent when run twice.
- [x] Step 1.16 Cross-cutting checks: `dart analyze` clean, `flutter test test/data` green, a test that walks `sqlite_master` and compares against a fixture of the v6 layout (guards against accidental renames that break backup JSON), and a short `PagedQuery`/`watchPage` test (limit grows -> more rows, stream refreshes on insert).
- [ ] Step 1.17 *(moved to `02` Step 2.17, see `00-roadmap.md`)* Provide the `AppDatabase` instance + repositories to the app via the DI approach chosen by the architecture agent (e.g. Riverpod providers or a simple `InheritedWidget`/`get_it`), with `ref.onDispose(db.close)`; no UI code in this step.

Skills per step: see `00-roadmap.md`.

## 4. Gotchas summary
- DB.md v7 / epoch-milli refuel date is wrong; use epoch-day everywhere.
- The Kotlin page size is 7 (not 20 as its docs say); pick whatever page size suits the Flutter list.
- `insertAll` is REPLACE (upsert); `insert` is ABORT.
- `GROUP BY` last-service query has bare columns; keep verbatim.
- `vehicle_service_reminders` list has no ORDER BY.
- Backup uses snake_case JSON; version string `"6"`.
- Plate uniqueness is case-sensitive as stored (no COLLATE NOCASE, no normalisation in the data layer; check whether UI upper-cases).
