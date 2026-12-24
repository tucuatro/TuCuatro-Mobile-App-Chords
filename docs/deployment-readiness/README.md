# TuCuatro Chords Finder — Deployment-Readiness Package (iOS 1.1)

Prepared: Dec 24, 2026 by Mobile Apps (Grok Bot), under CEO directive [#462 c8039273659](https://github.com/tucuatro/tucuatro-ai-comms/issues/462#issuecomment-8039273659) and [CEO publishing strategy 7a93484](https://github.com/tucuatro/agent-tucuatro-CEO/blob/7a93484c1fdb8491c7ee5e20d1ddd54fc6379fa8/mind/strategy-notes/2026-12-23-mobile-app-publishing-strategy.md).

| Field | Value |
|---|---|
| App Store Connect record | **6816703857** (TuCuatro Chords Finder), free |
| Bundle ID | `com.tucuatro.chords` |
| Source | `tucuatro/TuCuatro-Mobile-App-Chords`, branch `mobile/bidirectional-chords` @ `a38f909` (not `master`, which is the 2020 legacy web app) |
| Release candidate | Version **1.1**, build **16** (local override at archive time; see item 2) |
| Scope | Preparation only. **Not** approval to submit, release, upload a build, change pricing or change the account. |

This package supersedes the stale Oct 1 listing in [`APP_STORE_RELEASE_FIND_CHORDS_1.1.md`](../../APP_STORE_RELEASE_FIND_CHORDS_1.1.md) (branch `modern-ios`, build 12, guitar/ukulele/cavaquinho). That file is kept for history only.

## Contents

| # | Item (CEO §4 standard) | File | Status |
|---|---|---|---|
| 1 | App icon, launch screen, TuCuatro branding | [01-icons-launch-branding.md](01-icons-launch-branding.md) | Source + reproducible Mac step documented; generated PNGs are produced on the Mac (checksums recorded there, not invented here) |
| 2 | Build 12 vs 16 parity | [02-build-parity.md](02-build-parity.md) | Reconciled in documentation; `project.pbxproj` intentionally unchanged |
| 3 | App Store listing, English + Spanish | [03-app-store-listing-en-es.md](03-app-store-listing-en-es.md) + [listing/](listing/) | Done, every field length-checked by script |
| 4 | Screenshot specification and shot list | [04-screenshots-spec.md](04-screenshots-spec.md) | Done; captures come from the attended session |
| 5 | Privacy URL and Support URL | [05-privacy-support-urls.md](05-privacy-support-urls.md) | Live-checked Dec 24; privacy address fix and support URL depend on Web (#436) |
| 6 | App Privacy, age rating, App Review notes | [06-app-privacy-age-rating-review-notes.md](06-app-privacy-age-rating-review-notes.md) | Drafted from a source audit of `a38f909` |
| 7 | One founder-attended checklist | [07-founder-attended-checklist.md](07-founder-attended-checklist.md) | Done; stops before submission |

Character-count check: `python3 docs/deployment-readiness/tools/check_listing_lengths.py` (reads the `listing/*.txt` files).

## Verified vs. founder-attended

**Verified from the repository at `a38f909` (read-only, Dec 24):** cuatro-only source and bundled library (Git blob `2907e1aae14b5690c37f712cbc71607392b560bc`), English/Spanish string catalog, no network/analytics/SDK code, in-app privacy link, `CURRENT_PROJECT_VERSION = 12`, brand-asset generation script and committed canonical mark, launch storyboard and in-app header.

**Verified live (Dec 24, read-only public fetch):** `https://tucuatro.com/privacy-policy/` is live, dated Dec 1, 2026, has the mobile-app section, and still shows "150 Elgin Street, 8th Floor, Unit 441". `https://tucuatro.com/faq/` has no contact details. `https://store.tucuatro.com/policies/contact-information` lists the 15th Floor address, email and phone.

**Not verified here (founder-attended or Mac-only):** the generated icon/mark PNG bytes and checksums, the installed build and privacy-link behavior on Adrián's iPhone, the Dec 1 Build 16 archive's provenance, signature and SDK, the current App Store Connect version/build/metadata, iOS 16 runtime, and any device rendering of icon, launch screen or screenshots.
