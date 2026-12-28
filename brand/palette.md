# Palette — My Vehicles

> **Decisione (28/12/2026):** palette finale **ink + crema + ambra**, confermata
> dall'utente. Le alternative *verde officina* e *terracotta* sono state esplorate
> (`kit/palettes/`, `palette-confronto.html`) e scartate. Il kit usa già questa palette.

Tre colori di brand + neutri, scelti per essere **caldi e distintivi** in un settore
dominato dal blu tech (vedi `research/inspirazione-logo.md`). L'equity viene
dall'app Kotlin esistente (ink + crema + ambra).

## Colori di brand

| Ruolo | HEX | RGB | Uso |
|---|---|---|---|
| **Ink** (primary) | `#1E2A30` | 30, 42, 48 | segno su fondo chiaro, tile icona, testi su chiaro, superficie dark |
| **Cream** (paper) | `#F1EEE8` | 241, 238, 232 | fondo chiaro, segno reversed su ink |
| **Amber** (accent) | `#F2A93B` | 242, 169, 59 | accento, dettagli, **seed M3 fallback** |

## Contrasti (WCAG)

| Pair | Ratio | Esito |
|---|---|---|
| Ink su Cream | ~12.5:1 | AAA testo |
| Cream su Ink | ~12.5:1 | AAA testo |
| Amber su Ink | ~7.1:1 | AA testo, AAA grafica |
| Amber su Cream | ~1.7:1 | **solo grafica grande**, mai testo |

## Seed Material 3

- Consigliato: **`#F2A93B` (amber)** come `seedColor` fallback quando `dynamic_color`
  non è disponibile (iOS, web, desktop, test). Genera una palette tonale calda.
- Su Android 12+ il dynamic color ha la precedenza: il seed conta come fallback e
  come identità di brand (icona, store, marketing).
- La palette UI completa (ruoli `primary/onSurface/surface/error/...`, light/dark)
  si definisce in **Step 4.0** (`docs/07-design-system.md`); qui c'è solo il brand.

## Stati semantici (promemoria/scadenze)

Riservare questi ruoli ai colori di stato, coerenti con la ricerca:

| Stato | HEX | Note |
|---|---|---|
| OK / in regola | `#3E7C59` | verde segnale |
| Scadenza / warning | `#E8A13A` | ambra (famiglia dell'accent) |
| Errore / scaduto | `#B3402F` | ruggine |

## Riproduzione

- HEX/RGB sopra; per stampa convertire in CMYK/Pantone con un profilo colore
  (non fornito qui). Il segno è piatto, senza gradienti: riproduzione banale.
- Il segno funziona in **un colore** (ink, black, white, amber) e in **monochrome**:
  i tratteggi sono fori veri, quindi la silhouette resta corretta in ogni variante.
