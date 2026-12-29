# 06 - Reports (redesigned from scratch)

Scope: what the Reports tab answers, with exact inputs, formulas, units and edge cases. This doc replaces `02` §5.1–5.9 and §5.11 and `04` §2.6, which stay only as the Kotlin inventory. `02` §5.10 (reminder progress) is reused, not changed.
Constraints: the DB layout is frozen at Room v6 (`01` §1.1), so nothing here needs a schema change. Architecture per `AGENTS.md`: row queries in drift DAOs, a repository exposing a `Stream`, every calculation a pure function in `lib/domain`, one `ReportsViewModel`.

> Decisions D-R1…D-R14 were taken with the user in Step R.1 (§8). D-R10, D-R11, D-R14 and the detail choices in this doc were confirmed at approval (2026-12-28). Visual design (layout, chart types, colours) is left to Step R.2 (§7).

---

## 1. Questions answered

| § | Question | ID | Scope |
|---|---|---|---|
| 4.1 | How much did I spend, and on fuel vs. services? | Q1 | vehicle + period |
| 4.2 | How does spending evolve over time? | Q2 | vehicle + period |
| 4.3 | How much do I drive? | Q7 | vehicle + period |
| 4.4 | What does each km cost (fuel only / fuel + services)? | Q3 | vehicle + period |
| 4.5 | What is my real consumption? | Q4 | vehicle + period |
| 4.6 | What am I paying for fuel? | Q6 | vehicle + period |
| 4.7 | What are my refuel habits? | Q8 | vehicle + period |
| 4.8 | Where does service money go? | Q9 | vehicle + period |
| 4.9 | When did I last do each service? | Q11 | vehicle only |
| 4.10 | What were my biggest single expenses? | Q12 | vehicle + period |
| 4.11 | Is any maintenance due? | (K11) | vehicle only |

Out of v1: Q5 as a standalone section (consumption over time is the chart series in §4.5), Q10 full reminder cards (replaced by §4.11), Q13 vehicle ranking, Q14 yearly projection. Services include every service type, so non-maintenance costs logged as types ("Bollo", "Assicurazione") count as services everywhere.

## 2. Filters

### 2.1 Vehicle
`vehicleId: String?`: null = **All vehicles**, else one vehicle. Default: All vehicles. With All vehicles a section shows a fleet value and, where §4 says so, one row per vehicle (sorted by the row's main value desc, then vehicle display name asc). The filter is **independent from the Reminders screen filter** (D-R3): nothing is shared, the roadmap note on a shared Reminders/Reports filter is closed. If the selected vehicle is deleted, the filter resets to All vehicles (as the list screens do). With no vehicles at all, the screen shows one empty state (no sections).

### 2.2 Period
A `ReportPeriod` resolves to inclusive epoch-day bounds `[from, to]` (`null` = unbounded) from an injectable `today` (epoch day of the device's **local** calendar date, `toEpochDay(DateTime.now())`). Every period filter tests `date` (epoch day) with `from <= date <= to`.

| Preset | `from` | `to` |
|---|---|---|
| This month | 1st of today's month | today |
| Last 12 months (**default**) | 1st of the month 11 months before today's month | today |
| This year (calendar YTD, labelled so) | 1 Jan of today's year | today |
| Last year | 1 Jan of today's year − 1 | 31 Dec of today's year − 1 |
| All time | null | null |
| Custom | picked start date | picked end date (picker enforces `from <= to`) |

Example, today = 2026-12-28: last 12 months = 2026-01-01..2026-12-28; this month = 2026-12-01..2026-12-28. Last 12 months is month-aligned so its chart has exactly 12 monthly buckets (the current one partial).
Why last 12 months is the default: it is never near-empty (unlike this month/this year in January), covers a full seasonal cycle, and has a meaningful trend.
Records dated after today fall outside every preset except All time and a custom range that includes them.

### 2.3 Chart buckets (D-R13)
Effective range: `[from, to]`; for All time, `from` = the earliest refuel/service date in vehicle scope and `to` = max(today, latest such date). Span in months `n = (y2 − y1)·12 + (m2 − m1) + 1`. **n ≤ 24 → monthly buckets, else yearly.** Buckets cover the whole effective range, first and last possibly partial (they only include in-period days). Bucket of a record = calendar month (or year) of `fromEpochDay(date)` (UTC). No data in scope for All time → no buckets.

## 3. Shared inputs and rules

### 3.1 Data loaded
The datasets are small (a personal log, hundreds to a few thousand rows), so the DAOs return **rows**, not aggregates, and all aggregation is pure Dart (tests need no DB, one snapshot feeds every section). Queries, each a drift `watch`:
- `SELECT * FROM vehicles`
- `SELECT * FROM vehicle_refuels ORDER BY vehicle_id, date, odometer, id`
- `SELECT * FROM vehicle_services ORDER BY vehicle_id, date, odometer, id`
- `SELECT * FROM vehicle_service_types`, `SELECT * FROM vehicle_service_reminders`

The repository combines them into one `Stream<ReportData>` (domain models). Vehicle and period filtering happen in Dart: consumption and km need rows before the period start as anchors, and a filter change needs no requery. Rows whose `vehicle_id` matches no vehicle (bad imports) are ignored by every section.

### 3.2 Ordering and ties (D-R11, default)
Pure functions sort their own input; they never rely on SQL order. Chronological key: `(date, odometer ?? -1, id)` ascending. "Latest" = max by that key. "Top by value" ties: latest date, then highest `id` (string compare).

### 3.3 Odometer readings and km in period (D-R5, D-R9)
Readings of vehicle `v`: every refuel and service of `v` with `odometer != null`, plus `(purchase_date, purchase_odometer)` when **both** are non-null. Sorted by `(date, odometer, sourceId)`.
```
end   = latest reading with from <= date <= to            (none -> km undefined: noReadingInPeriod)
start = latest reading with date < from                   (from == null or none -> earliest reading with date in P)
if start is end              -> km undefined: singleReading
km = end.odometer - start.odometer
if km < 0                    -> km undefined: inconsistentOdometer
```
Fleet km = Σ km of vehicles whose km is defined. Costs are attributed **strictly by date** (D-R5), independent of readings.

### 3.4 Section states
The screen has one load state from the stream: Loading (before the first snapshot), Error (stream error, retry), Ready. Inside Ready every section is:
- **Ready(data)**;
- **Empty**: no records of the section's kind in scope (spend totals never use it: they show €0, D-R11);
- **Insufficient(reason)**: records exist but the metric needs more, shown as "–" plus a one-line reason. Reasons: `noReadingInPeriod`, `singleReading`, `inconsistentOdometer`, `zeroKm`, `noConsumptionPair`, `oneRefuel`.

This supersedes Kotlin's per-card sequential loading (`02` §5.11): one snapshot is computed synchronously, so sections cannot load or fail independently.

### 3.5 Units and rounding (D-R14, default)
Compute in `double`, round only for display through `context.formatters`. € 2 dp, €/km 3 dp, €/L 3 dp, km/L 2 dp, L/100km 1 dp, km and km/month 0 dp, days 1 dp, share % 0 dp. Always `€`, dates `dd/MM/yyyy`, locale decimal separator. Quantity unit labels come from `FuelUnit.physicalUnit` ("L"): quantities and prices are **never summed or averaged across different `FuelUnit`s** (today only LITERS exists, so the rule is a guard).

## 4. Sections

### 4.1 Spend (Q1)
Input: refuels and services with date in P, in vehicle scope. `fuel = Σ total_price`, `services = Σ amount`, `total = fuel + services`; also `refuelCount`, `serviceCount`. Fleet: the three sums. All vehicles: per-vehicle rows `{vehicle, fuel, services, total}` for vehicles with at least one refuel or service in P, sorted by total desc. No rows → €0 (never Empty).

### 4.2 Spending trend (Q2)
Buckets per §2.3. Per bucket: `fuel`, `services` (sums by record date), plus per-vehicle `{fuel, services}` when All vehicles. Empty bucket = 0. Empty when there are no buckets.

### 4.3 Km driven (Q7)
Per vehicle: `km` per §3.3, the `start`/`end` readings used, and `kmPerMonth = km × 30.4375 / (end.date − start.date)` (undefined when the dates are equal). Fleet: Σ km over vehicles with defined km; fleet km/month = Σ of the per-vehicle km/month. All vehicles: per-vehicle rows, an undefined km shows its reason. Single vehicle with undefined km → Insufficient(reason).

### 4.4 Cost per km (Q3, D-R8)
Per vehicle with `km > 0`: `fuelPerKm = fuel / km`, `runningPerKm = (fuel + services) / km`, fuel and services from §4.1 for that vehicle. `km == 0` → Insufficient(`zeroKm`); km undefined → its §3.3 reason.
Fleet: numerator and denominator only over vehicles with `km > 0`: `Σ fuel_v / Σ km_v` and `Σ (fuel_v + services_v) / Σ km_v`; expose `excludedVehicleCount` (vehicles with costs in P but no usable km) so the UI can footnote it. All vehicles: per-vehicle rows sorted by `runningPerKm` desc.
Known bias, accepted: costs by date include fuel bought in P but burnt after it; over long periods it vanishes. Purchase price/depreciation are not stored, so they are not included.

### 4.5 Consumption (Q4, D-R6, D-R7)
Per vehicle, over **all** its refuels (not period-filtered), sorted per §3.2. `full` = `tank_status == 100`, meaning the tank is full **after** the refuel.

**Full-to-full**:
```
anchor = null; liters = 0
for r in refuels:
  if anchor != null: liters += r.liters
  if r is full and r.odometer != null:
    if anchor != null:
      km = r.odometer - anchor.odometer
      if km > 0: emit Segment(end: r, km, liters)        // else: discard this segment
    anchor = r; liters = 0
```
A full refuel without odometer, and any non-full refuel, only adds its liters (the tank was full at both ends, so all fuel added in between was burnt over `km`). A discarded segment (`km <= 0`) restarts the chain at `r`. A segment belongs to P when `end.date` ∈ P.
**Method per vehicle and period**: full-to-full when ≥ 1 segment ends in P; otherwise the **naive fallback** (Kotlin K2 with fixes): pairs `(prev, curr)` of consecutive refuels **with odometer**, `curr.date` ∈ P, `Δkm = curr.odometer − prev.odometer > 0`; sum `Δkm` and `curr.liters`. No such pair → Insufficient(`noConsumptionPair`).
Result: `km = Σ km`, `liters = Σ liters`, `kmPerL = km / liters` (**primary**), `lPer100km = liters / km × 100` (secondary), `method` (fullToFull | naive, the UI labels "estimated" for naive), `sampleCount` (segments or pairs). `liters == 0` is impossible with positive-quantity validation; treat it as Insufficient(`noConsumptionPair`).
Fleet: **no fleet consumption** (different cars and fuels: an average answers nothing). All vehicles: per-vehicle rows only, sorted by vehicle name, each with its own unit label and method.
Trend series (single vehicle only): per bucket, `Σ km / Σ liters` of the segments (or naive pairs, same method as the period) whose end date is in the bucket; no sample → gap (null), never 0.
Limit, documented in the UI help: a refuel missing from the log makes a segment's liters too low; it cannot be detected.

### 4.6 Fuel price (Q6, D-R10, default)
Refuels in P and scope, joined to their vehicle, grouped by `(fuel_type, fuel_unit)`. Per group: `avgPrice = Σ total_price / Σ liters` (volume-weighted; groups with `Σ liters == 0` dropped), `minUnitPrice = min unit_price`, `maxUnitPrice = max unit_price`, `refuelCount`. Groups sorted by `FuelType` declaration order. Trend: per bucket per group, `Σ total_price / Σ liters`; no refuel in the bucket → gap. Avg uses what was paid (`total_price`), min/max use the entered `unit_price`, so the average can sit slightly outside them on inconsistent rows; accepted. Empty when no refuels in P.

### 4.7 Refuel habits (Q8)
Per vehicle, refuels in P: `count`, `Σ liters`, `avgLitersPerRefuel = Σ liters / count`, `avgSpendPerRefuel = Σ total_price / count`, `avgDaysBetween = (lastDate − firstDate) / (count − 1)` (equals the mean of the gaps; same-day refuels are 0-day gaps, as in K6; `count < 2` → that value is Insufficient(`oneRefuel`)). Fleet: `count`, `avgSpendPerRefuel`, `Σ liters` per `FuelUnit`; no fleet interval. All vehicles: per-vehicle rows sorted by count desc. Empty when no refuels in P.

### 4.8 Spend by service type (Q9)
Services in P and scope grouped by `vehicle_service_type_id`: `{type, total = Σ amount, count, share = total / Σ all services in P}`, sorted by total desc, then label asc. All vehicles: summed across vehicles. A type id with no type row → localized "unknown type" label. Empty when no services in P.

### 4.9 Last service per type (Q11)
Vehicle scope only, **period ignored** (it is a current-state question, K9 parity). Per `(vehicle, type)`: the latest service per §3.2. Fields: `date`, `odometer?`, `daysSince = today − date` (negative if future-dated: show 0), `kmSince = current(v) − odometer` when both known and ≥ 0, else null; `current(v)` = `ReminderOdometers.currentOdometerFor` (`02` §5.10), so it matches the Reminders screen. Sorted by date desc. All vehicles: rows grouped by vehicle (vehicle name asc). Empty when the scope has no services.

### 4.10 Biggest expenses (Q12)
In P and scope, three single records, each `null` when none, ties per §3.2:
- `topRefuelByTotal`: max `total_price`;
- `topRefuelByUnitPrice`: max `unit_price` (K5 parity);
- `topService`: max `amount`.
Each exposes date, vehicle, place, the value (and service type for the service). Empty when all three are null.

### 4.11 Reminders summary (D-R12)
Vehicle scope (the Reports filter), period ignored. For each reminder, `ReminderOdometers.progressFor` (`02` §5.10) and its status: overdue when `isOverdue`, due soon when `progress >= 0.9` and not overdue. The 0.9 threshold and the status rule move from `lib/ui/core/widgets/reminder_status_chip.dart` to `lib/domain/reminder_progress.dart` (R.3) so the chip and this section share one definition. Exposes `overdueCount`, `dueSoonCount`, `total`, and `next`: the non-overdue reminder with the smallest `remainingKm` (ties: vehicle name, type label). Tapping opens the Reminders screen without changing its own filter. Empty when the scope has no reminders.

## 5. Kotlin coverage

| Kotlin | Covered by | Kotlin bug or quirk deliberately fixed |
|---|---|---|
| K1 Cost per km | §4.4 fuelPerKm (+ runningPerKm) | Services were excluded despite the title; pairs with Δkm ≤ 0 dropped their cost; first refuel's cost lost; same-day order undefined; purchase odometer ignored; month-without-year honoured only here |
| K2 Consumption km/L, L/100km | §4.5 | Naive only, tank status unused; `liters == 0` gave +∞; L/100km was the headline (now km/L primary) |
| K3 Avg price per fuel unit | §4.6 avgPrice | Grouped by unit, so petrol and diesel were averaged together; now per fuel type |
| K4 Total fuel spend | §4.1 fuel | Ignored the vehicle filter; no grand total |
| K5 Most expensive refuel (€/L) | §4.10 topRefuelByUnitPrice (+ byTotal) | Ties arbitrary |
| K6 Avg refuel interval | §4.7 avgDaysBetween | Ignored the period |
| K7 Total service spend | §4.1 services | Ignored the vehicle filter; no grand total |
| K8 Spend by service type | §4.8 (+ count, share) | Unordered ties |
| K9 Last service per type | §4.9 (+ days/km since) | Same-day duplicates picked an arbitrary row |
| K10 Most expensive service | §4.10 topService | Ties arbitrary |
| K11 Reminders cluster | §4.11 summary | Duplicated the Reminders screen; filter shared with it |
| Year + month dropdowns | §2.2 presets + custom | Month ignored when year was null |

## 6. Worked fixtures (R.3 tests, values before display rounding)

**F1 Consumption full-to-full**, vehicle A, P = custom 2026-01-01..2026-12-31. Refuels (id, date, odometer, liters, tank_status):

| id | date | odo | L | tank |
|---|---|---|---|---|
| r1 | 2025-12-20 | 10 000 | 40 | 100 |
| r2 | 2026-01-10 | 10 300 | 20 | 50 |
| r3 | 2026-01-25 | 10 700 | 30 | 100 |
| r4 | 2026-02-10 | 11 000 | 25 | null |
| r5 | 2026-02-20 | null | 10 | 100 |
| r6 | 2026-03-05 | 11 600 | 35 | 100 |
| r7 | 2026-03-05 | 11 600 | 5 | 100 |

Segments: r1→r3 = 700 km / 50 L (14.00 km/L, 7.1 L/100km); r3→r6 = 900 km / 70 L (r4 + r5 + r6; 12.857 km/L); r6→r7 km = 0 → discarded, chain restarts at r7. Year: 1600 km / 120 L → **13.333 km/L, 7.5 L/100km**, method fullToFull, sampleCount 2. P = January → 14.00 km/L. P = February: no segment ends there → naive: r3→r4 = 300 km / 25 L → **12.00 km/L**, method naive. Same data all-naive for the year: 1600 km / 110 L = 14.545 (r5's 10 L are missed: why full-to-full wins).

**F2 Naive only**, vehicle B, every tank_status null: 2026-01-05 5 000 km 30 L; 2026-02-05 5 450 km 30 L; 2026-03-05 5 900 km 33 L. P = 2026 → 900 km / 63 L = **14.286 km/L**, naive, 2 pairs. P = March → 450 / 33 = 13.636. P = January → Insufficient(`noConsumptionPair`).

**F3 Km across period edges**, P = 2026-01-01..2026-01-31.
Vehicle C: purchase 2025-06-01 at 8 000; service 2025-12-28 at 10 000 (€90); refuel 2026-01-05 at 10 800 (€60.00); service 2026-01-20 at 11 200 (€150.00); refuel 2026-01-28 at 11 500 (€55.00); refuel 2026-02-03 at 11 900.
- January: end = 11 500 (01-28), start = 10 000 (12-28) → **1 500 km**; kmPerMonth = 1500 × 30.4375 / 31 = 1 472.78.
- All time: start = purchase 8 000, end = 11 900 → 3 900 km.
- P = 2026-01-10..2026-01-15: no reading in P → Insufficient(`noReadingInPeriod`).
Vehicle D: purchase 2026-01-12 at 500; refuel 2026-01-30 at 900 (€30.00). January: no reading before P → start = purchase → **400 km**. Without the refuel → Insufficient(`singleReading`).
Vehicle E: one refuel 2026-01-15, €20.00, odometer null → km Insufficient(`noReadingInPeriod`).

**F4 Cost per km**, same data, January:
- C: fuel 115.00, services 150.00 (the 12-28 service is outside P) → fuelPerKm 115/1500 = **0.0767**, runningPerKm 265/1500 = **0.1767**.
- D: 30/400 = 0.075 both.
- Fleet (All vehicles): fuel (115 + 30) / 1900 = **0.0763**, running 295 / 1900 = **0.1553**, excludedVehicleCount 1 (E). §4.1 fleet fuel still counts E: 165.00.

## 7. Left to R.2 (visual design)
R.2 decides layout, order and grouping of sections, chart types and library (portable to every platform, built on `material_ui` or Material-free), colours per vehicle/series (vehicle `color` is available), how "–" + reason and "estimated" look, the period and vehicle pickers, whether a one-bucket chart (This month) is shown, and responsive behaviour per window class. Data each section exposes:

| § | Values | Per-vehicle rows | Series |
|---|---|---|---|
| 4.1 | fuel, services, total, counts | yes | – |
| 4.2 | – | per bucket, All vehicles | buckets × {fuel, services} |
| 4.3 | km, kmPerMonth, start/end readings | yes | – |
| 4.4 | fuelPerKm, runningPerKm, excludedVehicleCount | yes | – |
| 4.5 | kmPerL, lPer100km, method, sampleCount, unit | yes (no fleet value) | buckets → kmPerL? (single vehicle) |
| 4.6 | per fuel group: avg, min, max, count, unit | – | buckets × group → avg? |
| 4.7 | count, Σ quantity, avg quantity, avg €, avg days | yes | – |
| 4.8 | per type: total, count, share | – | – |
| 4.9 | per (vehicle, type): date, odometer, daysSince, kmSince | grouped | – |
| 4.10 | three records or null | – | – |
| 4.11 | overdue, dueSoon, total, next | – | – |

## 8. Decisions

| # | Decision |
|---|---|
| D-R1 | (b) Q1–Q4, Q6–Q9, Q11, Q12; Q13/Q14 out of v1 |
| D-R2 | (b) All vehicles (fleet + per-vehicle rows) or one vehicle |
| D-R3 | (b) Vehicle filter independent from Reminders |
| D-R4 | (c) Presets + custom range; default last 12 months (§2.2) |
| D-R5 | (b) Km from the last reading before P; costs by date (§3.3) |
| D-R6 | (b) Full-to-full on `tank_status == 100` (full after refuel), naive fallback (§4.5) |
| D-R7 | km/L primary, L/100km secondary (user override); no fleet consumption |
| D-R8 | (c) Fuel €/km and running €/km |
| D-R9 | (c) Readings = refuels + services + purchase |
| D-R10 | (b) Price per fuel type, volume-weighted, min/max, monthly trend — confirmed |
| D-R11 | (b) Deterministic ties, "–" + reason, €0 for empty totals — confirmed |
| D-R12 | (b) Compact reminders summary linking to Reminders |
| D-R13 | (b) Monthly ≤ 24 months, else yearly; spend gaps = 0, price/consumption gaps = none |
| D-R14 | (a) Kotlin precision (§3.5) — confirmed |

## 9. Implementation steps (build order)

- [x] Step R.1 This doc, approved by the user (2026-12-28).
- [x] Step R.2 Visual design per §7: prototype, pick the chart package (check it supports every platform and exposes no `package:flutter/material.dart` types), record the choice in the roadmap; extend `07-design-system.md` with the report components.
- [x] Step R.3a Domain models in `lib/domain/models/` (`ReportPeriod` sealed: presets + `CustomPeriod(from, to)`, `ReportFilter`, `OdometerReading`, section results, `InsufficientReason` enum, `ReportSection<T>` sealed: Ready/Empty/Insufficient). `ReportPeriod.resolve(today)` per §2.2. Tests: every preset for today = 2026-12-28, 2026-01-01, 2024-02-29; custom bounds inclusive.
- [x] Step R.3b Pure calculations in `lib/domain/reports/` (one file per concern: buckets, readings/km, spend, consumption, price, habits, services, reminders summary) and a `buildReport(ReportData, ReportFilter, today)` facade. Test-first with F1–F4 verbatim, plus: bucket span 24 vs 25 months, All time bucket range, ties per §3.2, orphan rows ignored, unit grouping guard. Move the due-soon rule into `lib/domain/reminder_progress.dart` and point `ReminderStatusChip` at it (its tests stay green).
- [x] Step R.3c Drift: unpaged ordered watch queries of §3.1 in the refuel and service DAOs (reuse the existing vehicle, type and reminder `watchAll`); `ReportsRepository` (interface + `_local`) exposing `Stream<ReportData>`, registered in `providersLocal()`. DAO tests: ordering incl. null odometer and same-day rows; stream re-emits after insert in any of the five tables.
- [x] Step R.4 `ReportsViewModel(repository, today: clock)`: state = filter + vehicles + Loading/Error/Ready(`Report`); `Command1` `setVehicle`, `setPeriod`; recompute on every snapshot or filter change (no requery); reset to All vehicles when the selected vehicle disappears; cancel the subscription in `dispose()`. Filters live for the session only (not persisted). Tests with a fake repository: initial Loading, default filter = All + last 12 months, filter changes recompute, error then retry, vehicle-deleted reset.
- [ ] Step R.5 Reports screen and widgets per R.2 under `lib/ui/reports/`, route builder creating the ViewModel; Reminders link navigates to the Reminders route. Widget tests with fakes: each section in Ready/Empty/Insufficient, "estimated" label for naive consumption, km/L before L/100km, € and `dd/MM/yyyy` formats in it and en; responsive layout per window class. Tick "Reports" in the roadmap parity checklist.

Skills per step: see `00-roadmap.md` phase R.
