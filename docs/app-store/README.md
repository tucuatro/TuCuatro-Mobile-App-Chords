# TuCuatro Chords Finder 1.2 — App Store update package

Prepared Dec 30, 2026 for the next App Store update of **TuCuatro Chords Finder** (Apple ID **6816703857**, bundle `com.tucuatro.chords`).

This package prepares source, App Privacy answers, What's New text, App Review notes, and a draft privacy-policy update. It is **not** approval to archive, upload, submit, publish privacy-label changes, or edit the live website.

| Field | Value |
|---|---|
| Live version (documented) | **1.1 (16)** from `mobile/bidirectional-chords` |
| Committed project values before this update | `MARKETING_VERSION = 1.1`, `CURRENT_PROJECT_VERSION = 12` in `ios/TuCuatroChords.xcodeproj/project.pbxproj` |
| This update | **1.2 (17)** |
| Xcode project | `ios/TuCuatroChords.xcodeproj` |
| Analytics | Microsoft Clarity iOS SDK, project ID `100yc61e0u1` |
| Founder request | Adrián Toro, Dec 29, 2026: see how the first users use the app |

## Contents

| Item | File |
|---|---|
| App Privacy answers for Adrián's approval | [app-privacy.md](app-privacy.md) |
| What's New, English and Spanish | [whats-new.md](whats-new.md) |
| App Review notes, including Guideline 2.1 | [review-notes.md](review-notes.md) |
| Draft privacy policy covering every TuCuatro App Store app | [privacy-policy-draft.md](privacy-policy-draft.md) |

## What changed in the app

- Microsoft Clarity is added with Swift Package Manager (`https://github.com/microsoft/clarity-apps`, product `Clarity`, Up to Next Major from `4.1.2`).
- Clarity starts on the main thread in the SwiftUI `App` initializer with `ClarityConfig(projectId:)`.
- Initialization is skipped during unit and UI tests.
- Release builds keep Clarity's default log level (`none`).
- No consent prompt and no `ClaritySDK.consent` call (founder decision).
- No `setCustomUserId` and no personal data in tags or events.
- The chord-search `TextField` and its search bar are masked with `.clarityMask()`.
- The repository still has no app-level `PrivacyInfo.xcprivacy`. Clarity's xcframework ships its own manifest.

## macOS verification (Dec 29, 2026, about 10:09 PM ET)

Verified on a macOS worker with Xcode 27.2 and an iPhone simulator running iOS 27.2:

- Clarity resolved to 4.1.2 (`9cafe2f85279abd65d24c9346d96ecdc30bc8bb3`)
- Debug and Release unsigned simulator builds succeeded
- `bash scripts/check_bidirectional_chords.sh` passed
- Built apps are 1.2 (17), bundle `com.tucuatro.chords`
- Built apps contain `Frameworks/Clarity.framework/PrivacyInfo.xcprivacy`
- A normal simulator launch fetched `https://www.clarity.ms/tag/mobile/100yc61e0u1` and uploaded session `2y0el0` successfully

Exact iOS 16 runtime, physical-device QA, App Store Connect, and the Clarity dashboard were not checked here.

## Out of scope for this package

- Signing, archive, TestFlight upload, App Store submission
- Editing App Store Connect
- Editing live pages on tucuatro.com
