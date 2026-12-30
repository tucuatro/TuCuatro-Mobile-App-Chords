# App Privacy answers for TuCuatro Chords Finder 1.2

**For Adrián's approval.** Do not publish these answers in App Store Connect until Adrián approves them.

App: TuCuatro Chords Finder  
Apple ID: 6816703857  
Bundle ID: `com.tucuatro.chords`  
Version: 1.2 (17)  
Prepared: Dec 30, 2026

## Source audit of this update

Checked against `ios/TuCuatroChordsApp/` and `ios/TuCuatroChords.xcodeproj/project.pbxproj` on this branch:

| Check | Result |
|---|---|
| Account, login, purchases, ads | None |
| Location permission | None. The app does not call Core Location. |
| Tracking / ATT | None. No `ATTrackingManager`, no IDFA use. |
| App network besides Clarity | None. Chord lookup still reads only the bundled `chords-bundled.json`. The Privacy Policy link opens the system browser only when tapped. |
| User-typed content | One search field in the chord picker. It is masked with `.clarityMask()`. Search text stays on device except as a masked placeholder in Clarity recordings. |
| Custom Clarity user IDs, tags, or events | None. The app does not call `setCustomUserId`, `setCustomTag`, or `sendCustomEvent`. |
| App-level `PrivacyInfo.xcprivacy` | None in the repository, same as 1.1. This update keeps that state. |
| Clarity privacy manifest | Verified in the built Debug and Release simulator apps at `TuCuatroChords.app/Frameworks/Clarity.framework/PrivacyInfo.xcprivacy`, and in the Clarity 4.1.2 xcframework. `NSPrivacyTracking` is false. Collected types: User ID (App Functionality), Product Interaction (Analytics), Other Usage Data (Analytics). All three are not linked and not used for tracking. Required-reason APIs: File Timestamp `C617.1`, UserDefaults `CA92.1`. |

Microsoft's public App Store questionnaire page (last updated Feb 19, 2025) also lists **Coarse Location** from IP and **Performance Data**. Those rows are included below so the label matches Clarity's documented collection, even when a given xcframework manifest lists a shorter set.

## App Store Connect answers

**Do you or your third-party partners collect data from this app?**  
Yes.

**Used for tracking?**  
No. Nothing in this app is used to track users across apps or websites owned by other companies. No App Tracking Transparency prompt is required.

### Data types to declare

| Category | Data type | Purpose | Linked to the user | Used for tracking | Why |
|---|---|---|---|---|---|
| Usage Data | Product Interaction | Analytics | No | No | Clarity records taps, screens, and session interaction so TuCuatro can see how people use the chord finder. |
| Usage Data | Other Usage Data | Analytics | No | No | Clarity's privacy manifest lists Other Usage Data for session analytics. |
| Identifiers | User ID | App Functionality, Analytics | No | No | Clarity assigns a random installation/user identifier so sessions can be grouped. The app does not set a custom user ID and does not collect names, emails, or accounts. The 4.1.2 manifest lists App Functionality only; Analytics is included here for Adrián's approval because the identifier is used to group analytics sessions. |
| Diagnostics | Crash Data | Analytics | No | No | Included for Adrián's approval for this update. The 4.1.2 privacy manifest does not list Crash Data. |
| Diagnostics | Performance Data | Analytics | No | No | Microsoft's older Clarity App Store guidance says the SDK collects performance data. The 4.1.2 privacy manifest does not list Performance Data. Include this row only if Adrián wants the label to follow that guidance. |
| Location | Coarse Location | Analytics | No | No | Included because Clarity reports country/region. The app does not request location permission. The 4.1.2 privacy manifest does not list Coarse Location. |

### Data types not collected by this app

Contact Info, Health & Fitness, Financial Info, Precise Location, Sensitive Info, Contacts, User Content, Browsing History, Search History, Device ID, Purchases, Advertising Data, Other Diagnostic Data, and Other Data Types.

Search History is **No**: the chord search text is used only on device to filter the bundled library. It is not sent to TuCuatro as a search-history record. Clarity masking replaces the typed text in session capture.

## Previous 1.1 label

Version 1.1 was prepared as **Data Not Collected**. Version 1.2 adds Microsoft Clarity, so the published label must change after Adrián approves the answers above.

## Privacy Policy URL

Keep `https://tucuatro.com/privacy-policy/`. The live page still describes the 1.1 offline app. A draft policy that covers every TuCuatro App Store app, including Clarity, is in [privacy-policy-draft.md](privacy-policy-draft.md). Do not treat that draft as published.
