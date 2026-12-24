# 7 — Founder-attended checklist: TuCuatro Chords Finder 1.1 (16), ASC 6816703857

One session on Adrián's Mac, iPhone and App Store Connect. It covers the open #368 checks. **Stop before submitting.** Nothing here authorizes submission, release, a new upload, pricing or account changes.

Release source: `mobile/bidirectional-chords` @ `a38f909`. Package: this folder.

## Step 1 — Device check (iPhone)

- [ ] Open TestFlight on the iPhone and note the installed **version and build** of TuCuatro Chords. Expected: **1.1 (16)**. Also note the iOS version.
- [ ] Open the app. Check the launch screen shows the white TuCuatro headstock centered on the dark background, then the same mark briefly, then the header with the mark and "TuCuatro Chords".
- [ ] Check the Home Screen icon: warm cream background, near-black headstock.
- [ ] With the phone offline (Airplane Mode), search **D** (shows `0.0.0.3`), tap B-string fret 1 (shows **D7**), and switch a numbered position. Lookup must work offline.
- [ ] Tap **Privacy Policy** at the bottom. It should open https://tucuatro.com/privacy-policy/ in the browser. Note which address the page shows.
- [ ] Switch the iPhone language to Spanish and confirm the interface shows "Buscar acorde", "POSICIONES" and "Política de privacidad".

## Step 2 — Mac / Xcode archive check (read-only; preserve the archive)

- [ ] In the clone: `git rev-parse HEAD` → expect `a38f90991325c1576eec13f15445e147c20c3b01`; `git status --short` → note any local changes, do not discard.
- [ ] `bash scripts/prepare_brand_assets.sh`, then run the verification and `shasum -a 256` commands in [01-icons-launch-branding.md](01-icons-launch-branding.md). Record the seven checksums.
- [ ] Xcode > Window > Organizer > Archives: select the existing **Dec 1, 6:58 PM, 1.1 (16)** archive. **Do not** create a new archive, upload, validate-and-distribute, export for submission, or delete anything.
- [ ] Record provenance: Show in Finder, archive name and date; from the archive's `Info.plist`, the application properties (version 1.1, build 16, bundle `com.tucuatro.chords`).
- [ ] Record SDK/toolchain: `DTSDKName`, `DTXcode`/`DTXcodeBuild` and `MinimumOSVersion` from the archived app's `Info.plist` (target minimum is iOS 16.0).
- [ ] Record signature: in Organizer, the signing identity/team shown for the archive (corporate team), or `codesign -dv --verbose=2 "<archive>/Products/Applications/TuCuatroChords.app"` read-only.
- [ ] If the existing archive verifier tools are available (mind repo `tools/check_chords_archive*.py`), run them read-only on this archive and keep their outputs.
- [ ] Build number: the committed project still says 12; this is expected and explained in [02-build-parity.md](02-build-parity.md). Do not change it for this release.
- [ ] iOS 16 runtime: if no compatible iOS 16 device or route is already available, record **iOS 16 runtime NOT TESTED**.

## Step 3 — Privacy Policy and Support URL (after Adrián approves Web's #436 change)

- [ ] Confirm Web's #436 address fix is live: https://tucuatro.com/privacy-policy/ shows **150 Elgin Street, 15th Floor** and no "8th Floor" or "Unit 441", as a logged-out visitor, in English and Spanish.
- [ ] Confirm the Support URL: Web's tucuatro.com support/contact section if approved, otherwise https://store.tucuatro.com/policies/contact-information. It must show contact details. See [05-privacy-support-urls.md](05-privacy-support-urls.md).
- [ ] If the privacy address is still old, stop here and report; do not submit with the outdated address unless Adrián decides otherwise.

## Step 4 — App Store Connect 6816703857: listing, privacy, age rating, review notes

- [ ] Open Apps > TuCuatro Chords Finder (6816703857) > iOS version **1.1**. Record the current status, attached build and existing text/screenshots.
- [ ] Confirm build **1.1 (16)** is attached (it was attached on Dec 1 per founder screenshot). Do not upload a new build.
- [ ] English (Canada): paste name, subtitle, promotional text, description, keywords and What's New from [03-app-store-listing-en-es.md](03-app-store-listing-en-es.md) / [`listing/en-CA-*.txt`](listing/).
- [ ] Add Spanish (Mexico) if missing; paste [`listing/es-MX-*.txt`](listing/).
- [ ] Categories: Primary **Music**, Secondary **Education**.
- [ ] Privacy Policy URL: https://tucuatro.com/privacy-policy/ . Support URL: the one confirmed in Step 3. Set both for each localization.
- [ ] App Privacy: confirm **Data Not Collected** (see [06](06-app-privacy-age-rating-review-notes.md)).
- [ ] Age rating: confirm **4+**; complete the updated questionnaire if App Store Connect requests it.
- [ ] App Review Information: sign-in required **No**; paste the review notes from [06](06-app-privacy-age-rating-review-notes.md).
- [ ] Release option: keep **manually release this version** unless Adrián chooses otherwise.
- [ ] Mainland China availability: Adrián decides whether to exclude it while ICP is unresolved.

## Step 5 — Screenshots

- [ ] Capture the shots in [04-screenshots-spec.md](04-screenshots-spec.md): iPhone Dynamic Island large (1320 × 2868 or 1290 × 2796) and 13-inch iPad (2064 × 2752 or 2048 × 2732), English; Spanish if time allows.
- [ ] Check sizes and no alpha (`sips -g pixelWidth -g pixelHeight -g hasAlpha <file>`).
- [ ] Upload them to the matching device tabs and localizations, replacing any older screenshots that show the multi-instrument design.

## Step 6 — Final review and go/no-go

- [ ] Review the product page preview in English and Spanish: text, screenshots, icon, URLs.
- [ ] Confirm Steps 1–5 results are recorded, including anything marked NOT TESTED.
- [ ] **STOP. Do not click "Add for Review" / "Submit for Review".** Adrián makes the explicit go/no-go submission decision.
