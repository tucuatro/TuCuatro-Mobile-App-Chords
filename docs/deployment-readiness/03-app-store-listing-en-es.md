# 3 — App Store listing, English and Spanish (TuCuatro Chords Finder 1.1)

Replaces the stale Oct 1 text in `APP_STORE_RELEASE_FIND_CHORDS_1.1.md` (subtitle "Chords for cuatro and more"; guitar, ukulele and cavaquinho; build 12). Written for the cuatro-only app at `a38f909` / 1.1 (16).

Localizations: **English (Canada)** is the primary language (as recommended on #368, Dec 1). English (U.S.) can use the same English text if it is added. **Spanish (Mexico)** is Apple's default Spanish for Venezuela and Latin America (recommended on #368, Dec 1).

Each field is also saved as a plain-text file in [`listing/`](listing/) for clean copy-paste. Lengths were checked with `python3 docs/deployment-readiness/tools/check_listing_lengths.py`.

## Feature basis (verified in source at `a38f909`)

- **Cuatro only:** `ContentView` fixes `instrument = "cuatro"`; there is no instrument picker. The bundled library `chords-bundled.json` has `scope: ["cuatro"]`, and `ChordLibrary.fromPinnedSnapshot` rejects any other scope or tuning. Tuning A3, D4, F#4, B3 (re-entrant). 342 chord names in the search list.
- **Chord lookup by name:** "Search chords" opens the "Choose Chord" sheet with a filter field.
- **Inverse finder:** the diagram is editable. Tapping a fret, open or mute changes that string, and the chord name and aliases ("Also known as") update from the reverse index. Re-tapping a selected fret opens the string. "Clear" resets.
- **Positions:** numbered position chips (1st–5th) appear when a chord has numbered positions; a "Frets x–y" menu offers lower/higher frets and "Show selected frets".
- **Offline:** `ChordStore` loads only the bundled, hash-pinned JSON. It has no network code.
- **English and Spanish UI:** `Localizable.xcstrings`, source English, Spanish translations for all 42 strings; follows the device language.
- **Privacy Policy link** at the bottom of the screen, opened only when tapped.
- No audio playback, no account, no ads.


## English (Canada) — primary

**App Name** (`listing/en-CA-name.txt`)

```text
TuCuatro Chords Finder
```

**Subtitle** (`listing/en-CA-subtitle.txt`)

```text
Venezuelan cuatro chords
```

**Promotional Text** (`listing/en-CA-promo.txt`)

```text
Find any Venezuelan cuatro chord, or tap the frets to see which chord you're holding. Works fully offline, in English and Spanish.
```

**Keywords** (`listing/en-CA-keywords.txt`)

```text
acordes,venezuela,chord finder,llanera,joropo,fingering,fretboard,chord chart,latin,folk,offline
```

**Description** (`listing/en-CA-description.txt`)

```text
TuCuatro Chords Finder is a simple, focused chord reference for the Venezuelan cuatro.

Look up a chord and see how to play it, or tap the frets on the diagram to find out which chord a fingering makes. The chord library is built into the app, so it works fully offline — at rehearsal, in class, on stage or while traveling.

FIND CHORDS BY NAME
Search the chord list and pick a chord to see its diagram on the cuatro fretboard.

FIND CHORDS BY FINGERING
Tap any fret, open string or mute on the diagram. The app names the chord your fingering makes and lists other names it is also known as. Tap a selected fret again to open that string, or use Clear to start over.

EXPLORE POSITIONS
When a chord has more than one position, switch between the numbered positions (1st, 2nd, 3rd and so on) to see different ways to play it. A quiet fret-range control lets you browse higher frets.

MADE FOR THE VENEZUELAN CUATRO
Every diagram uses the cuatro's four strings and its traditional re-entrant tuning (A, D, F#, B).

OFFLINE AND PRIVATE
• Works fully offline — no internet connection needed for chord lookup.
• No account or sign-in.
• No ads.
• English and Spanish interface, following your device language.

Whether you are learning your first chords or checking a voicing before a rehearsal, TuCuatro Chords Finder keeps cuatro chords close at hand.
```

**What's New (Version 1.1)** (`listing/en-CA-whatsnew.txt`)

```text
Version 1.1 is a focused Venezuelan cuatro chord finder.

• Look up cuatro chords and their positions.
• Tap frets on the diagram to see which chord a fingering makes.
• Switch between numbered positions for the same chord.
• Works fully offline with the bundled chord library.
• English and Spanish interface.
• Privacy Policy link added inside the app.
```


## Spanish (Mexico)

**App Name** (`listing/es-MX-name.txt`)

```text
TuCuatro Chords Finder
```

**Subtitle** (`listing/es-MX-subtitle.txt`)

```text
Acordes de cuatro venezolano
```

**Promotional Text** (`listing/es-MX-promo.txt`)

```text
Busca cualquier acorde del cuatro venezolano o toca los trastes para saber qué acorde estás formando. Funciona sin conexión, en español e inglés.
```

**Keywords** (`listing/es-MX-keywords.txt`)

```text
venezuela,llanera,joropo,digitación,diapasón,posiciones,acordes llaneros,música latina,offline
```

**Description** (`listing/es-MX-description.txt`)

```text
TuCuatro Chords Finder es una referencia de acordes sencilla y enfocada en el cuatro venezolano.

Busca un acorde y mira cómo tocarlo, o toca los trastes del diagrama para descubrir qué acorde forma una digitación. La biblioteca de acordes viene incluida en la app, así que funciona sin conexión: en el ensayo, en clase, en el escenario o de viaje.

BUSCA ACORDES POR NOMBRE
Busca en la lista de acordes y elige uno para ver su diagrama en el diapasón del cuatro.

DESCUBRE ACORDES POR DIGITACIÓN
Toca cualquier traste, cuerda al aire o cuerda silenciada en el diagrama. La app muestra el nombre del acorde que forma tu digitación y otros nombres con los que también se conoce. Toca de nuevo un traste seleccionado para dejar esa cuerda al aire, o usa Limpiar para empezar de nuevo.

EXPLORA LAS POSICIONES
Cuando un acorde tiene más de una posición, cambia entre las posiciones numeradas (1ra, 2da, 3ra, etc.) para ver distintas formas de tocarlo. Un discreto control de rango de trastes te permite explorar los trastes más altos.

HECHO PARA EL CUATRO VENEZOLANO
Cada diagrama usa las cuatro cuerdas del cuatro y su afinación tradicional reentrante (La, Re, Fa#, Si).

SIN CONEXIÓN Y CON PRIVACIDAD
• Funciona sin conexión: la búsqueda de acordes no necesita internet.
• Sin cuenta ni inicio de sesión.
• Sin anuncios.
• Interfaz en español e inglés, según el idioma de tu dispositivo.

Ya sea que estés aprendiendo tus primeros acordes o revisando una posición antes de un ensayo, TuCuatro Chords Finder mantiene los acordes del cuatro siempre a mano.
```

**What's New (Version 1.1)** (`listing/es-MX-whatsnew.txt`)

```text
La versión 1.1 es un buscador de acordes enfocado en el cuatro venezolano.

• Busca acordes de cuatro y sus posiciones.
• Toca los trastes del diagrama para ver qué acorde forma una digitación.
• Cambia entre las posiciones numeradas de un mismo acorde.
• Funciona sin conexión con la biblioteca de acordes incluida.
• Interfaz en español e inglés.
• Se agregó un enlace a la Política de privacidad dentro de la app.
```


## Categories (both localizations)

- Primary: **Music** (matches `INFOPLIST_KEY_LSApplicationCategoryType = public.app-category.music`)
- Secondary: **Education**

## URLs (both localizations)

- Privacy Policy URL: `https://tucuatro.com/privacy-policy/` (live; address fix pending, see [05](05-privacy-support-urls.md))
- Support URL: see [05](05-privacy-support-urls.md) for the recommendation; do not use `https://tucuatro.com/faq/` as is.
- Marketing URL (optional): `https://tucuatro.com/chords/` as in the Oct 1 package; not re-verified for this package.

## Copyright

`2026 TuCuatro Corp.` (the Dec 1 #368 page audit showed 2026 copyright already present).

## Character-count verification

Run on Dec 24, 2026 against the committed `listing/*.txt` files:

| Locale | Field | Characters | Limit | Stale terms | Result |
|---|---|---:|---:|---|---|
| en-CA | name | 22 | 30 | none | PASS |
| en-CA | subtitle | 24 | 30 | none | PASS |
| en-CA | promo | 130 | 170 | none | PASS |
| en-CA | keywords | 96 | 100 | none | PASS |
| en-CA | whatsnew | 354 | 4000 | none | PASS |
| en-CA | description | 1349 | 4000 | none | PASS |
| es-MX | name | 22 | 30 | none | PASS |
| es-MX | subtitle | 28 | 30 | none | PASS |
| es-MX | promo | 145 | 170 | none | PASS |
| es-MX | keywords | 94 | 100 | none | PASS |
| es-MX | whatsnew | 416 | 4000 | none | PASS |
| es-MX | description | 1554 | 4000 | none | PASS |

All 12 fields pass their App Store Connect limits, and none contains guitar, ukulele, cavaquinho, "cuatro and more" or "build 12". Keywords are comma-separated with no spaces after commas, and they avoid repeating words already in the name and subtitle.

## Notes for the attended session

- The Dec 1 founder screenshots showed a "focused English description, promo, keywords and review notes" already entered. Replace them with this text if they differ; the current App Store Connect text has not been read since.
- Add the Spanish (Mexico) localization if it is not already present, and paste the Spanish fields.
- What's New appears only for updates. If App Store Connect treats 1.1 of this record as the first version, the field may not be shown; that is fine.
