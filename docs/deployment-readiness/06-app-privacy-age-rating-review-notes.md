# 6 — App Privacy, age rating and App Review notes (drafts for App Store Connect)

Based on a read-only source audit of `mobile/bidirectional-chords` @ `a38f909` on Dec 24, 2026. The compiled Build 16 binary was not inspected here.

## 6.1 Code audit (verified from source)

| Check | Result | Evidence |
|---|---|---|
| Source files | 5 Swift files: `TuCuatroChordsApp.swift`, `ContentView.swift`, `ChordModels.swift`, `ChordStore.swift`, `ExactFingering.swift` | `ios/TuCuatroChordsApp/` |
| Imports | Apple frameworks only: `SwiftUI`, `Foundation`, `Combine`, `CryptoKit` | `rg '^import' ios` |
| Network | **None.** No `URLSession`, no `Network` import, no remote fetch. `ChordStore` reads only the bundled `chords-bundled.json` and checks its Git blob hash (`2907e1a…`) with CryptoKit SHA-1. `refresh()` makes no request. | `ChordStore.swift` |
| Only URL in the app | `https://tucuatro.com/privacy-policy/`, opened with SwiftUI `Link` only when the user taps it (opens the system browser) | `ContentView.swift` `privacyPolicyLink` |
| Analytics, crash reporting, ads, tracking SDKs | **None.** No third-party packages (no Swift Package references in `project.pbxproj`). | project file |
| Accounts / login / purchases | None | source |
| Permissions (microphone, camera, location, contacts, photos, tracking) | None requested; no usage-description keys in build settings | `project.pbxproj` |
| Local storage of user data | None. No `UserDefaults`, `@AppStorage` or file writes; state lives in memory only. | source |
| Audio | None | source |
| Privacy manifest | No `PrivacyInfo.xcprivacy` in the repo. The app uses no listed required-reason API in source, so none is expected to be required; the archive check can confirm whether Apple reports a manifest warning. | file listing |
| Encryption | `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO` | `project.pbxproj` |
| Offline | Fully offline chord lookup; library bundled | `ChordStore.swift` |

## 6.2 App Privacy answers (draft)

- **Do you or your third-party partners collect data from this app?** → **No, we do not collect data from this app.** The label then shows **Data Not Collected**.
- Tracking: none.
- Privacy Policy URL: `https://tucuatro.com/privacy-policy/`.

History: on Dec 1 the inherited label showed "Other Diagnostic Data / Not Linked to You / App Functionality" (#368). The founder later confirmed the privacy label was published, and the label was to be "Data Not Collected" if TuCuatro does not collect diagnostics, including diagnostics from Apple's services. In the attended session, read the current published label. If it still lists diagnostic data, change it to **Data Not Collected** only if Adrián confirms TuCuatro does not collect any diagnostic data. Publishing a privacy label change is Adrián's action.

## 6.3 Age rating answers (draft)

Expected result: **4+** (a founder screenshot on Dec 1 showed 4+ on the 1.1 page).

| Question group | Answer |
|---|---|
| In-app controls: parental controls, age assurance | None / No |
| Capabilities: unrestricted web access | **No** (the app has no browser; the single privacy link opens the system browser) |
| Capabilities: user-generated content, messaging and chat, advertising | None / No |
| Mature themes, medical or treatment information, sexuality or nudity, violence, horror, guns or weapons, gambling, contests, alcohol/tobacco/drug use | None |
| Made for Kids | No |

Regional note from #368 (Dec 1): founder screenshots showed availability in 175 countries/regions, China mainland security/AIGC declarations "Active", and ICP setup with no filing number. Mobile recommended that Adrián consider **excluding mainland China** from the initial launch instead of making unverified ICP declarations. This is Adrián's territory decision; no change is proposed by Mobile.

Age-rating questionnaire: #368 noted Apple's notice that updated age-rating answers were due by Jan 15, 2027 for existing apps. Complete the questionnaire truthfully in the attended session if App Store Connect asks for it.

## 6.4 App Review notes (draft, paste into "Notes" under App Review Information)

```text
TuCuatro Chords Finder is an offline chord reference for the Venezuelan cuatro (four strings, re-entrant tuning A-D-F#-B).

How to review:
- Search chords: tap "Search chords", choose a chord (for example A or D) to see its diagram and numbered positions.
- Inverse finder: tap any fret, open string (○) or mute (×) on the diagram; the chord name updates to match the fingering. Tap "Clear" to reset.
- Positions: tap the numbered position chips (1st, 2nd, ...) to see other ways to play the same chord.

No account or login is required; there is no demo account. The app works fully offline, has no ads, no in-app purchases and no analytics or tracking. The "Privacy Policy" link at the bottom of the screen opens https://tucuatro.com/privacy-policy/ in the browser only when tapped.

The interface is in English or Spanish, following the device language.

Contact: see the Support URL on this page.
```

Internal note, **not** for the review notes: on Dec 1 the founder explicitly decided to keep the pitch-correct A#add9/Bbadd9 1st position `1.3.6.3` for the initial release and to revisit its ergonomics in a later improvement (#368). That decision stands; no catalog change is needed.

Sign-in required: **No**.
