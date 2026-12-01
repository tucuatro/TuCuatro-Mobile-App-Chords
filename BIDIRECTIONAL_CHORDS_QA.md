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
| Optional fret range menu | No large arrow bar; choose lower/higher frets below board, preserve absolute selected frets; Show selected frets reframes without changing the grip |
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

## Search and fret-navigation simplification — Dec 1

- Tap Search chords: opaque full-screen finder, immediately scroll all 433 names to the end without a keyboard. Tap search field to type; scroll filtered matches, clear search, select an item or Done. Test mouse wheel/trackpad and device touch, keyboard dismissal on drag, and VoiceOver. No auto-focus or medium-detent gesture conflict.
- Search/select any numbered position: automatically show its full absolute fret span, including the 43 grips spanning more than four frets; no large arrows or duplicate position heading. Manual fret range menu and clear remain below diagram. Reframe an offscreen grip with Show selected frets and verify all four string states are unchanged.
- Before evaluating the appearance, verify local HEAD matches the new feature commit; stop the old running app, clean build folder and Run. The Dec 1 search feedback screenshot still showed a previous instrument dropdown and subtitle, not the approved concept-2 UI; exact installed revision was unverified.

## Build 13 physical feedback — visual refinement

- Founder reported TestFlight 1.1 (13) working on iPhone 15 Pro; the upload-success receipt and physical-device report precede this UI-only candidate. The previously tested source 28606e6 remains recoverable.
- Header: logo and title with integrated, noninteractive Venezuelan Cuatro subtitle; search is separated by breathing space. Chord name and short aliases centered; long aliases scroll horizontally in one fixed-height row. Compare known/unknown and A7/A7M for stable board y-coordinate at the same fret range.
- Open and mute markers: selected symbols sit on a visible 28pt neutral-grey disc, inactive symbols remain light, fretted dots stay orange. Test transitions and VoiceOver selected traits; 44pt hit regions and four string states unchanged.
- Unknown grip: Not Found / No encontrado, with smaller title in the same reserved height and explanatory no-match detail; no stale chord or false claim of musical invalidity. No visible offline QA / canonical-qa footer; internal pinned catalog provenance remains intact. Actual new simulator and device layout checks required.

## Public-release privacy link — Build 16 candidate

- Founder approved the minimal compliance change on Dec 1. Privacy Policy / Política de privacidad appears below the main content, centered, underlined, with a minimum 44pt tap target; it remains reachable even if the library fails to load. No new settings screen, telemetry, remote catalog update or background requests.
- In English and Spanish, verify the link is visible/reachable on compact iPhone and iPad, VoiceOver announces it as a link, and tapping opens https://tucuatro.com/privacy-policy/ in the system browser. Returning to the app should preserve the selected fingering while the process remains active. In airplane mode, chord search/recognition/positions still work and no network error blocks the app; the external website itself requires connectivity.
- Web/Content must confirm the published policy covers this native app and actual data practices. Existing website cookie/analytics practices are separate; no claim of policy completion before verification. The screenshot set may be retained only if representative of the final app; refresh if necessary.
- Run the existing exact preflight and manual smoke checks; confirm signed archive version 1.1 with next unused build number (expected 16), same bundle/team, normal App Store Connect distribution. App Review and public release remain separate decisions.
