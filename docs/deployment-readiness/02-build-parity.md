# 2 — Build number parity: repository says 12, release candidate is 1.1 (16)

## Verified facts

| Fact | Evidence |
|---|---|
| `CURRENT_PROJECT_VERSION = 12` in both Debug and Release target settings | `ios/TuCuatroChords.xcodeproj/project.pbxproj` @ `a38f909` |
| `MARKETING_VERSION = 1.1` | same file |
| No `Info.plist` is committed; it is generated (`GENERATE_INFOPLIST_FILE = YES`), so `CFBundleVersion` comes from `CURRENT_PROJECT_VERSION` unless overridden on the Xcode command line or locally | same file |
| The committed value 12 was last set on Oct 1, 2026 (`6500afa` "Bump Chords standardized splash candidate to build 12") and was never changed in later commits on this branch | `git log -G CURRENT_PROJECT_VERSION` |
| `a38f909` (Dec 1, 17:40 ET) adds only the localized privacy link: `ContentView.swift`, `Localizable.xcstrings`, `BIDIRECTIONAL_CHORDS_QA.md` | `git show --stat a38f909` |
| Build 16 was made locally from `a38f909`: Mobile's #368 handoff told the founder to pull `a38f909`, set Build 16 if unused, and archive | #368, Dec 1 |
| Founder screenshots confirmed **version 1.1 Build 16 attached** in ASC 6816703857, Prepare for Submission, manual release, 4+ rating | #368, Dec 1, 19:11 ET |
| Dec 17 founder screenshots: Xcode shows version 1.1, **local build 16**; Organizer shows the Dec 1 1.1 (16) archive marked "Uploaded to Apple"; Finder shows the Dec 1 6:58 PM `.xcarchive` | mind note `.mind/2026-12-17-chords-attended-xcode-settings.md` (agent-tucuatro-mobile-apps) |
| Mind record: "tracked build12 (local Build16 override required)" | #368, Dec 15 |

**Conclusion:** the release candidate is **TuCuatro Chords Finder 1.1 (16)**, built on the founder's Mac from source commit `a38f909` with the build number overridden locally to 16. The committed `project.pbxproj` still says 12 because that local override was never committed. The archive's archive-time source SHA, signature and SDK have **not** been inspected yet (founder-attended, checklist step 2).

## Decision: keep `a38f909` unchanged; do not bump `CURRENT_PROJECT_VERSION` to 16

- The uploaded Build 16 binary was produced from `a38f909`. Keeping `a38f909` as the branch tip means the documented release source is exactly the commit the archive was built from. Any commit that changes `project.pbxproj` would move the branch tip away from that source, so a later "build from branch HEAD" would no longer be the archived source.
- Build 16 has already been uploaded to Apple. Re-archiving as 16 is neither needed nor possible for a new upload (Apple requires a higher build number for a new upload of the same version).
- Nothing in the App Store listing depends on the committed build number.

This package therefore changes **documentation only**. No Swift, storyboard, asset catalog or Xcode project file is modified.

## When to bump, if a fresh archive is ever needed

Only if Adrián decides the existing Build 16 archive cannot be used (for example, provenance/signature check fails, or Apple rejects it):

1. Get Adrián's explicit approval for a new archive and upload.
2. Set `CURRENT_PROJECT_VERSION` to the next unused number above every build already uploaded for `com.tucuatro.chords` (16 is uploaded; 14 and 15 were uploaded earlier per #368). **17** is the expected next number, but confirm in App Store Connect > TestFlight/Build list first.
3. Commit that change on `mobile/bidirectional-chords` and record the new commit as the new release source.
4. Optionally also commit the generated brand PNGs at that time (see item 1).

## Record for App Store Connect

- Version to submit: **1.1** with build **1.1 (16)** (already attached on Dec 1 per founder screenshot; re-confirm in the attended session).
- Source: `a38f90991325c1576eec13f15445e147c20c3b01`.
- Bundled library: Git blob `2907e1aae14b5690c37f712cbc71607392b560bc` (verified unchanged at `a38f909` on Dec 24).
