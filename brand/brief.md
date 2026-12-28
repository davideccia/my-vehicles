# Brief — Logo & branding "My Vehicles"

## Contesto
- App: tracker personale di manutenzione veicoli (rifornimenti, servizi, promemoria a km, report).
- Pubblico: automobilisti/motociclisti privati, non flotte. Italiano default, inglese seconda lingua.
- Piattaforme: tutte (mobile first), Material 3 + dynamic color; serve un seed color fallback.
- Nome esatto: **My Vehicles**.

## Assunzioni (fast track, da confermare)
- Aggettivi brand: **affidabile, ordinato, personale, pratico, moderno**.
- Promessa: "la manutenzione dei tuoi veicoli, sotto controllo, senza pensieri".
- Nessun vincolo di equity forte: l'icona attuale è un redesign dichiarato (Step 4.0 della roadmap).
- Equity utile dall'app Kotlin: ink `#1E2A30`, crema `#F1EEE8`, ambra `#F2A93B` (goccia+auto+dado attuale = 3 idee, troppo letterale).

## Cliché da evitare (o reinterpretare)
Sagoma d'auto generica, chiave inglese, pistone, goccia di carburante, contagiri "velocità", blu tech, scudo+globo.

## Mappa parole
Nome: My (personale, possesso) + Vehicles (strada, movimento, cura).
Offerta: registro/libretto, scadenze, km, "tutto in regola".
Metafore: strada, tornante, quadrante/ago, spunta (fatto), garage/custodia, targa.
Incrocio scelto: **strada + spunta + iniziale M/V**.

## Direzioni (3 concept, tipi diversi)
- **A — Strada-spunta** (astratto, negative space): un segno di spunta la cui asta lunga è una strada con linea di mezzeria tratteggiata. "Manutenzione fatta, strada sicura."
- **B — M-tornante** (letterform): la M di My Vehicles disegnata come una strada a tornanti con mezzeria tratteggiata. "La tua strada, la tua storia."
- **C — Quadrante-ok** (pittorico/astratto): un arco di contagiri con tacche il cui ago è una spunta. "Il quadrante che segna: tutto in regola."

## Vincoli tecnici
- SVG viewBox 256×256, nero su bianco prima; niente `<text>`, niente gradienti/filtri.
- Leggibile a 16 px; versione monochrome per Android 13+; safe zone adaptive icon.
- Palette finale max 2 colori + neutri; deve funzionare in bianco/nero e reversed.
