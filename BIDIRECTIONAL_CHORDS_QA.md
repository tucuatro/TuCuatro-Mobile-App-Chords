# Bidirectional Chords — private feature acceptance (#368)

Source branch: `mobile/bidirectional-chords` in this existing app repository. No release, archive/upload, signing changes, paid CI or public web deployment is authorized by this checklist. This is a deliberately bounded 24-shape Venezuelan Cuatro library, not the historical full multi-instrument catalog. Exact snapshot blob `056c6d0a964c5fa7749a01615a3565776b5ff173`; Web corrected provenance; Music final exact-hash acceptance remains pending unless the original #368 thread records it.

## Repeatable local gates

From the feature checkout (do not overwrite a dirty working tree):

```sh
git fetch origin mobile/bidirectional-chords
git switch mobile/bidirectional-chords  # if already present locally
git pull --ff-only origin mobile/bidirectional-chords
git rev-parse HEAD
bash scripts/check_bidirectional_chords.sh --source-only
bash scripts/check_bidirectional_chords.sh
open ios/TuCuatroChords.xcodeproj
```

For a new local branch use `git switch --track origin/mobile/bidirectional-chords` instead of the switch/pull above. Record the actual HEAD and Xcode version. The script validates exact bytes, runs two real Swift test executables, then on a compatible Mac builds the existing target `TuCuatroChords` for iOS Simulator with signing disabled and checks the packaged JSON and unchanged bundle ID. No network or device install occurs in the script. Existing project format objectVersion 90 / target deployment iOS 16.0; exact installed Xcode support is not yet verified. An unsigned simulator compile does not prove a signed physical-device run or App Store readiness.

## Manual acceptance (all pending actual Apple execution)

| Case | Expected |
|---|---|
| Cold install, airplane mode | reviewed library available, scope footer; no generic A fallback |
| Default Bdim/explicit 1st | A/D/F#/B physical order; 2.3.5.3, actual F# fret 5; no clamp |
| Inverse Bdim | open/mute/fret tap updates one string; matches Bdim |
| Inverse 4.2.1.x | C#dim/Dbdim names, B explicitly muted; open B makes unknown |
| Same-string retap / two frets | retap pressed fret opens; different fret replaces, never duplicates |
| Symmetric dim7/aug | all source-approved aliases below board; no guessed unique root |
| D#dim7 or F#dim7 | default and 3rd = 0.1.0.1, 1st = 3.4.3.4 |
| Unknown / all muted | Custom shape / not found; no substitute |
| Mode continuity | edit inverse, switch to name then back unchanged -> edits retained; select different chord or position -> reseed from selected shape |
| Fret range | lower/higher from offset seed; upper window ends at 24, selected offscreen fret still named in header |
| 320/390pt portrait, landscape, iPad | reachable board/results; horizontal scroll where required, no clipped controls; touch target minimum 44pt |
| VoiceOver and large text | string/open/mute/fret and selected state announced; result readable; use device evidence |
| Legacy-cache upgrade / offline / unavailable | old cache ignored, exact bundled snapshot admitted; invalid/missing bundle fails closed; refresh does not attempt untrusted remote update |
| Other instruments | unavailable in reviewed scope, no fabricated 4/6-string data |

Capture source SHA, actual build result, simulator/device OS and model, relevant screenshots or video, and each PASS/FAIL. Report precise error, first failing line and next owner if blocked. Keep private data and signing identifiers out of shared evidence. Chief coordinates available authorized Mac/device route; Mobile owns repairs and actual technical acceptance; Music final snapshot provenance and Web adapter review remain independent gates. Do not merge to modern-ios or publish based solely on source tests.
