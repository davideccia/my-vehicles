# Brand kit — My Vehicles

Direzione scelta: **B — M-tornante**. La M di My Vehicles è una strada a tornanti
con la mezzeria tratteggiata: un monogramma mnemonic che racconta movimento e cura
senza disegnare auto/pompe/chiavi (i cliché del settore).

Tutto il lavoro è isolato qui in `brand/`; nessun file dell'app è stato toccato.
I file si porteranno nell'app in **Step 4.0** (`docs/07-design-system.md`).

## Contenuto

```
brand/
├── brief.md                  brief + assunzioni + mappa parole
├── palette.md                colori brand, contrasti, seed M3, stati semantici
├── guidelines.md             linee guida d'uso (clear space, minime, misuse)
├── presentation-spec.json    spec del board
├── presentation.html         board finale (5 slide) — apri nel browser
├── slides/                   slide PNG del board
├── concepts/                 i 3 concept iniziali (A/B/C) in SVG
├── concepts.png/.svg         scheda concept (checkpoint)
├── research/inspirazione-logo.md  ricerca online con fonti primarie
├── renders/                  PNG di verifica (render ispezionati)
├── preview.html              scheda test (scale, fondi, mono, mirror)
├── tools/                    generatori Python (riproducibili) + font OFL
└── kit/
    ├── symbol/               M master: ink/black/white/cream/amber/mono/small
    ├── wordmark/             "My Vehicles" vettorializzato (Space Grotesk Medium)
    ├── lockups/              orizzontale + stacked, ink e white
    ├── icon/                 app-icon square/rounded + favicon-source (SVG)
    ├── android/res/          adaptive icon: foreground/background/monochrome + xml
    └── web/                  favicon.ico/svg/png, apple-touch, icon-192/512,
                              maskable-512, site.webmanifest, head-snippet.html,
                              PNG 512/1024 delle varianti
```

## Integrare nell'app (quando si arriva a Step 4.0 / build)

- **Android launcher**: copiare `kit/android/res/` in `android/app/src/main/res/`
  (drawable foreground/background/monochrome, `mipmap-anydpi-v26/ic_launcher*.xml`,
  `values/ic_launcher_background.xml`). Adaptive icon con layer monochrome (API 33+).
  Il segno sta nella safe zone 66 dp su 108.
- **Play Store**: `kit/icon/app-icon-square.svg` → PNG 512×512 sRGB (già pronto in
  `kit/web/my-vehicles-app-icon-512.png`); niente angoli/ombre baked.
- **Apple**: `app-icon-square.svg` → 1024×1024 non mascherato
  (`kit/web/my-vehicles-app-icon-1024.png`).
- **Web/PWA**: copiare `kit/web/` (favicon, icone, manifest) e incollare
  `head-snippet.html` nel `<head>`.
- **README/splash/marketing**: `kit/lockups/` (orizzontale/stacked, ink/white).
- **Tema M3**: seed fallback consigliato `#F2A93B` (amber); palette UI completa da
  definire in Step 4.0. Vedi `palette.md`.

## Riprodurre / modificare

I master sono generati da script (nessuna dipendenza esterna salvo `fonttools` nel
venv per il wordmark):

```bash
cd brand
python3 -m venv .venv && .venv/bin/python -m pip install fonttools   # già fatto
.venv/bin/python tools/build_variants.py     # varianti simbolo
.venv/bin/python tools/build_wordmark.py     # wordmark (scarica font OFL se manca)
.venv/bin/python tools/build_lockups.py      # lockup
.venv/bin/python tools/build_appicon.py      # icone app + Android
```

Il font sorgente è `tools/fonts/SpaceGrotesk-var.ttf` (istanziato a peso 500).

## Test eseguiti

- `svg_audit.py`: simboli **100/100**; lockup 88/100 con un WARN *atteso* sulle
  diagonali del font (letterform di Space Grotesk, non errori del segno).
- Render ispezionati a 512 px e a 16/24/32/48/64 px: la M legge a 16 px (small cut),
  i tratteggi sono fori veri → silhouette corretta in mono/reversed.
- `preview.html`: scale, fondi chiari/scuri, mono, mirror, contesti favicon/app-icon.
- Board `presentation.html` con mockup consumer-app (app icon, website, social,
  browser tab, sticker, business card).

## Note e limiti (onestà)

- **Marchio**: non è stata fatta una ricerca di anteriorità. Prima del lancio
  pubblico fare una ricerca trademark (banche dati + reverse image search).
- **Font**: wordmark da **Space Grotesk** (licenza **OFL**, libero per loghi);
  outline costruiti, nessun `<text>` vivo nei file finali.
- **Palette UI**: qui c'è solo il brand; ruoli M3 light/dark e tipografia UI si
  decidono in Step 4.0 con l'utente.
- I tratteggi spariscono sotto ~24 px: è voluto, per quello esiste la small cut.
- `.venv/` è locale e non va committato (vedi `.gitignore`).
