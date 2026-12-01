# Unified Chords — private feature acceptance (#368, Dec 1)

Source branch: `mobile/bidirectional-chords`. One editable traditional diagram, chord search and actual numbered positions only. A source-only unnumbered grip stays available for search/reverse lookup without an invented number or visible Default control. Web export blob 2907e1aae14b5690c37f712cbc71607392b560bc from canonical source 7df3269, 433 labels, 692 exact shapes, 1,876 slots; 590 source slots withheld for review, broader Music acceptance pending. No public release or production changes.

## Local test

From the app clone root, after checking status and fetching the pinned feature commit:

```sh
git rev-parse HEAD
bash scripts/prepare_brand_assets.sh
bash scripts/check_bidirectional_chords.sh
open ios/TuCuatroChords.xcodeproj
```

Run on iPhone simulator with Cmd+R. Script validates bundle blob, strict parsing, round trips, unified state, unsigned simulator compile, exact packaged bytes and bundle identifier. It is not an interactive or physical-device test.

| Case | Expected |
|---|---|
| Search D, select 1st | 0.0.0.3; no mode selector, no Default button |
| Tap B fret 1 directly | D7 0.0.0.1; same card, updated name |
| Clear and tap D2, F#3, B2 | A 0.2.3.2; first position indicated |
| Select A 5th then search A again | 4.2.3.5, then 0.2.3.2; no stale custom state |
| Bdim 1st | 2.3.5.3 with actual fret 5, not clamped |
| C#dim 1st | 4.2.1.x with explicit mute; alias Dbdim; open B -> unknown |
| Retap selected fret | Opens same string; different fret replaces |
| Clear | All four strings open, no stale label |
| Higher/lower fret arrows | Absolute numbers; preserve selected offscreen frets |
| Source-only Am9 | No fake numbered slot or Default button |
| Dim7 aliases | All exact matches visible; selected alias preferred |
| Cold offline, legacy cache | Exact bundled data, no legacy fallback |
| Cuatro-first visual direction | No instrument dropdown; original white mark, warm subtle cuatro curves/four strings, orange flourish, cream traditional editable diagram; no second mode |
| Narrow/large screens, VoiceOver | Reachable open/mute/fret cells, state, labels; no overlap |
| A7 to A7M (0.2.1.2 -> 0.2.2.2), unknown, long aliases | Diagram top stays at the same y coordinate within the same fret window; one alias/status row, horizontally scrollable if needed; no repeated instrument name |

Record exact SHA, Xcode and simulator OS, output and screenshot. Music review, all manual gates and physical device acceptance remain separate from source checks. No signing, archive, paid CI or App Store upload.

## Approved visual concept 2 — Dec 1

- Compare the warm dark layout with founder-selected second concept. Native vector motif is decorative and low contrast; original approved logo retained, not the generated reinterpretation. No flags or new brand palette.
- Test English and Spanish (Xcode Edit Scheme → Run → Options → App Language Spanish, then English). Search, positions, clear, open/mute, unknown, alias/status and VoiceOver strings localized; chord symbols and numeric source slots unchanged.
- Verify 44pt fret-cell height, open/mute hit rows, all positions and Clear reachable, portrait small phones/iPhone 18 Pro/iPad and large text; no alias-driven board shift at fixed fret window. Scrolling remains available on smaller screens. Verify clean build and packaged localization; no new generated image assets.
