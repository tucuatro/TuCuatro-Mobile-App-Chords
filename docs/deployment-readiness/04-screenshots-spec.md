# 4 — Screenshot specification and shot list

No screenshots are committed in this repository. All captures come from Adrián's single attended session (simulator or device). Nothing here is a mock-up.

## 4.1 Required sizes (Apple "Screenshot specifications", read Dec 24, 2026)

Apple's current rule: *iPhone: at least one screenshot for iPhone with Dynamic Island (medium display). iPad (if the app supports iPadOS): at least one screenshot for iPad 13-inch display.* Chords Finder supports iPad (`TARGETED_DEVICE_FAMILY = "1,2"`), so iPad screenshots are required. #368 (Dec 1) recorded the same requirement: iPhone Dynamic Island and 13-inch iPad.

| Set | Accepted portrait sizes (pixels) | Plan |
|---|---|---|
| **iPhone, Dynamic Island, large display** (6.9"/6.7": iPhone 18/17/16 Pro Max, 16/15/14 Plus, 15 Pro Max) | **1320 × 2868**, **1290 × 2796**, 1260 × 2736 | **Primary iPhone set.** Largest class; App Store Connect scales it down for smaller iPhones. |
| iPhone, Dynamic Island, medium display (6.3"/6.1": iPhone 18/17/16 Pro, 17/16/15) | 1206 × 2622, 1179 × 2556 | Only needed if no large-display set is uploaded. Use it if the attended capture is done on a medium-display simulator. |
| **iPad 13-inch** (iPad Pro M5/M4, iPad Air M4/M3/M2; 12.9" Pro 3rd–6th gen) | **2064 × 2752**, 2048 × 2732 | **Required iPad set.** |

Rules:
- 1 to 10 screenshots per device size and localization. PNG or JPEG, **no alpha channel or transparency**.
- Portrait only, matching the app's main use.
- Screenshots must show the app in use (Guideline 2.3.3). Optional caption text may be added above the real screen; do not add device frames that hide the UI, invented diagrams or features the app does not have.
- Existing App Store Connect screenshots: on Dec 1 the founder had uploaded four iPhone and one 13-inch iPad screenshot (#368). Check whether they show the current cuatro-only design with the privacy link; replace any that do not.

## 4.2 Capture setup

- Build: the installed **1.1 (16)** from TestFlight, or a simulator run of `a38f909` after `bash scripts/prepare_brand_assets.sh`. Do not create a new archive just for screenshots.
- Language: capture the English set with the device in English, and the Spanish set with the device in Spanish (Settings > General > Language & Region, or the simulator scheme's App Language = Spanish). Spanish screenshots are recommended; if they are skipped, the Spanish listing shows the English screenshots.
- Clean status bar (simulator status bar shows full signal and a fixed time by default).
- Hide nothing that is part of the real UI. The Privacy Policy link may be visible at the bottom; that is fine.

## 4.3 Shot list

The catalog values below are the committed library values at `a38f909` (`chords-bundled.json`), useful to confirm the right screen was captured.

| # | Screen | How to reach it | Expected on screen | Caption EN | Caption ES | iPhone | 13" iPad |
|---|---|---|---|---|---|---|---|
| 1 | Chord lookup, main screen | Launch app (starts on D) or search **A** and pick 1st | Header "TuCuatro Chords · Venezuelan Cuatro", chord name **A** `0.2.3.2`, position chips 1st–5th | **Find any cuatro chord** | **Encuentra cualquier acorde de cuatro** | Yes | Yes |
| 2 | Chord search | Tap "Search chords" / "Buscar acorde" | "Choose Chord" sheet with search field and chord list | **Search hundreds of cuatro chords** | **Busca cientos de acordes de cuatro** | Yes | Optional |
| 3 | Inverse finder (tap frets) | Tap **Clear**, then tap B string fret 1 (see `BIDIRECTIONAL_CHORDS_QA.md`) | Name changes to **D7** `0.0.0.1`; hint "Tap a fret to change the chord · ○ open · × mute" | **Tap the frets to name a chord** | **Toca los trastes y descubre el acorde** | Yes | Yes |
| 4 | Positions / voicings | Search **A7**, then tap another numbered position (e.g. 3rd, `7.7.7.8`) | A7 with position chips, a different position selected and shown higher on the neck | **Explore every position** | **Explora todas las posiciones** | Yes | Yes |
| 5 | Aliases | Search **A7M** (`0.2.2.2`, alias AM7 / Amaj7) or **Bm7b5** (alias Dm6) | Large chord name with "also known as" alias row | **See other names for the same chord** | **Mira otros nombres del mismo acorde** | Optional | Optional |
| 6 | Spanish UI | Set device/simulator language to Spanish; main screen on **A** or **D** | "Cuatro venezolano", "Buscar acorde", "POSICIONES", "1ra 2da…" | *(Spanish set only)* **Acordes de cuatro, en español** | **Acordes de cuatro, en español** | Yes (ES set) | Yes (ES set) |

Minimum upload: shots 1–4 for iPhone and shots 1, 3, 4 for 13-inch iPad, in English; repeat 1, 3, 4 in Spanish if time allows.

iPad note: the content column is capped at 440 pt wide and centered (`ContentView`), so iPad screenshots will show the same layout with wider dark margins. That is the real UI; capture it as is.

## 4.4 After capture

- Check each file's pixel size and that it has no alpha: on the Mac, `sips -g pixelWidth -g pixelHeight -g hasAlpha <file>`.
- Upload to App Store Connect 6816703857 > version 1.1 > the matching device tab and localization.
- Keep the captured files; optionally commit them under `docs/deployment-readiness/screenshots/` later for the record.
