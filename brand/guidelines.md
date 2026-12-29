# Linee guida d'uso — My Vehicles (M-tornante)

## Il segno
La **M** di My Vehicles è una strada a tornanti: quattro tratti con terminali e
curve arrotondati, mezzeria tratteggiata ricavata come **foro** (non come colore
bianco). Un'idea sola, un monogramma mnemonic.

## Clear space
Spazio libero attorno al segno = **¼ dell'altezza del simbolo** (misura "x" =
larghezza del tratto della M). Nessuno altro elemento dentro quest'area.

## Dimensioni minime
- Simbolo (con tratteggi): **24 px** / 8 mm.
- Simbolo small cut (M piena, senza tratteggi, `m-tornante-small.svg`): **16 px**.
- Lockup orizzontale: altezza minima **24 px** (larghezza ~120 px).
- Lockup stacked: altezza minima **48 px**.
- Sotto i 16 px usare solo la small cut.

## Versioni e fondi approvati
| Fondo | Segno |
|---|---|
| Cream / bianco / chiaro | ink (`m-tornante-ink.svg`) o black |
| Ink / scuro / nero | cream o white (`m-tornante-white.svg`, thinned) |
| Tile ambra | ink |
| Icona app / favicon | cream su tile ink (`kit/icon/`, `kit/web/`) |

Il layer **monochrome** Android 13+ e le varianti tinted Apple usano la silhouette
singola (`kit/android/res/drawable/ic_launcher_monochrome.xml`).

## Tipografia
- Wordmark: **Space Grotesk Medium** (peso 500), convertito in tracciati vettoriali
  (`kit/wordmark/`, nei lockup). Font **OFL** (libero per loghi).
- Nell'app: il wordmark è un asset vettoriale, non dipende dal font installato.
- Il testo UI usa Space Grotesk (`lib/ui/core/themes/typography.dart`), non vincolato al wordmark.

## Lockup
- Orizzontale: simbolo + wordmark, allineati al centro ottico (`kit/lockups/lockup-horizontal-*`).
- Stacked: simbolo sopra, wordmark sotto, centrati (`kit/lockups/lockup-stacked-*`).
- Non ricostruire i lockup a mano: usare i file forniti (rapporti bloccati).

## Misuse (da non fare)
- Niente gradienti, ombre, glow, bevel, outline aggiunti.
- Niente colori fuori palette; niente rotazioni o stiramenti.
- Non ridisegnare i tratteggi come linee bianche sopra (sono fori).
- Non aggiungere tratteggi alla small cut; non usare la small cut come segno grande.
- Non mettere il nome per esteso dentro l'icona app (solo la M).
- Non bakedare angoli/ombre nell'icona Play/Apple: li applica lo store/OS.

## File principali
Vedi `README.md` per la mappa completa del kit e l'integrazione nell'app.
