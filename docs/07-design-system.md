# 07 - Design system

Status: **approved** (2026-12-28, roadmap Step 4.0). Step 4.3 implements it as `ThemeData` + `ThemeExtension`s in `lib/ui/core/themes/`; Steps 4.4–4.19 build components and screens on it.

Inputs: the approved brand kit in `brand/` (direction B "M-tornante", `brand/palette.md`, `brand/guidelines.md`), the behaviour spec in `docs/04-ui.md` (what each screen does; its §5 look is Kotlin's and not a target), the user decision that **Space Grotesk 500 is the main typeface**.

Prototype: [`docs/design/prototype/index.html`](design/prototype/index.html) (open it in a browser; offline, uses the tokens below as CSS custom properties; screenshots of every frame in light and dark in `docs/design/prototype/screens/`). If a browser blocks the local fonts on `file://`, serve the folder: `python3 -m http.server -d docs/design/prototype` and open `http://localhost:8000`; `?theme=dark` starts in dark.

Contents: 1 Principles · 2 Colour · 3 Typography · 4 Spacing, shape, elevation, motion · 5 Icons · 6 Components · 7 Navigation and adaptive layout · 8 Brand in the app · 9 Flutter implementation notes · 10 Decisions · 11 Reports (Step R.2, approved 2026-12-29)

---

## 1. Style direction

Brand adjectives (`brand/brief.md`): **affidabile, ordinato, personale, pratico, moderno**. The look is "warm paper logbook": cream paper, ink type, one amber accent, the road-hairpin M as signature. Material 3 structure, branded tokens.

| Principle | What it means in the UI | Adjective |
|---|---|---|
| **Paper and ink** | Light theme is cream paper (`#F1EEE8`) with ink text (`#1E2A30`); dark theme is ink with cream text. No blue "tech" palette, no pure white page background. | personale, moderno |
| **One accent, used for "go"** | Amber appears only where the user acts or is: the FAB, the selected navigation indicator, the snackbar action. Never as text on light surfaces (1.7:1). | pratico |
| **Numbers first** | Records are about km, € and dates: figures are tabular, right-aligned in rows, slightly heavier than labels; dates always `dd/MM/yyyy`, prices `€74,00`. | ordinato, affidabile |
| **Status is never colour alone** | OK / due soon / overdue use the status colours **plus** an icon and a text (e.g. `Scaduto di 210 km`). | affidabile |
| **Calm surfaces** | Flat, outlined cards (no drop shadows) with generous 16dp radii that echo the round terminals of the M. Shadows only on things that float (FAB, menus, dialogs, snackbars). | ordinato |
| **Vehicle colour is identity** | The user's vehicle colour (stored hex) is shown as an avatar/dot next to every record of that vehicle, nowhere else. | personale |

Not used: glassmorphism, gradients, glows (also forbidden around the mark by `brand/guidelines.md`), emoji, illustrations.

---

## 2. Colour

### 2.1 Approach

A **hand-tuned brand scheme**, not `ColorScheme.fromSeed`. Brand anchors are placed exactly on the roles where they carry identity (Ink = `primary` and `onSurface` in light, Cream = `surface` in light and `onSurface` in dark, Amber = `tertiaryContainer` in both); every other role comes from HCT tonal palettes generated from the brand hues (Material Color Utilities, `materialyoucolor` 2.x), so tones relate the way M3 expects:

| Palette | Source | HCT hue / chroma |
|---|---|---|
| Primary (P) | Ink `#1E2A30` | 229.0 / 11.2 |
| Secondary (S) | Ink, chroma × 0.6 | 229.0 / 6.7 |
| Tertiary (T) | Amber `#F2A93B` | 73.1 / 49.5 |
| Neutral (N) | Cream hue, chroma 4 (warm greys) | 119.1 / 4 |
| Error (E) | Brand error `#B3402F` | 28.2 / 61 |
| OK / Warning | Brand `#3E7C59` / `#E8A13A` | 160.1 / 40, 72.1 / 50 |

Why not `fromSeed(#F2A93B)`: an amber seed makes `primary` a brown (tone 40 `#835400`) and surfaces yellowish; the brand's primary is Ink and its paper is Cream. `#F2A93B` stays the seed only for policy B/C below (dynamic colour fallback is then still this hand-tuned scheme, not a seed scheme).

### 2.2 `ColorScheme` — light

| Role | Hex | Note |
|---|---|---|
| primary | `#1E2A30` | **Ink** (brand) |
| onPrimary | `#FFFFFF` | |
| primaryContainer | `#D7E4EC` | P90 |
| onPrimaryContainer | `#111D23` | P10 |
| primaryFixed / primaryFixedDim | `#D7E4EC` / `#BBC8D0` | P90 / P80 |
| onPrimaryFixed / onPrimaryFixedVariant | `#111D23` / `#3C494F` | P10 / P30 |
| secondary | `#595F63` | S40 |
| onSecondary | `#FFFFFF` | |
| secondaryContainer | `#DEE3E7` | S90 — selected chips, segmented button, tonal buttons |
| onSecondaryContainer | `#171C20` | S10 |
| secondaryFixed / secondaryFixedDim | `#DEE3E7` / `#C2C7CB` | |
| onSecondaryFixed / onSecondaryFixedVariant | `#171C20` / `#42484B` | |
| tertiary | `#835400` | T40 — amber family usable as text (5.6:1) |
| onTertiary | `#FFFFFF` | |
| tertiaryContainer | `#F2A93B` | **Amber** (brand) — FAB, nav indicator |
| onTertiaryContainer | `#1E2A30` | Ink on amber 7.4:1 (brand pair) |
| tertiaryFixed / tertiaryFixedDim | `#FFDDB5` / `#FFB956` | T90 / T80 |
| onTertiaryFixed / onTertiaryFixedVariant | `#2A1800` / `#633F00` | |
| error | `#AB3A29` | brand "errore/scaduto" `#B3402F` one step darker (Step 4.18): the brand value is 4.39:1 on dialogs and menus (`surfaceContainerHigh`) |
| onError | `#FFFFFF` | |
| errorContainer | `#FFDAD4` | E90 |
| onErrorContainer | `#731308` | E24 |
| surface | `#F1EEE8` | **Cream** (brand) — page background |
| onSurface | `#1E2A30` | Ink |
| onSurfaceVariant | `#4D575C` | secondary text, icons |
| surfaceDim | `#D9D6CE` | |
| surfaceBright | `#F8F6F1` | |
| surfaceContainerLowest | `#FFFFFF` | |
| surfaceContainerLow | `#FAF8F4` | **cards**, text-field fill on cards |
| surfaceContainer | `#EBE8E1` | navigation bar, app bar scrolled-under, stat strips |
| surfaceContainerHigh | `#E5E2DA` | dialogs, menus |
| surfaceContainerHighest | `#DFDCD4` | progress/gauge track, switch track |
| outline | `#737B80` | text-field borders, ColorDot ring (3.7:1 on surface) |
| outlineVariant | `#D6D2C8` | card borders, dividers (decorative) |
| inverseSurface | `#1E2A30` | snackbar = Ink |
| onInverseSurface | `#F1EEE8` | Cream |
| inversePrimary | `#F2A93B` | snackbar action = Amber on Ink |
| shadow / scrim | `#000000` | |
| surfaceTint | `#00000000` | transparent: tone comes from the container roles, no tint overlay |

Note on ordering: `surface` (cream) is darker than `surfaceContainerLow/Lowest` on purpose: cards are paper lighter than the desk. The container roles stay monotonic among themselves (Lowest → Highest gets darker), which is what M3 components rely on.

### 2.3 `ColorScheme` — dark

| Role | Hex | Note |
|---|---|---|
| primary | `#BBC8D0` | P80 |
| onPrimary | `#263238` | P20 |
| primaryContainer | `#3C494F` | P30 |
| onPrimaryContainer | `#D7E4EC` | P90 |
| primaryFixed… | same as light | fixed roles do not change with brightness |
| secondary | `#C2C7CB` | S80 |
| onSecondary | `#2B3135` | S20 |
| secondaryContainer | `#42484B` | S30 |
| onSecondaryContainer | `#DEE3E7` | S90 |
| tertiary | `#FFB956` | T80 |
| onTertiary | `#452B00` | T20 |
| tertiaryContainer | `#F2A93B` | **Amber** (brand), same as light |
| onTertiaryContainer | `#1E2A30` | Ink |
| error | `#FFB4A7` | E80 |
| onError | `#660802` | E20 |
| errorContainer | `#862114` | E30 |
| onErrorContainer | `#FFDAD4` | E90 |
| surface | `#0F1A1F` | deep ink — page background |
| onSurface | `#F1EEE8` | **Cream** (brand) |
| onSurfaceVariant | `#C2C7CB` | |
| surfaceDim | `#0F1A1F` | |
| surfaceBright | `#333F45` | |
| surfaceContainerLowest | `#09151B` | |
| surfaceContainerLow | `#172328` | **cards** |
| surfaceContainer | `#1E2A30` | **Ink** (brand) — navigation bar, scrolled app bar |
| surfaceContainerHigh | `#263238` | dialogs, menus |
| surfaceContainerHighest | `#2F3B41` | tracks |
| outline | `#8C9195` | |
| outlineVariant | `#3A464C` | card borders, dividers |
| inverseSurface | `#F1EEE8` | snackbar = Cream |
| onInverseSurface | `#1E2A30` | |
| inversePrimary | `#835400` | snackbar action on cream (5.6:1) |
| shadow / scrim | `#000000` | |
| surfaceTint | `#00000000` | |

### 2.4 Contrast (WCAG 2.x, computed)

Text pairs need ≥ 4.5:1 (body) / 3:1 (≥ 18.66px bold-ish or 24px); meaningful graphics and control borders ≥ 3:1.

| Pair (light) | Ratio | | Pair (dark) | Ratio |
|---|---|---|---|---|
| onSurface on surface | 12.69 | | onSurface on surface | 15.27 |
| onSurface on card (surfaceContainerLow) | 13.85 | | onSurface on card | 13.87 |
| onSurfaceVariant on surface | 6.40 | | onSurfaceVariant on surface | 10.38 |
| onSurfaceVariant on card | 6.99 | | onSurfaceVariant on card | 9.43 |
| onSurfaceVariant on surfaceContainerHighest | 5.41 | | onSurfaceVariant on surfaceContainerHighest | 6.76 |
| onPrimary on primary | 14.69 | | onPrimary on primary | 7.70 |
| onPrimaryContainer on primaryContainer | 13.24 | | onPrimaryContainer on primaryContainer | 7.17 |
| onSecondaryContainer on secondaryContainer | 13.28 | | onSecondaryContainer on secondaryContainer | 7.19 |
| tertiary on card | 6.12 | | tertiary on card | 9.43 |
| onTertiaryContainer (Ink) on Amber | 7.36 | | same | 7.36 |
| error on surface / on card | 5.38 / 5.88 | | error on surface / on card | 10.39 / 9.44 |
| error on dialog / menu (surfaceContainerHigh) | 4.82 | | error on surfaceContainerHigh | 7.73 |
| onError on error | 6.23 | | onError on error | 7.71 |
| onErrorContainer on errorContainer | 8.89 | | onErrorContainer on errorContainer | 7.24 |
| onInverseSurface on inverseSurface (snackbar) | 12.69 | | same | 12.69 |
| inversePrimary (snackbar action) on inverseSurface | 7.36 | | inversePrimary on inverseSurface | 5.61 |
| outline on surface (field border, graphic) | 3.72 | | outline on surface | 5.56 |
| primary fill on track (gauge, progress) | 10.72 | | primary fill on track | 6.74 |

Deliberately below 3:1 and therefore **decorative only**: `outlineVariant` (card borders, dividers: 1.5:1) and the amber nav indicator on the nav bar (1.6:1; the selected destination is also shown by the filled icon glyph and the label colour, as in stock M3). Amber `#F2A93B` on cream is 1.7:1: never text, never a meaningful thin graphic on light surfaces (`brand/palette.md`).

### 2.5 Status colours — `StatusColors` ThemeExtension

`error` comes from the `ColorScheme`; OK and warning live in a `ThemeExtension<StatusColors>` (with `lerp` for theme animation):

| Field | Light | Dark | Use |
|---|---|---|---|
| ok | `#1B6B45` | `#8AD7A8` | icon/text "in regola", ping OK, step success (light 5.60 on surface, 6.12 on card; dark 9.46 on card) |
| onOk | `#FFFFFF` | `#00391F` | |
| okContainer | `#CFEBD8` | `#005231` | OK chip background |
| onOkContainer | `#0C3A22` | `#A5F3C2` | (10.05 / 7.20) |
| warning | `#845400` | `#FFB959` | text/icon/progress fill for "in scadenza" (light 6.09 on card, 4.72 as fill on track; dark 9.43) |
| onWarning | `#FFFFFF` | `#462A00` | |
| warningContainer | `#FFDDB6` | `#643F00` | warning chip background |
| onWarningContainer | `#2A1800` | `#FFDDB6` | (13.24 / 7.22) |

The brand hexes `#3E7C59` (OK) and `#E8A13A` (warning) fail 4.5:1 as text on cream (4.29 and 1.9), so the light theme uses darker tones of the same hues for text and fills; the brand hexes themselves remain for marketing/graphics on dark (warning `#E8A13A` on the dark track is 5.26:1). Every status display pairs colour with an icon (`check_circle`, `schedule`, `error`) and a text.

### 2.6 Vehicle colours (user data)

- Stored values stay exactly as today: `#RRGGBB` strings, predefined list in this order: `#FFFFFF` Bianco, `#FF0000` Rosso, `#0000FF` Blu, `#008000` Verde, `#FFFF00` Giallo, `#A52A2A` Marrone, `#FFA500` Arancione, `#FFC0CB` Rosa, `#800080` Viola. Default = first. Unknown/malformed stored values → fallback `#4CAF50` (`04` §2, §4). No new colours are added in v1 (adding is safe for compatibility, but it is a feature change: see open question 9).
- These saturated colours are **not** re-tinted to the theme: they identify the user's real vehicle. They are only drawn as (a) the vehicle avatar (40dp circle, vehicle colour fill, `directions_car` glyph in black/white by luminance > 0.5, `04` §4 rule) and (b) the 12dp ColorDot in filters and record rows.
- Every avatar/dot has a 1dp ring in `onSurface` at 16% opacity so white and yellow vehicles stay visible on cream and on dark; selected swatches in the picker get a 2dp `primary` ring with 2dp gap.

### 2.7 Dynamic colour policy (user decision)

| Option | What it does | Pros | Cons |
|---|---|---|---|
| **A. Brand palette always** | The scheme in 2.2/2.3 on every platform; `dynamic_color` not used. | Same identity everywhere (Android, iOS, web, desktop, store screenshots); status colours and vehicle dots tuned against known surfaces; deterministic golden/widget tests; one fewer dependency. | Ignores the Android 12+ wallpaper colours the Kotlin app used (stock M3 dynamic colour was its only scheme). |
| **B. Dynamic on Android 12+ (and desktop accent), brand elsewhere** | `DynamicColorBuilder`: if the OS gives a scheme use it, else the brand scheme. Status colours are harmonised to the dynamic primary (`Color.harmonizeWith`). | Kotlin parity; feels native on Pixel/Samsung. | The app looks different on every phone; amber accent, cream paper and the brand link to the icon are lost on most Android devices (the first target); every screen needs checking against arbitrary palettes. |
| **C. User toggle, default brand** | Settings → Tema gets a switch "Colori di sistema" (Android 12+ / desktop only; hidden where no dynamic scheme exists). Off = A, on = B. | Brand by default, choice for users who like Material You. | New setting key in `shared_preferences`, two new ARB strings, an extra test matrix; a small feature addition beyond Kotlin. |

**Recommendation: A for v1.** The brand work is the reason for the redesign; Android is the first and main platform, so B would hide it exactly where most users are. C is cheap to add later (the `ThemeData` builder takes a `ColorScheme`, so a dynamic scheme plugs in without touching components) if users ask for it. If A is chosen, `dynamic_color` (added in Step 0.2) can be removed in Step 4.3.

Theme mode is unchanged: System / Chiaro / Scuro from Settings (`ThemeMode`).

---

## 3. Typography

### 3.1 Typeface

- **Space Grotesk** (Florian Karsten, SIL OFL 1.1), the brand wordmark face. **Weight 500 (Medium) is the base weight of the whole type scale.**
- **Bundled as an asset, never fetched at runtime** (offline-first, identical on every platform, no network call on first launch; `google_fonts` must not be used). Source: `brand/tools/fonts/SpaceGrotesk-var.ttf` (variable, `wght` 300–700, v2.000).
- Ship **static instances** generated from that file with `fonttools varLib.instancer` (`wght=500` → `SpaceGrotesk-Medium.ttf`, `wght=600` → `SpaceGrotesk-SemiBold.ttf`), declared in `pubspec.yaml` as family `SpaceGrotesk` with `weight: 500` / `weight: 600`, under `assets/fonts/`. Reason: with a single variable file, `FontWeight` is not reliably mapped to the `wght` axis on every Flutter backend (needs `fontVariations` on each style); static instances behave the same on Android, iOS, desktop and web (CanvasKit/Skwasm). The variable file's default instance is Light 300, so declaring it alone would render 300 wherever the mapping fails. Add the OFL text to `LicenseRegistry` (shown in `showLicensePage`).
- Coverage checked: Latin incl. `à è é ì ò ù`, `€`, `·`, `—`, `…`. Fallback for anything else: the platform font (no extra family).
- `ThemeData(fontFamily: 'SpaceGrotesk')` + the explicit `TextTheme` below (all styles set `fontFamily`, `fontWeight`, `fontSize`, `height`, `letterSpacing`).

### 3.2 Type scale (M3 roles)

`height` = line height / size. Letter-spacing is in logical px (Flutter `letterSpacing`). Space Grotesk is wide with a modest x-height (486/1000 vs Roboto's ~528), so body tracking is tighter than Roboto's M3 defaults and the smallest body role is 13 instead of 12.

| Role | Size | Line | Weight | Tracking | Used for |
|---|---|---|---|---|---|
| displayLarge | 57 | 64 | 500 | -0.5 | not used in v1 |
| displayMedium | 45 | 52 | 500 | -0.25 | not used in v1 |
| displaySmall | 36 | 44 | 500 | 0 | Reports hero figure (phase R) |
| headlineLarge | 32 | 40 | 500 | 0 | large app bar title (expanded) |
| headlineMedium | 28 | 36 | 500 | 0 | large app bar title (compact, tab roots) |
| headlineSmall | 24 | 32 | 500 | 0 | dialog titles, empty-state title |
| titleLarge | 22 | 28 | 500 | 0 | small app bar title, full-screen dialog title |
| titleMedium | 16 | 24 | 500 | 0.1 | card/row titles (vehicle name, service type) |
| titleSmall | 14 | 20 | 500 | 0.1 | section titles (Settings), list group headers |
| bodyLarge | 16 | 24 | 500 | 0.1 | text-field input, ToggleRow label, empty-state message |
| bodyMedium | 14 | 20 | 500 | 0.15 | dialog body, notes |
| bodySmall | 13 | 18 | 500 | 0.2 | row subtitles (date · km), helper/error text |
| labelLarge | 14 | 20 | 500 | 0.1 | buttons, tabs, chips, snackbar action |
| labelMedium | 12 | 16 | 500 | 0.4 | stat labels, plate tag, "Ogni … km" |
| labelSmall | 11 | 16 | 500 | 0.5 | badges (count on Promemoria) |
| *navigation label* | 11 | 16 | 500 | 0 | `NavigationBar`/`NavigationRail` labels (`labelSmall` with tracking 0, see §7) |

**Second weight, 600 (SemiBold), only for key figures**: the amount at the end of a record row (`€58,02`), the vehicle stat values (`48.210 km`, `23`), the reminder distance (`Mancano 1.460 km`). Justification: in a dense row everything is already 500 and size steps would break the row rhythm; a small weight step makes the figure the scan target without a new colour. Implemented as `titleMedium.copyWith(fontWeight: FontWeight.w600)` through a `AppTextStyles` helper / `ThemeExtension`, not as an extra M3 role. No 300/400/700 in the app (the wordmark is an outlined asset, independent of the font).

### 3.3 Numbers, dates, prices

- **Tabular figures** (`FontFeature.tabularFigures()`, OpenType `tnum`, present in the font) on every number that is compared or aligned: amounts, unit prices, litres, km, percentages, dates, stat values, version footer. Space Grotesk's default figures are proportional (`1` is 404 units wide, `0` 638), so without `tnum` columns of prices jitter. Apply via the figure styles (`AppTextStyles.figure*`), not globally (proportional figures read better inside sentences such as error messages).
- Formats come from `lib/domain/formatters.dart`: dates `dd/MM/yyyy`, money `€74,00` (symbol glued in front, locale decimal separator), unit price `€1,850`. km values: see open question 11 (thousands separator `48.210 km` is assumed in the prototype).
- Amounts in rows are right-aligned (`TextAlign.end`), so commas line up with `tnum`.

---

## 4. Spacing, shape, elevation, motion

All tokens live in `lib/ui/core/themes/` as `abstract final class` constants (e.g. `AppSpacing`, `AppRadius`, `AppMotion`); no literals in widgets. These replace Kotlin's `Defaults` (`04` §5.3).

### 4.1 Spacing (4dp grid)

| Token | dp | Use |
|---|---|---|
| `xxs` | 2 | icon ↔ badge, gauge internal |
| `xs` | 4 | gauge segment gap, label ↔ value inside a stat |
| `sm` | 8 | chip gap, icon ↔ text, button-row gap |
| `md` | 12 | gap between cards in a list, avatar ↔ text |
| `lg` | 16 | card padding, screen horizontal margin (compact) |
| `xl` | 24 | screen margin (medium+), section gap in Settings, dialog padding |
| `xxl` | 32 | empty-state blocks, pane gutter (expanded) |
| `fabClearance` | 96 | list bottom padding so the last card clears the FAB (56 + 16 + 24) |

Touch targets ≥ 48×48dp everywhere (icon buttons, swatches, icon-grid cells, chips via `materialTapTargetSize.padded`).

### 4.2 Shape (radius)

Generous and round, echoing the M's round terminals.

| Token | dp | Applied to |
|---|---|---|
| `xs` | 4 | gauge segments, progress bar ends |
| `sm` | 8 | chips, plate tag, icon-grid cells, small badges |
| `md` | 12 | text fields, snackbar, stat strip inside a card, menus |
| `lg` | 16 | cards, FAB, list-item tiles, type-icon tile (12 for 40dp tile) |
| `xl` | 28 | dialogs, bottom sheets, full-screen dialog on medium+ |
| `full` | stadium | buttons, segmented buttons, nav indicator, avatars |

### 4.3 Elevation

Flat by default; tone separates layers (M3 tonal surfaces), shadows only for floating elements. `surfaceTint` is transparent.

| Level | Shadow | Elements |
|---|---|---|
| 0 | none | page, cards (outlined, `outlineVariant` 1dp), app bar at rest, navigation bar/rail |
| 1 | M3 level 1 | dragged/pressed card (rare) |
| 2 | M3 level 2 | menus, dropdown overlays |
| 3 | M3 level 3 | FAB, dialogs, snackbars |

App bar when content scrolls under it: colour changes to `surfaceContainer`, no shadow (`scrolledUnderElevation: 0` + colour via `notificationPredicate`/`WidgetStateColor`, so it is the same on all platforms).

### 4.4 Motion

M3 tokens; `MediaQuery.disableAnimationsOf(context)` (reduce motion) shortens all to 0 except progress indicators.

| Token | Duration | Easing | Use |
|---|---|---|---|
| `short` | 100ms | standard `(0.2, 0, 0, 1)` | ripple-adjacent state changes, switch, checkbox |
| `medium` | 250ms | emphasized decelerate `(0.05, 0.7, 0.1, 1)` | enter: dialogs, menus, snackbar, chip select |
| `mediumExit` | 200ms | emphasized accelerate `(0.3, 0, 0.8, 0.15)` | exit (exits faster than enters) |
| `long` | 400ms | emphasized `(0.2, 0, 0, 1)` | route push (sub-screens), full-screen dialog, list ↔ pane transitions |
| `gauge` | 300ms | standard | tank gauge / reminder progress fill changes |

Page transitions: tab switches are instant cross-fades (`indexedStack`, 150ms fade), sub-screens use the platform default (`PredictiveBackPageTransitionsBuilder` on Android, Cupertino on iOS/macOS, fade-through on web/desktop).

---

## 5. Icons

**Material Symbols Rounded** via the `material_symbols_icons` package (the `Symbols.<key>_rounded` constants, e.g. `Symbols.local_gas_station_rounded`), weight 400, grade 0, optical size 24, fill 0; **fill 1 for selected navigation destinations and status icons** (`Icon(fill: 1)`).

Why:
- **All 62 stored service-type keys exist** in Material Symbols with the same snake_case names (verified against `material_symbols_icons` 4.2960.0, every key has a `_rounded` constant), so the DB key → icon map stays 1:1 and backups remain compatible. Note: `docs/00`/`04` say 65 keys, but Kotlin's `IconRegistry.kt` holds **62 unique keys**; Step 4.5 should test 62 (see open question 10).
- Rounded terminals match the M-tornante and Space Grotesk; the variable `FILL`/`wght` axes give a proper selected state without a second icon set.
- Portable: it is an icon font + `IconData` constants, works on Android, iOS, web, desktop; release builds tree-shake the font to the glyphs referenced (keep the registry a `const` map of constants, never build `IconData` from a code point at runtime).
- `material_ui`-compatible: the package depends only on the Flutter SDK and does not import `package:flutter/material.dart` (checked in the 4.2960.0 archive); it exposes plain `IconData`, rendered by `material_ui`'s `Icon`.
- Fallback if the dependency is refused: the `Icons.*_rounded` constants of `material_ui` (legacy Material Icons, also 1:1 for all keys per `04` §0); same names, no variable fill.

Fixed app icons (replacing Kotlin's MDI drawables, so no `flutter_svg` is needed for icons):

| Use | Symbol |
|---|---|
| Tab Veicoli / vehicle avatar | `directions_car` |
| Tab Rifornimenti | `local_gas_station` |
| Tab Manutenzioni | `car_repair` |
| Tab Report | `monitoring` |
| Tab Impostazioni | `settings` |
| Tipologie (service types) | `category` |
| Promemoria (reminders) | `event_repeat` |
| Add / edit / delete / more | `add`, `edit`, `delete`, `more_vert` |
| Date field | `calendar_month` |
| Place / notes | `place`, `sticky_note_2` |
| Status OK / due soon / overdue / error | `check_circle`, `schedule`, `error`, `error` |
| Backup / restore / test connection / reload | `backup`, `restore`, `cloud_done`, `refresh` |

Sizes: 24dp default; 20dp inside buttons and dense rows; 18dp in chips; 40dp in the empty-state circle (96dp).

---

## 6. Component patterns

Each pattern names the `material_ui` widget and the tokens; Step 4.6 turns the custom ones into shared widgets with tests and previews.

### 6.1 Top app bar
- Tab roots (Veicoli, Rifornimenti, Manutenzioni, Report, Impostazioni): `SliverAppBar.medium` (title `headlineMedium` collapsing to `titleLarge`), background `surface`, scrolled-under `surfaceContainer`. Title with heading semantics. The Settings title keeps the hidden 5-tap seed gesture (`04` §2.7).
- Sub-screens (Tipologie, Promemoria): `SliverAppBar` small, back button (`cdBack` tooltip), title `titleLarge`.
- No actions in app bars on compact except where a screen needs one (reload in Settings stays inside the Backup card).

### 6.2 Record cards (vehicles, refuels, services, service types, reminders)
- `Card` (theme: `surfaceContainerLow`, radius 16, 1dp `outlineVariant`, elevation 0, margin 0), padding 16, list gap 12, list margin 16 (compact) / 24 (medium+).
- **Whole card is tappable = edit** (`InkWell` with ripple, `Semantics(button, label: <cdEdit…>)`), plus a trailing `IconButton(more_vert)` opening a `MenuAnchor` with **Modifica** / **Elimina** (Elimina in `error` colour, always followed by the delete confirm dialog). This replaces Kotlin's two always-visible tonal buttons per card (same actions, half the visual noise; see open question 3).
- Row anatomy: leading 40dp (vehicle avatar or type-icon tile) · title `titleMedium` + subtitle `bodySmall onSurfaceVariant` (`21/12/2026 · 48.210 km`) · trailing key figure (600, `tnum`, end-aligned) with a secondary figure under it (`32,40 L`).
- **Vehicle card**: avatar in vehicle colour; title `Fiat Panda`; subtitle line = plate tag (outlined, radius 8, `labelMedium`, letter-spacing 1) · year · fuel type; a stat strip (`surfaceContainer`, radius 12) with three stats: Corrente `48.210 km` (or `—`), Rifornimenti `23`, Manutenzioni `6` (value 600 `tnum`, label `labelMedium onSurfaceVariant`).
- **Refuel card**: vehicle avatar, vehicle short label, `date · km`, trailing total `€58,02` + litres; optional place line (`place` icon 16); tank gauge row when `tankStatus != null`.
- **Service card**: type-icon tile (40dp, radius 12, `secondaryContainer` / `onSecondaryContainer`), type label, ColorDot + vehicle short label under it; trailing amount with the date under it; then a `speed` line with the km, the first line of notes (`sticky_note_2`, 1 line, ellipsis) and the place (`place`) when present. (Vehicle and date on one line truncated the date at 390dp in the prototype.)
- **Service type**: compact tile (`ListTile`-height 56): icon tile, name, more menu.
- Missing vehicle fallback (`04` §2): avatar `#4CAF50`, label = raw id.

### 6.3 Tank fill indicator (`TankGauge`)
- Keeps the 4-segment model of `lib/domain/tank_gauge.dart` (`segmentFill`). Height 8, segment radius 4, gap 4, track `surfaceContainerHighest`, fill `primary` (Ink in light, `#BBC8D0` dark: fill/track 10.7:1 and 6.7:1). Leading `local_gas_station` 16dp + trailing `75%` (`labelMedium`, `tnum`), so the level is never read from colour/length alone. Semantics: `cdTankStatus` "Livello serbatoio: 75%" + value.
- Amber is deliberately not the fill (1.6:1 on the light track).
- In the refuel form: `SwitchListTile` "Livello serbatoio" → when on, a `Slider` (0–100, divisions 20 → steps of 5; Kotlin used continuous, see open question 12) with the gauge preview under it.

### 6.4 Reminder progress and overdue
- Reminder card: type-icon tile, type label with the status chip at the end of the same line, `ColorDot` + vehicle label with plate under it; `LinearProgressIndicator` (2024 M3 style `year2023: false`, height 6, radius 3) with `progress` from `lib/domain/reminder_progress.dart`; under it, left `Mancano 1.460 km` / `Scaduto di 210 km` (600, `tnum`), right `Ogni 15.000 km`; then `Ultima manutenzione: 10/03/2026` (`bodySmall`).
- States: **OK** → fill `primary`, distance text `StatusColors.ok`; **in scadenza** (proposal, open question 5: progress ≥ 0.9) → fill and text `StatusColors.warning` + chip `schedule` "In scadenza" on `warningContainer` (new string, only if approved); **overdue** → fill and text `error`, chip `error` icon + `Scaduto` on `errorContainer`/`onErrorContainer` (`reminderOverdueBadge`), card border `error` at 1dp. Overdue reminders sort first is a domain decision (not changed here).
- Lists with at least one overdue reminder show a banner on top (`MaterialBanner`-like card in `errorContainer`, icon `error`, text `reminderOverdueAlertBanner` "Uno o più promemoria richiedono intervento").

### 6.5 FAB and primary actions
- One FAB per list screen: `FloatingActionButton` (56dp, radius 16, `tertiaryContainer` Amber / `onTertiaryContainer` Ink, elevation 3), icon `add`, tooltip = the `actionAdd…` string. On medium+ the FAB moves into the navigation rail header (`NavigationRail.leading`), not floating over content.
- The FAB is hidden while the list is empty; the empty state carries the action instead (6.7), so the same action is never shown twice.
- Buttons: `FilledButton` (Ink) for the one primary action of a section (Esegui backup, Salva), `FilledButton.tonal` for secondary actions (Testa connessione), `OutlinedButton` for the counter action (Ripristina dati), `TextButton` in dialogs. Height 48 on compact (`minimumSize`), stadium shape.

### 6.6 Forms: full-screen on compact, dialog on wider
- Entity forms (vehicle, refuel, service, service type, reminder): on **compact (< 600dp)** a full-screen dialog (`Dialog.fullscreen`): app bar with `close` (Annulla), title `Aggiungi rifornimento` / `Modifica rifornimento`, trailing `TextButton` `Aggiungi` / `Salva`; fields in a scrollable column, padding 16, gap 16; keyboard-aware. On **≥ 600dp** a `Dialog` (radius 28, max width 560, max height 90%) with title, scrollable body, actions `Annulla` / `Aggiungi|Salva`. One form widget, two wrappers chosen by `MediaQuery.sizeOf`.
- Rationale: the refuel and vehicle forms have 8–9 fields plus keyboard; an `AlertDialog` on a phone leaves ~40% of the height usable. Validation behaviour, defaults, auto-calc and close semantics stay exactly as `04` §3.
- Text fields: `OutlineInputBorder` radius 12, `outline` border, 2dp `primary` when focused, `error` when invalid, label always visible (floating), supporting/error text `bodySmall`. Decimal fields: `TextInputType.numberWithOptions(decimal: true)`, end-aligned `tnum` input, suffix `€`, `L`, `km`. Date: read-only field + `calendar_month` icon button → `showDatePicker`.
- Dropdowns: `DropdownMenu` full width (`expandedInsets: EdgeInsets.zero`), vehicle entries with a leading 12dp ColorDot, service-type entries with the type icon.
- Colour picker: horizontal row of 9 swatches (36dp in 48dp targets), selected = check + `primary` ring; radio semantics with the colour names.
- Icon picker: search field + 5-column grid of 48dp cells (radius 8), selected = `secondaryContainer` fill + 2dp `primary` border.

### 6.7 Empty, loading, error states
- **Empty**: centred column, max width 320: 96dp circle in `secondaryContainer` with the feature icon 40dp (`onSecondaryContainer`); message `titleMedium` (e.g. "Nessun rifornimento aggiunto"); a `FilledButton.tonal.icon(add)` with the add label ("Aggiungi rifornimento"). **First run (no vehicles)**: the brand symbol (M-tornante, 88dp, ink on cream / cream on dark, `brand/guidelines.md` approved pairs) replaces the circle and the button is a `FilledButton` "Aggiungi veicolo".
- Filter-induced empty (a vehicle filter with no records): same layout, no button, message from the list's empty string.
- **Loading**: local DB streams are near-instant: show nothing for 300ms, then a centred `CircularProgressIndicator` (no skeletons). Paging footer: 32dp indicator row.
- **Error**: centred `error` icon (onSurfaceVariant) + the list's `…LoadingError` text in `bodyLarge onSurfaceVariant`.

### 6.8 Filter by vehicle
- Horizontal, scrollable row of `FilterChip`s under the app bar (padding 16, gap 8): **Tutti i veicoli** + one chip per vehicle (12dp ColorDot + short label; plate appended only when two vehicles share brand and model). Single selection, selected = `secondaryContainer` + check. Keeps the "all / one vehicle" semantics of the Kotlin dropdown with one tap instead of two (open question 4). Fallback when there are more than ~6 vehicles: the row still scrolls; on medium+ it wraps.
- Refuels, Services and Reminders keep independent filters (Reminders filter shared with Reports, `04` §1.4).

### 6.9 Dialogs
- Confirm (delete, restore, seed): `AlertDialog`, radius 28, `surfaceContainerHigh`, title `headlineSmall`, message `bodyMedium onSurfaceVariant`, actions `TextButton` Annulla + destructive confirm as `TextButton` in `error` colour (Elimina / Reimposta) or `FilledButton` for restore ("Ripristina dati"), icon on top (`delete` / `restore` / `warning`) in `error`.
- Step progress (backup/restore): non-dismissible `AlertDialog`, rows of `StatusStepRow` (20dp: spinner / `check_circle` ok / `error` error + label + detail), single `OK` enabled when finished.

### 6.10 Snackbars
- Floating, radius 12, margin 16, above the navigation bar and above the FAB (Scaffold default for floating snackbars; each shell branch has its own `ScaffoldMessenger`, so the snackbar stays in the screen's Scaffold), `inverseSurface` (Ink in light, Cream in dark), text `bodyMedium`, action `labelLarge` in `inversePrimary` (Amber in light). 4s, one at a time. Used for the one-shot domain errors (`errorVehicleHasRefuels`, `errorVehicleDuplicatePlate`, …) and backup results.

### 6.11 Settings
- Sections with a `titleSmall` section title (8dp inset): **Lingua** (`DropdownMenu` Italiano/English, `language` icon) and **Tema** (`SegmentedButton` Sistema/Chiaro/Scuro with `contrast`/`light_mode`/`dark_mode` icons, full width) sit directly on the page (a card around a single control only doubled the borders); **Backup** is one card (URL field with `link` icon and clear button, API key field obscured with `key` icon, `FilledButton.tonal` "Testa connessione" + status row; "Dati remoti" header with reload `IconButton`; 5 outlined stat tiles in a grid of min 84dp columns (3 + 2 on a phone, 5 in a row when wide; icon, value 600 `tnum`, label `labelMedium` with the real ARB labels); `FilledButton` "Esegui backup" + `OutlinedButton` "Ripristina dati"). Footer: horizontal lockup (24dp high) + "Versione 1.0.0 (schema 6)" `bodySmall tnum`.

---

## 7. Navigation look and adaptive layout

Breakpoints = M3 window size classes, measured on the **window** (`MediaQuery.sizeOf(context).width`), never on device type or orientation.

| Class | Width | Navigation | Content |
|---|---|---|---|
| Compact | < 600 | `NavigationBar` (height 72, `surfaceContainer`, amber indicator, labels always) | single column, margin 16, full-screen forms, FAB bottom-right |
| Medium | 600–839 | `NavigationRail` (80dp, labels `all`, `surface` background, brand symbol 32dp + FAB as `leading`) | single column, max content width 640 centred, margin 24, dialog forms |
| Expanded | 840–1199 | `NavigationRail` as above | Vehicles: grid (`SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 420)`); Refuels/Services: list max 720 + **supporting pane** 360dp (Services: the reminders summary, overdue first, with "Promemoria" and "Tipologie" links; Refuels: none in v1); Settings: two columns (Lingua+Tema | Backup) |
| Large / extra-large | ≥ 1200 | `NavigationRail(extended: true)` (256dp, icon + label in a row, lockup instead of symbol) | as expanded, gutters 32, list max 840 |

- Navigation destinations (order = `04` §1.1): Veicoli `directions_car`, Rifornimenti `local_gas_station`, Manutenzioni `car_repair`, Report `monitoring`, Impostazioni `settings`; unselected glyph fill 0 `onSurfaceVariant`, selected fill 1 `onTertiaryContainer` on the amber indicator, label 11/16 tracking 0 (selected label `onSurface`), one line, ellipsis. Measured in Space Grotesk 500: "Manutenzioni" is 78.8px at 12px (does not fit the 78dp slot of a 390dp phone, it truncated in the prototype) and 72.3px at 11px, "Impostazioni" 67.9px, "Rifornimenti" 65.3px at 11px. So 11px fits phones ≥ 362dp wide; on 360dp phones and at text scale > 1.0 the longest labels ellipsize (see open question 14).
- Sub-screens (Tipologie, Promemoria) are child routes of the Manutenzioni branch, shown inside the shell (bar/rail stays). Entry point on compact: a row of two `FilledButton.tonal.icon` under the filter (`category` Tipologie, `event_repeat` Promemoria with a `Badge` showing the overdue count).
- Implemented by an `AdaptiveShell` around `StatefulNavigationShell` (`LayoutBuilder`/`MediaQuery`), the content panes with `ConstrainedBox` + `Center`, grids with `SliverGridDelegateWithMaxCrossAxisExtent`. Orientation is never locked.
- Edge-to-edge on Android/iOS: transparent system bars, icon brightness from the app theme (`SystemUiOverlayStyle`), lists put the bottom inset into their padding.
- Desktop/web: hover states from the theme (`hoverColor` = M3 8% state layer), pointer cursors on cards, keyboard focus rings visible (`focusColor` 12% + 2dp `primary` outline on cards), `Esc` closes dialogs.

---

## 8. Where the brand appears in the app

| Place | Asset | Rule |
|---|---|---|
| Launcher / store / web icons | `brand/kit/android/res`, `brand/kit/icon`, `brand/kit/web` | Step 4.19 / phase 5; unchanged files |
| Native splash (Android 12+ API, iOS, web) | M-tornante symbol, ink on Cream `#F1EEE8` (light) / cream on Ink `#1E2A30` (dark) | symbol only, no wordmark, no animation; `flutter_native_splash` or manual config in 4.19 |
| Navigation rail header (medium+) | symbol 32dp (`m-tornante-ink` / `-cream`), lockup at ≥ 1200 | clear space ¼ symbol height; never in the compact app bar (space is for the title) |
| First-run empty state (no vehicles) | symbol 88dp | approved colour pairs only |
| Settings footer | `lockup-horizontal-ink` / `-white`, 24dp high | minimum lockup height 24px (`guidelines.md`) |
| About / licences page | lockup stacked | |

In-app SVGs need `flutter_svg` (portable, check it is `material_ui`-safe when adding it in 4.19) or a `CustomPainter` port of the single-path symbol; never re-draw the dashes as white strokes and never rebuild the lockup from live text. Colours of the mark come from the theme (`onSurface` → Ink/Cream), which keeps it inside the approved pairs.

---

## 9. Flutter implementation notes (for Step 4.3)

- `lib/ui/core/themes/`: `colors.dart` (the two `ColorScheme`s as `const`), `status_colors.dart` (`ThemeExtension`), `typography.dart` (`TextTheme` + figure styles), `dimens.dart` (`AppSpacing`, `AppRadius`, `AppMotion`), `theme.dart` (`AppTheme.light()/dark()` building `ThemeData(useMaterial3: true, colorScheme, textTheme, fontFamily: 'SpaceGrotesk', extensions: [...], …)`).
- Component themes to set: `appBarTheme`, `cardTheme`, `navigationBarTheme` (indicator `tertiaryContainer`, icon theme by state), `navigationRailTheme`, `floatingActionButtonTheme`, `filledButtonTheme`/`outlinedButtonTheme`/`textButtonTheme` (48dp min height, stadium), `inputDecorationTheme` (outline radius 12), `dropdownMenuTheme`, `chipTheme` (radius 8), `segmentedButtonTheme`, `dialogTheme` (radius 28, `surfaceContainerHigh`), `snackBarTheme` (floating, radius 12), `dividerTheme` (`outlineVariant`, 1), `progressIndicatorTheme` (track `surfaceContainerHighest`), `listTileTheme`, `switchTheme`, `sliderTheme`, `tooltipTheme`, `pageTransitionsTheme`.
- Tests (4.3): both schemes have every role set (no `fromSeed` leftovers), a contrast test that recomputes the ratios of §2.4 from the constants and fails under the stated thresholds, text styles all use family `SpaceGrotesk` and weight 500 except the figure styles (600), `tnum` present on figure styles.
- The prototype's CSS custom properties use the same names in kebab-case (`--md-sys-color-primary`, `--space-lg`, `--radius-lg`) as a cross-check.

---

## 10. Decisions (approved by the user, 2026-12-28)

1. **Dynamic colour**: A, brand palette always on every platform; `dynamic_color` is dropped in Step 4.3 (roadmap D7). A Settings toggle can come later without touching components.
2. **FAB**: Amber with Ink icon.
3. **Card actions**: tap the card to edit + `⋮` menu (Modifica / Elimina).
4. **Vehicle filter**: filter chips.
5. **"In scadenza" reminder state**: warning state at progress ≥ 90% of the interval (presentation only; one new ARB string).
6. **Forms**: full-screen on phones (< 600dp), dialogs from 600dp.
7. **Weight 600** for key figures (amounts, stats, km to go); 500 everywhere else.
8. **Services on wide windows**: reminders supporting pane at ≥ 840dp.
9. **Vehicle colours**: exactly the 9 Kotlin swatches for v1.
10. **Icon registry**: 62 unique keys (Kotlin `IconRegistry.kt`), not 65; Step 4.5 tests 62.
11. **km**: thousands separator (`48.210 km`) via a new domain km formatter.
12. **Tank slider**: 5% steps; stored values stay integers 0–100.
13. **Purchase date**: `dd/MM/yyyy` like every other date.
14. **Navigation labels**: short nav-only ARB strings for the bar (e.g. "Interventi", "Opzioni"); screen titles keep the long strings.

---

## 11. Reports (roadmap Step R.2) — approved 2026-12-29

Status: **approved by the user (2026-12-29)** with the prototype `docs/design/prototype/reports.html`; the choices in §11.10 were all decided as recommended. Behaviour, formulas and states come from [`docs/06-reports.md`](06-reports.md) (approved); this section only decides how they look. Everything in §1–§10 applies; the additions are listed here.

Prototype: [`docs/design/prototype/reports.html`](design/prototype/reports.html) (linked from `index.html`; same tokens and base CSS; serve the folder as in the header of this doc if the fonts don't load on `file://`). It holds 12 compact frames (360dp) and 2 expanded frames (1180dp) in light and dark: default fleet view, single vehicle, tooltip, "Stimato", "–" + reason, period without data, period sheet, custom range picker, all-time yearly bars, loading, error, no vehicles. Its demo data is generated in the page from refuel/service records with the §3–§4 rules of `06`, so totals, rows and charts agree for every filter combination.

### 11.1 Screen structure

- **App bar**: `SliverAppBar.medium` "Report" (§6.1), no actions.
- **Filter block** (scrolls with the content, not pinned):
  1. **Period selector** first (the filter readers reach for first): a full-width outlined button 56dp high, radius 12 (looks like the dropdown fields of §6.6), leading `date_range`, two lines: preset name (`bodyLarge`) and the resolved range `01/01/2026 – 28/12/2026` (`bodySmall onSurfaceVariant`, `tnum`), trailing `expand_more`. For All time the second line is the effective range (first record → today), "Nessun dato" when there is none.
  2. **Vehicle chips** (§6.8): "Tutti i veicoli" + one chip per vehicle, single selection; the selected chip is scrolled into view.
- **Period picker**: compact → modal bottom sheet (radius 28 top, drag handle, title "Periodo"); medium+ → `MenuAnchor` under the button. Rows (56dp): check slot · preset name + its resolved range (All time: "Dal primo record a oggi"); order: Questo mese, Ultimi 12 mesi, Da inizio anno, Anno scorso, Tutto il periodo; a divider; "Intervallo personalizzato…" (`calendar_month`) → `showDateRangePicker` (`firstDate` = earliest record or 2000, `lastDate` = today + 1 year, `helpText` "Seleziona intervallo"). The picker's own header uses the framework's localized date format; the period button and every report figure use `dd/MM/yyyy`.
- **Sections** are outlined static cards (§6.2 card look without ripple), each with a header row: 20dp icon `onSurfaceVariant` + title `titleMedium` (heading semantics) + optional trailing 40dp icon buttons (table toggle, help). Sections are grouped under `titleSmall` group headings in `primary` (like the Settings section titles, §6.11).

### 11.2 Section order and grouping

| Group | Section (`06` §) | Icon | Content |
|---|---|---|---|
| **Spese** | Spesa (4.1) | `payments` | Hero total (the one `displaySmall` figure of the screen), thin segmented bar fuel/services, two legend rows (swatch · name · count · amount · share). Fleet: "Per veicolo" rows, each a stacked horizontal bar on a shared scale + "Carburante € · Manutenzioni €" |
| | Andamento della spesa (4.2) | `bar_chart` | Stacked column chart fuel + services per bucket; legend above; table toggle |
| | Costo per km (4.4) | `euro` | Two stat tiles: "Solo carburante" / "Carburante + manutenzioni" (`€0,112/km`). Single: "Su 11.237 km percorsi nel periodo". Fleet: excluded-vehicles footnote + rows sorted by running €/km |
| | Spese più alte (4.10) | `receipt_long` | Three rows (label · value · date · vehicle · place / type); a missing record shows "–" + "Nessun record nel periodo" |
| **Carburante e km** | Km percorsi (4.3) | `route` | Key figure km + `km/mese`; single: "Da 74.909 km (17/12/2025) a 86.146 km (23/12/2026)"; fleet: meter-list rows (one bar per vehicle, shared scale) |
| | Rifornimenti (4.7) | `repeat` | Single: 2×2 tiles (Rifornimenti, Intervallo medio, Litri totali, Per rifornimento L + €). Fleet: tiles count + spesa media, Σ litres, rows per vehicle |
| | Consumo (4.5) | `local_gas_station` | Key figure **km/L**, then L/100 km smaller and muted; method line "Da pieno a pieno · 17 tratti" or the **Stimato** chip + "15 coppie di rifornimenti"; single vehicle: line chart km/L per bucket + dashed period-average line; fleet: rows only + "Seleziona un veicolo per vedere l'andamento". Help button (`info`) opens the explanation dialog |
| | Prezzo del carburante (4.6) | `sell` | One row per fuel group (name · "Da €1,640 a €1,808 · 26 rifornimenti" · average `€1,724/L`); line chart avg €/L per bucket, one line per group |
| **Manutenzione** | Promemoria (4.11) | `event_repeat` | Status chips (overdue `errorContainer` + `error` icon, due soon `warningContainer` + `schedule`, or ok "Tutti in regola"), "su N"; "Prossimo": type tile · type · vehicle · "Mancano 1.460 km" in the status colour; text button "Vedi promemoria ›" → Reminders route (its filter untouched) |
| | Spesa per tipo (4.8) | `category` | Ranked meter list: type · share % · amount, bar under it (services colour), largest first |
| | Ultima manutenzione per tipo (4.9) | `history` | Rows: type icon · type · `date · km` · trailing "41 giorni fa" / "1.082 km fa"; fleet: sub-headed by vehicle (ColorDot + name) |

Why this order: money first (what people open reports for), then driving/fuel, then the current-state maintenance sections that ignore the period (4.9, 4.11), so the period-scoped sections sit together under the filter. The reminders summary is placed in the last group (open choice C3).

### 11.3 Adaptive layout

| Class | Layout |
|---|---|
| Compact < 600 | One column, margin 16, card gap 12; filter block as in §11.1 |
| Medium 600–839 | One column, max 640 centred (as the list screens, §7) |
| Expanded 840–1199 | Filters in one row (period button min 300dp, then the chips, wrapping); content max 1200, a 2-column grid (gap 16, `align: start`); sections fill it in pairs in the §11.2 order: [Spesa · Andamento] [Costo per km · Spese più alte] [Km · Rifornimenti] [Consumo · Prezzo] [Promemoria — full width] [Spesa per tipo · Ultima manutenzione]. Group headings span both columns. "Spese più alte" shows its three records as tiles in a row when it is full width |
| Large ≥ 1200 | As expanded, gutters 32 |

Implementation: `LayoutBuilder` on the content width; below 840 a `SliverList`, from 840 a two-column layout built per group (`Row` of two `Expanded` columns, or `SliverGrid` with `mainAxisExtent: null` via a custom two-column `Wrap`), never a fixed-height grid (chart cards and row cards have different heights).

### 11.4 Charts: types, colours, marks

Chart forms (dataviz "job → form"):

| Data | Form | Why |
|---|---|---|
| Spend per bucket, fuel vs services (4.2) | **Stacked columns** | part-to-whole changing over time on one axis; empty buckets show nothing (value 0, not a gap) |
| Fuel vs services of the whole period (4.1) | **Thin segmented bar** (8dp, no text) + legend rows with the figures | one whole split in two, figures beside it (not a pie/donut) |
| Per-vehicle totals, km per vehicle, spend per type | **Horizontal bars** on a shared scale (meter list) | compare magnitudes across named rows |
| km/L per bucket (4.5, single vehicle) | **Line** with dots, gaps where a bucket has no sample, dashed reference line = period value | trend; a gap is "no data", never 0 |
| Avg €/L per bucket per fuel group (4.6) | **Line** per group | trend; ≤ 2 groups today (Benzina, Diesel) |

No dual axes, no pies, no area fills, no 3D, no gradients.

**Series colours — `ChartColors` `ThemeExtension`** (with `lerp`), validated with the dataviz palette validator against the card surface (`surfaceContainerLow`) in both modes: lightness band, chroma floor, CVD ΔE (protan/deutan) 18.8 light / 20.1 dark, normal-vision ΔE 26.0 / 24.8, contrast ≥ 3:1 (light 4.58 / 3.53 on `surface`, dark 6.00 / 5.93):

| Field | Light | Dark | Used for |
|---|---|---|---|
| `series1` | `#2F6FA8` | `#5D9BD6` | **Carburante** (spend), any single-series chart or bar about fuel or distance (consumption line, km bars), the first fuel group (Benzina) |
| `series2` | `#C4622D` | `#E07A45` | **Manutenzioni** (spend, spend-by-type bars), the second fuel group (Diesel) |
| `grid` | `outlineVariant` | `outlineVariant` | gridlines, 1dp solid |
| `axis` | `outline` | `outline` | baseline, 1dp |
| `reference` | `onSurfaceVariant` | `onSurfaceVariant` | period-average line, 1.5dp, dash 6/4 |

- Two hues only, on purpose: no chart has more than two series. Colour follows the entity, never the rank: Benzina is always `series1`, Diesel always `series2` (`FuelType` declaration order), even when only one group is present. A third hue (a future third fuel type) must be validated first (`--pairs all`).
- **Amber is never a series colour** (§1: amber is "go" only); **status colours** are never series colours (they mean OK/due/overdue); **vehicle colours** (§2.6) are never fills or lines (white/yellow vanish on cream): per-vehicle rows carry the ColorDot only.
- Text never wears a series colour: labels, ticks, values and legends use `onSurface` / `onSurfaceVariant`; identity comes from a 12dp rounded swatch (bars) or a 16×3 line key (lines) beside the text.

**Marks** (dataviz specs): columns ≤ 24dp wide (62% of the slot), 4dp rounded top on the topmost segment, square at the baseline, **2dp gap** in the card colour between stacked segments; lines 2dp round join/cap; dots radius 4 with a 2dp ring in the card colour (6 when selected); horizontal bars 8dp, square at the start, 4dp round end. Plot height 196dp incl. a 30dp x-axis band (never clipped); y-axis: 3–4 "nice" ticks (`€0 €200 €400 €600`; zero-based for spend, data-fitted for km/L and €/L), labels `labelMedium onSurfaceVariant tnum`, right-aligned in a 52dp gutter. x-axis: `gen feb mar …` (monthly) or `2021 …` (yearly); labels thinned so they are ≥ 30dp apart; when a monthly range crosses years the year is printed under the first bucket and under each January.

**Buckets**: monthly ≤ 24 months else yearly (`06` §2.3). A chart with **fewer than 2 buckets is not drawn** (one bar is not a chart): the card shows the figures and the note "Andamento disponibile con un periodo di almeno 2 mesi" (open choice C2).

### 11.5 Chart interaction

- **Tap (touch) / hover (pointer) / focus (keyboard)** on a bucket selects it: the hit target is the **whole bucket slot** (full plot height plus axis band, never just the painted mark). Columns: a `surfaceContainerHighest` band (radius 4) behind the slot, other columns at 45% opacity. Lines: a 1dp vertical crosshair, the dot grows to radius 6.
- **Tooltip** (one per chart, for every series at that bucket): `surfaceContainerHigh`, radius 8, elevation 2 (same family as menus), padding 8/12, anchored above the plot and clamped inside the card. Title = full bucket label (`ottobre 2026`, `labelMedium onSurfaceVariant`); rows = key (swatch or line key) · series name (`onSurfaceVariant`) · value (`labelLarge` 600 `tnum`, value leads); stacked columns add a "Totale" row. A gap shows "–".
- Tap the same bucket again, tap outside, scroll or `Esc` dismisses. Changing a filter clears the selection.
- **Tooltips never gate**: every value is also in the **table view**. The table toggle (`table_rows` ↔ `bar_chart`, tooltip "Mostra tabella" / "Mostra grafico") swaps the chart for a `Table`: first column bucket (`marzo 2026`), one column per series, right-aligned `tnum`, footer row with the period value (Totale for spend, "Periodo" for consumption). Session-only state, per chart.
- In fl_chart terms: `BarTouchData`/`LineTouchData` with `handleBuiltInTouches: false`, selection kept in the widget state, the tooltip drawn as our own overlay widget (fl_chart's built-in tooltip box can't follow the card tokens and `Semantics`); keyboard: the chart is wrapped in a `Focus` with ←/→ moving the selection.

### 11.6 Numbers and labels

- Formats exactly as `06` §3.5 through `context.formatters`: `€6.819,92`, `€0,112/km`, `€1,724/L`, `15,38 km/L`, `6,5 L/100 km`, `11.237 km`, `922 km/mese`, `14,2 giorni`, `50%`, dates `dd/MM/yyyy`. Thousands are grouped also with 4 digits (`€1.712,40`, `4.920 km`): the domain formatter must not use ICU's "minimum grouping digits = 2" rule of `it`.
- Type: hero figure `displaySmall` 36/44 weight 600 with **proportional** figures (dataviz: tabular digits look loose at display size); section key figures 24/32 weight 600; row values `titleMedium`/`titleSmall` 600 `tnum` end-aligned; captions `bodySmall onSurfaceVariant`. Units stay in the same style as the number (`15,38 km/L`).
- **km/L is always first and bigger; L/100 km follows, smaller and muted** (D-R7).
- **"–" + reason (Insufficient)**: the key figure becomes an en dash `–` in `onSurfaceVariant` (weight 500, semantics label "Non disponibile"), followed by a reason line: `info` 16dp + `bodySmall onSurfaceVariant`. In fleet rows the reason replaces the row's subtitle and the trailing value is "–".
- **"Stimato"** (naive consumption): an outlined chip 24dp (radius 8, `outline` border, `info` 16 + "Stimato", `labelMedium onSurfaceVariant`, 48dp touch target) next to the sample count; tapping it opens the same "Come si calcola il consumo" dialog as the header help button (full-to-full vs estimated, and the missing-refuel limit from `06` §4.5). Neutral, not a warning colour: an estimate is not a fault. The chart stays a solid line (dashes mean "reference/projection").
- Spend with no records shows `€0,00` and "0 rifornimenti" (never Empty, D-R11); shares show "–".

### 11.7 States

| State | Look |
|---|---|
| **Loading** (before the first snapshot) | App bar only; nothing for 300ms, then a centred `CircularProgressIndicator` (§6.7). No skeletons. Filter changes recompute synchronously (no loading state) |
| **Error** (stream error) | App bar; centred `error` 40dp `onSurfaceVariant`, "Impossibile caricare i report" `bodyLarge`, `FilledButton.tonal.icon(refresh)` "Riprova" |
| **No vehicles** | App bar; empty state (§6.7): 96dp circle with `monitoring`, "Aggiungi un veicolo per vedere i report", `FilledButton.tonal.icon(directions_car)` "Vai ai veicoli" (switches to the Veicoli tab) |
| **Period without data** (no refuel and no service in scope and period) | Spesa card at €0,00, then **one** notice card (`info`, "Nessun rifornimento o manutenzione nel periodo", range · scope, text button "Mostra tutto il periodo" unless already All time) replacing all period-scoped sections, then the Manutenzione group (period-independent) — instead of ten "Empty" cards (open choice C4) |
| **Section Empty** (some data, none of this kind) | Header + one `bodyMedium onSurfaceVariant` line: "Nessun rifornimento nel periodo", "Nessuna manutenzione nel periodo", "Nessuna spesa nel periodo", "Nessun promemoria (per questo veicolo)", "Nessuna manutenzione registrata" |
| **Insufficient** | §11.6 "–" + reason |

### 11.8 Accessibility

- Every chart has a **text equivalent**: the table view (§11.5), plus `Semantics(label: "<series> per mese", …)` on the chart and one focusable `Semantics(button)` per bucket whose label reads all values (`ottobre 2026: Carburante €93,05, Manutenzioni €119,90, totale €212,95`). Segmented and horizontal bars have a `Semantics` label with names, amounts and shares.
- Identity never by colour alone: legends/keys sit next to names; status chips carry icon + text; the Stimato chip has a text label.
- Touch targets ≥ 48dp (bucket slots are at least the slot width × full chart height; the "Stimato" chip and header icon buttons are padded to 48dp).
- Text scale 2.0: rows wrap (no fixed heights), stat tiles wrap their labels, the chart keeps its height and the axis band grows; the period button grows to two/three lines.
- Reduced motion: no chart animations (fl_chart `duration: Duration.zero` when `MediaQuery.disableAnimationsOf`); otherwise `AppMotion.medium` on data changes.
- Contrast: series marks ≥ 3:1 on the card in both modes (§11.4); all text uses the §2.4 pairs.

### 11.9 Chart package: **fl_chart** (approved)

Checked against the AGENTS.md rules on the published archives (2026-12-28):

| Package | Version | `flutter/material.dart` | Platforms (pub.dev) | Notes |
|---|---|---|---|---|
| **fl_chart** | 1.3.2 | 1 internal import, `show Theme`, only in `candlestick_chart.dart` (a TODO to drop it; 1.3.2's changelog: "Move off the deprecated `material.dart` and `cupertino.dart` imports"). **No Material type in its API**: `Color`, `TextStyle`, `Widget`, `EdgeInsets` from `widgets`/`painting` | android, ios, web (wasm-ready), windows, macos, linux | 7.2k likes, ~2.6M downloads/30 days, 150/150 points; bar (stacked rods), line (null-spot gaps, dashed `HorizontalLine`), custom touch handling. Deps: `equatable`, `vector_math` |
| graphic | 2.7.0 | none | all six | Grammar-of-graphics API, much smaller community (905 likes), steeper API for 2 chart types |
| community_charts_flutter | 1.0.4 | imported by 12 of its `lib/src` files (chart state, canvas, container, gesture detector) | all six | Port of the archived `charts_flutter`; Material-coupled; low activity |
| CustomPainter | – | none | all | Full control, but we would re-implement axes, nice ticks, hit testing and animation for 2 forms |

**Recommendation: `fl_chart: ^1.3.2`.** Its API is Material-free, so it is the same "known harmless case" as `provider`'s `nested` (an internal import, no Material types crossing into our code); the one internal `Theme.of` call is only in `CandlestickChart`, which we don't use, so it never reads the wrong `Theme`. It supports every platform incl. web/wasm, covers both forms we need (stacked `BarChart`, `LineChart` with gaps and a dashed reference line), and lets us turn off its built-in tooltip to draw our own (§11.5). Wrap it in two app widgets in `lib/ui/reports/views/charts/` (`SpendColumnsChart`, `TrendLineChart`) that take plain domain values + `ChartColors`, so the package stays behind one seam and could be swapped for `CustomPainter` later. Add `fl_chart` to the AGENTS.md "known harmless case" note and keep `test/architecture_test.dart` green (it checks our imports, not the package's). If the internal import is not acceptable, the fallback is a `CustomPainter` implementation of the same two widgets (≈ 2 days), not `graphic`.

### 11.10 Choices (decided 2026-12-29: (a) for C1–C5, as recommended)

- **C1 Period selector**: (a) one button + bottom sheet / menu (prototype) · (b) a scrollable row of preset chips + a "Personalizzato" chip. **Recommended (a)**: 6 options plus the resolved dates don't fit a 360dp row, and the dates stay visible on the button.
- **C2 One-bucket charts (This month, a custom range inside one month)**: (a) hide the chart, show the note "Andamento disponibile con un periodo di almeno 2 mesi" (prototype) · (b) switch to weekly buckets for ranges ≤ 1 month (new rule, changes `06` §2.3) · (c) draw the single column. **Recommended (a)**.
- **C3 Reminders summary position**: (a) last group with "Ultima manutenzione" (prototype) · (b) first card, above "Spese", only when something is overdue or due soon. **Recommended (a)**: Reminders already has its own screen and the overdue badge on Manutenzioni; reports stay about the period.
- **C4 Period without data**: (a) €0 Spesa + one notice card + the period-independent sections (prototype) · (b) every section in its own Empty state. **Recommended (a)**.
- **C5 Hero figure**: (a) the period total spend is the single `displaySmall` hero (prototype) · (b) no hero, all sections equal (24dp key figures). **Recommended (a)**: "how much did I spend" is the first question (Q1).

### 11.11 New l10n strings

Italian is the template (`app_it.arb`), English second. These replace the Kotlin-era `reports*` keys (`reportsFilterAll`, `reportsFilterYear`, `reportsFilterMonth`, `reportsSectionEmpty`, `reportsSectionError`, `reportsRefuels*`, `reportsKmInRange`, `reportsAvgInterval*`, `reportsCluster*`, `reportsServices*`), which R.5 removes. Reused as they are: `navReports`, `reminderFilterAllVehicles` ("Tutti i veicoli"; consider renaming to a shared `filterAllVehicles`), `reminderDueSoon`, the existing "Mancano {km}" reminder string, `fuelTypePetrol`/`fuelTypeDiesel`, the service-type labels. Formatted values (`{amount}`, `{km}`, `{date}`) are passed already formatted by `context.formatters`.

| Key | Italiano | English |
|---|---|---|
| reportsPeriod | Periodo | Period |
| reportsPeriodThisMonth | Questo mese | This month |
| reportsPeriodLast12Months | Ultimi 12 mesi | Last 12 months |
| reportsPeriodYearToDate | Da inizio anno | Year to date |
| reportsPeriodLastYear | Anno scorso | Last year |
| reportsPeriodAllTime | Tutto il periodo | All time |
| reportsPeriodAllTimeHint | Dal primo record a oggi | From the first record to today |
| reportsPeriodCustom | Intervallo personalizzato… | Custom range… |
| reportsPeriodCustomShort | Personalizzato | Custom |
| reportsPeriodCustomHint | Scegli data di inizio e fine | Choose start and end date |
| reportsPeriodRange | {from} – {to} | {from} – {to} |
| reportsPeriodNoData | Nessun dato | No data |
| reportsPickerTitle | Seleziona intervallo | Select range |
| reportsGroupSpending | Spese | Spending |
| reportsGroupFuelDistance | Carburante e km | Fuel and distance |
| reportsGroupMaintenance | Manutenzione | Maintenance |
| reportsSpendTitle | Spesa | Spending |
| reportsSpendTotal | Totale nel periodo | Total in period |
| reportsFuel | Carburante | Fuel |
| reportsServices | Manutenzioni | Services |
| reportsRefuelCount | {count, plural, =1{1 rifornimento} other{{count} rifornimenti}} | {count, plural, =1{1 refuel} other{{count} refuels}} |
| reportsServiceCount | {count, plural, =1{1 manutenzione} other{{count} manutenzioni}} | {count, plural, =1{1 service} other{{count} services}} |
| reportsPerVehicle | Per veicolo | By vehicle |
| reportsFuelAndServicesAmounts | Carburante {fuel} · Manutenzioni {services} | Fuel {fuel} · Services {services} |
| reportsTrendTitle | Andamento della spesa | Spending over time |
| reportsPerMonth | Per mese | By month |
| reportsPerYear | Per anno | By year |
| reportsTotal | Totale | Total |
| reportsTrendTooShort | Andamento disponibile con un periodo di almeno 2 mesi | Trend available for periods of 2 months or more |
| reportsShowTable | Mostra tabella | Show table |
| reportsShowChart | Mostra grafico | Show chart |
| reportsTableMonth | Mese | Month |
| reportsTableYear | Anno | Year |
| reportsTablePeriod | Periodo | Period |
| reportsCostPerKmTitle | Costo per km | Cost per km |
| reportsFuelOnly | Solo carburante | Fuel only |
| reportsFuelAndServices | Carburante + manutenzioni | Fuel + services |
| reportsCostPerKmBasis | Su {km} percorsi nel periodo | Over {km} driven in the period |
| reportsExcludedVehicles | {count, plural, =1{1 veicolo escluso} other{{count} veicoli esclusi}}: km non disponibili nel periodo | {count, plural, =1{1 vehicle left out} other{{count} vehicles left out}}: no distance available in the period |
| reportsBiggestTitle | Spese più alte | Biggest expenses |
| reportsTopRefuel | Rifornimento più caro | Most expensive refuel |
| reportsTopUnitPrice | Prezzo al litro più alto | Highest price per litre |
| reportsTopService | Manutenzione più cara | Most expensive service |
| reportsNoRecordInPeriod | Nessun record nel periodo | No record in the period |
| reportsNoSpendingInPeriod | Nessuna spesa nel periodo | No spending in the period |
| reportsKmTitle | Km percorsi | Distance driven |
| reportsKmPerMonth | {km}/mese | {km}/month |
| reportsKmRange | Da {startKm} ({startDate}) a {endKm} ({endDate}) | From {startKm} ({startDate}) to {endKm} ({endDate}) |
| reportsRefuelsTitle | Rifornimenti | Refuels |
| reportsAvgInterval | Intervallo medio | Average interval |
| reportsDays | {days} giorni | {days} days |
| reportsEveryDays | Ogni {days} giorni | Every {days} days |
| reportsTotalQuantity | Litri totali | Total litres |
| reportsPerRefuel | Per rifornimento | Per refuel |
| reportsAvgSpend | Spesa media | Average spend |
| reportsQuantityInTotal | {quantity} in totale | {quantity} in total |
| reportsNoRefuelsInPeriod | Nessun rifornimento nel periodo | No refuels in the period |
| reportsConsumptionTitle | Consumo | Fuel economy |
| reportsFullToFull | Da pieno a pieno · {count, plural, =1{1 tratto} other{{count} tratti}} | Full to full · {count, plural, =1{1 stretch} other{{count} stretches}} |
| reportsStretches | {count, plural, =1{1 tratto} other{{count} tratti}} | {count, plural, =1{1 stretch} other{{count} stretches}} |
| reportsEstimated | Stimato | Estimated |
| reportsEstimatedPairs | {count, plural, =1{1 coppia di rifornimenti} other{{count} coppie di rifornimenti}} | {count, plural, =1{1 pair of refuels} other{{count} pairs of refuels}} |
| reportsPeriodAverage | Media del periodo | Period average |
| reportsSelectVehicleForTrend | Seleziona un veicolo per vedere l'andamento | Select a vehicle to see the trend |
| reportsConsumptionHelp | Come si calcola il consumo | How fuel economy is calculated |
| reportsConsumptionHelpFull | Da pieno a pieno. Km fra due rifornimenti col pieno (livello serbatoio 100%), diviso i litri messi da un pieno all'altro. È il valore preciso. | Full to full. Distance between two refuels that filled the tank (tank level 100%), divided by the litres added from one full tank to the next. This is the precise value. |
| reportsConsumptionHelpEstimated | Stimato. Se nel periodo non c'è un tratto fra due pieni: km fra rifornimenti consecutivi, diviso i litri dell'ultimo. Per un valore preciso segna il pieno quando fai rifornimento. | Estimated. If the period has no stretch between two full tanks: distance between consecutive refuels, divided by the litres of the later one. For a precise value, mark full tanks when you refuel. |
| reportsConsumptionHelpMissing | Un rifornimento non registrato fa sembrare il consumo migliore del reale. | A refuel missing from the log makes fuel economy look better than it is. |
| reportsFuelPriceTitle | Prezzo del carburante | Fuel price |
| reportsPriceRange | Da {min} a {max} | From {min} to {max} |
| reportsAvgPricePerLitre | Media €/L | Average €/L |
| reportsRemindersTitle | Promemoria | Reminders |
| reportsOverdueCount | {count, plural, =1{1 scaduto} other{{count} scaduti}} | {count} overdue |
| reportsDueSoonCount | {count} in scadenza | {count} due soon |
| reportsAllUpToDate | Tutti in regola | All up to date |
| reportsOutOf | su {total} | of {total} |
| reportsNextReminder | Prossimo | Next |
| reportsSeeReminders | Vedi promemoria | See reminders |
| reportsNoReminders | Nessun promemoria | No reminders |
| reportsNoRemindersVehicle | Nessun promemoria per questo veicolo | No reminders for this vehicle |
| reportsByTypeTitle | Spesa per tipo | Spending by type |
| reportsNoServicesInPeriod | Nessuna manutenzione nel periodo | No services in the period |
| reportsUnknownType | Tipo sconosciuto | Unknown type |
| reportsLastServiceTitle | Ultima manutenzione per tipo | Last service by type |
| reportsDaysAgo | {days, plural, =0{oggi} =1{1 giorno fa} other{{days} giorni fa}} | {days, plural, =0{today} =1{1 day ago} other{{days} days ago}} |
| reportsKmAgo | {km} fa | {km} ago |
| reportsNoServicesRecorded | Nessuna manutenzione registrata | No services recorded |
| reportsLoadError | Impossibile caricare i report | Couldn't load reports |
| reportsRetry | Riprova | Retry |
| reportsNoVehicles | Aggiungi un veicolo per vedere i report | Add a vehicle to see reports |
| reportsGoToVehicles | Vai ai veicoli | Go to vehicles |
| reportsNoDataInPeriod | Nessun rifornimento o manutenzione nel periodo | No refuels or services in the period |
| reportsShowAllTime | Mostra tutto il periodo | Show all time |
| reportsNotAvailable | Non disponibile | Not available |
| reportsReasonNoReadingInPeriod | Nessuna lettura del contachilometri nel periodo | No odometer reading in the period |
| reportsReasonSingleReading | Una sola lettura del contachilometri: ne servono due | Only one odometer reading: two are needed |
| reportsReasonInconsistentOdometer | Letture del contachilometri incoerenti | Inconsistent odometer readings |
| reportsReasonZeroKm | Nessun km percorso nel periodo | No distance driven in the period |
| reportsReasonNoConsumptionPair | Servono due rifornimenti con chilometraggio | Two refuels with odometer are needed |
| reportsReasonOneRefuel | Serve più di un rifornimento | More than one refuel is needed |
| reportsChartBucket | {bucket}: {values} | {bucket}: {values} |
| reportsChartSemantics | {series} per {unit} | {series} by {unit} |
