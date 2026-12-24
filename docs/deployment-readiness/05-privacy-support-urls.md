# 5 — Privacy Policy URL and Support URL

Read-only public checks on **Dec 24, 2026, about 11:45 AM ET**. Direct `curl` from the build box received HTTP 403 Cloudflare challenge pages, so the pages were read through a public web fetch. Mobile did not and will not edit the website.

## 5.1 Live results

| URL | Live? | What it shows | Verdict |
|---|---|---|---|
| https://tucuatro.com/privacy-policy/ (in-app link and Privacy Policy URL) | Yes | "Last updated: December 1, 2026". Covers mobile apps, with section "2. Mobile applications › TuCuatro Chords / Find Chords (offline iOS chord library)" describing on-device lookup, no account, no ads or tracking SDKs. Contact block: "TuCuatro Corp. Attention: Privacy Compliance Officer **150 Elgin Street, 8th Floor, Unit 441** Ottawa, ON K2P 1L4 Canada". | **Content OK for the app; address outdated.** Current mailing address is 150 Elgin Street, 15th Floor, Ottawa, ON K2P 1L4. |
| https://tucuatro.com/faq/ (Support URL in the Oct 1 package) | Yes | "Frequently Asked Questions About the Cuatro Instrument". No email, phone, contact or support details anywhere in the page text. | **Not suitable as the Support URL.** |
| https://store.tucuatro.com/policies/contact-information (fallback candidate) | Yes | "Contact Information": TuCuatro Corp., customer support tucuatrodigital@gmail.com, "TuCuatro Corp., 150 Elgin Street, 15th Floor, Ottawa, ON, K2P 1L4, Canada", phone +1 (613) 416-3412, info@tucuatro.com. Store-oriented text (orders, shipping, returns). | Usable fallback: it offers contact details and the current address. |
| tucuatro.com/contact/, /contact-us/, /support/, /contacto/ | No page found | WordPress REST lookup by slug returned no pages; site search found no dedicated contact page. | No existing tucuatro.com contact page to reuse. |

In-app implementation (verified in `ContentView.swift` @ `a38f909`): a "Privacy Policy" / "Política de privacidad" link at the bottom of the screen opens `https://tucuatro.com/privacy-policy/` only when tapped. Chord lookup stays offline.

## 5.2 Dependency: #436 (Web lane, coordinated by Chief of Staff)

[#436 c8039578238](https://github.com/tucuatro/tucuatro-ai-comms/issues/436#issuecomment-8039578238) (Chief of Staff, Dec 24, 11:32 AM ET) asks Web to:
1. prepare a minimal **address-only** draft/diff for `privacy-policy/`, changing "8th Floor, Unit 441" to **15th Floor**, and keeping the English and Spanish mobile privacy disclosures unchanged;
2. confirm an existing app-support contact URL, or stage a minimal support contact section draft;
3. make **no live edit before Adrián's GO**. Target: Dec 24, 3:00 PM ET.

Exact address replacement for Web (for reference):
- From: `150 Elgin Street, 8th Floor, Unit 441`
- To: `150 Elgin Street, 15th Floor`

## 5.3 Support URL recommendation

1. **Preferred:** a tucuatro.com support/contact section that shows a contact email (and optionally phone), for example a short "App support" contact block added to `https://tucuatro.com/faq/` or a new `https://tucuatro.com/support/` page. This keeps support on the main website and matches the privacy policy domain. It needs a Web change and Adrián's approval.
2. **Fallback, if no website change is approved before submission:** `https://store.tucuatro.com/policies/contact-information`. It is live and shows support email, phone and the current 15th Floor address. Downside: it is written for store orders.
3. **Do not use** `https://tucuatro.com/faq/` unchanged: it has no contact information.

The final choice belongs to Adrián, informed by Web's #436 draft.

## 5.4 Before submission (attended)

- Re-open `https://tucuatro.com/privacy-policy/` as a normal guest (not logged in) and confirm it shows **15th Floor** and no "8th Floor" / "Unit 441", in both English and Spanish sections.
- Confirm the chosen Support URL is live and shows contact details.
- Enter both URLs in App Store Connect 6816703857 for English and Spanish.
