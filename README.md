# SOVEREIGN for iPhone

Native SwiftUI app for [SOVEREIGN](https://sovereignpoints.com) — *The art of being rewarded.* It helps you turn credit card points into flights and hotel stays.

Light mode only. Ivory background, Newsreader headlines, Inter body, and the gold crowned-S coin from the live site.

## What version 1 does

1. **My Wallet** — pick the cards you hold and enter balances. Stored on device. No account.
2. **Points Value** — conservative vs optimistic cents-per-point, plus a wallet total.
3. **Flights** — origin, destination, cabin, dates or flexible. Shows reachable airline programs, estimated miles, transfer path, and a ranking by value and simplicity.
4. **Hotels** — city and dates. Estimated points for Hyatt, Marriott, Hilton, IHG, Wyndham, Choice, and Accor.
5. **Transfer guide** — every partner for Chase, Amex, Capital One, Citi, Bilt, Wells Fargo, and Rove, with ratios, minima, timing, quirks, and steps. Current transfer bonuses hide automatically after their end date.
6. **Deals** — sample feed, clearly marked. Can load a remote JSON URL later.

Live award seats and live cash prices are **out of scope**. `AwardSearchProviding` is the plug-in point for a later paid API such as seats.aero.

## Project structure

```
Sovereign/                 SwiftUI app (MVVM)
  App/                     App entry
  Design/                  Site tokens, type, cards
  Models/                  Catalog and deal models
  Services/                Catalog load, transfer math, ranking, award-search protocol
  Persistence/             Local wallet (UserDefaults)
  ViewModels/              AppModel
  Views/                   Wallet, Value, Flights, Hotels, Transfer, Deals
  Resources/               Catalog JSON, sample deals, fonts, brand assets
SovereignTests/            Transfer math, bonus expiry, ranking
scripts/generate_catalog.py
project.yml                XcodeGen spec
```

Open `Sovereign.xcodeproj` after `xcodegen generate`.

## Data

The bundled file is `Sovereign/Resources/sovereign-catalog.json`.

- `schemaVersion` 1
- `datasetVersion` `2026.12.29.2`
- Every transfer, valuation, bonus, and estimate carries `source`, `lastVerified`, and `verification`
- `verification` is `official`, `partner-official`, `secondary`, or `unverified`
- Unverified award prices and some valuations show an **Estimate** label in the UI

### Sources used on 29 December 2026

| Program | Partner list / ratios | Notes |
| --- | --- | --- |
| Chase Ultimate Rewards | Chase transfer guide; Cathay and Qantas partner pages | Chase’s public how-to article still listed 14 partners. Cathay and Qantas are included from the airlines’ own pages and marked partner-official. Hyatt is 1:1 on Reserve cards and 4:3 on Preferred / Ink Preferred. |
| Amex Membership Rewards | Amex transfer page, as published by Goliath on 29 Dec 2026 and Upgraded Points on 22 Dec 2026 | Includes Fanatics. JetBlue 250:200, Qantas 500 minimum, Hilton 1:2, Cathay and Emirates 1,000:800, Aeromexico 1:1.6. |
| Capital One Miles | [Capital One partner guide, 2 Nov 2026](https://www.capitalone.com/learn-grow/money-management/venture-miles-transfer-partnerships/) | 1,000-mile minimum, then 100-mile increments. |
| Citi ThankYou | [thankyou.com partner list](https://www.thankyou.com/partnerProgramsListing.htm) | Premium vs no-annual-fee ratios. |
| Bilt Rewards | [Bilt support, updated 10 Dec 2026](https://support.biltrewards.com/hc/en-us/articles/19086448638989-Bilt-s-Transfer-Partners) | 28 partners, including Miles & More added 10 Dec 2026. [Hyatt transfer page](https://www.bilt.com/rewards/partner/world-of-hyatt/transfer) says the ratio stays 1:1 through 31 Dec 2026, then 4:3 on 1 Jan 2027. |
| Wells Fargo Rewards | TPG, NerdWallet, CNBC Select, Wells Fargo newsroom | Wells Fargo does not publish the full list on a public card page. Marked secondary. |
| Rove Miles | [Rove Help Center, 15 Dec 2026](https://help.rove.com/articles/567953-how-to-transfer-rove-miles-to-partner-programs) | 22 partners. Accor 3:2. |

Valuations: issuer cash/portal floors for the conservative side; The Points Guy December 2026 valuations for the optimistic side. TPG discloses that its founder is a Bilt advisor and investor.

Hyatt chart: TPG, 20 May 2026. Wyndham tiers: Wyndham help, effective 15 Sep 2026. Other hotel programs are dynamic; those ranges are estimates.

### Active transfer bonuses in this dataset

Checked against Frequent Miler, The Points Guy, Upgraded Points, and AwardWallet on 29 Dec 2026:

- Chase → Virgin Atlantic, 40%, 17 Nov–30 Dec 2026
- Amex → Hilton, 30%, 14–31 Dec 2026
- Capital One → Copa, 30%, 2 Nov–31 Dec 2026
- Rove → Copa, 40–55% by status, 26 Nov–31 Dec 2026
- Rove → JAL, 50–65% by status, 17–31 Dec 2026 ([Rove extension notice](https://www.rove.com/blog/jal-mileage-bank-transfer-bonus-extended-through-december-31))
- Chase Aeroplan card 10% cardholder benefit through 31 Dec 2026

The expired Rove → Turkish bonus (ended 24 Dec 2026) stays in the file so the app can prove it hides bonuses after the end date.

Bonuses can be targeted. Confirm the offer in the issuer account before transferring.

## How to update the data

1. Edit `scripts/generate_catalog.py` or replace `Sovereign/Resources/sovereign-catalog.json`.
2. Keep `schemaVersion` at 1 unless the Swift models change.
3. Bump `datasetVersion` and `lastVerified`.
4. Run `python3 scripts/generate_catalog.py` if you edited the generator.
5. Rebuild, or host the JSON and paste the URL in Transfer → Refresh data later.

The app loads the bundled catalog first. If a remote URL is set, it downloads that file and uses it when `schemaVersion` is 1. A failed download leaves the bundled data in place.

Deals use the same pattern: bundled `sample-deals.json`, or a remote feed URL on the Deals screen.

## Build and test

Requirements: Xcode 16 or later, iOS 17 SDK, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
xcodegen generate
xcodebuild -scheme Sovereign -destination 'platform=iOS Simulator,name=iPhone 16' build
xcodebuild -scheme Sovereign -destination 'platform=iOS Simulator,name=iPhone 16' test
```

Launch argument `-seedDemoWallet` fills a sample wallet for screenshots.

## Ship to TestFlight / App Store

You need:

- An Apple Developer Program membership
- A unique bundle ID (this project uses `com.sovereignpoints.app`; change it if that ID is taken)
- An App Store Connect app record
- Signing: set your Team in Xcode, or `DEVELOPMENT_TEAM` in `project.yml`
- App Store screenshots, privacy nutrition labels, and a support URL
- Review notes that estimates are not live award prices, and that the app does not move points or open issuer accounts

Archive in Xcode (`Product → Archive`), upload to App Store Connect, then submit to TestFlight.

Fonts: Newsreader, Inter, and Playfair Display are bundled under the SIL Open Font License. License files are in `Sovereign/Resources/Fonts/`.

Brand: coin and wordmark downloaded from [sovereignpoints.com](https://sovereignpoints.com).

## Rights

All rights reserved, SOVEREIGN.

This repository is the source for the SOVEREIGN iPhone app. It is a brand product and is not released under an open-source license. The bundled Newsreader, Inter, and Playfair Display fonts remain under the SIL Open Font License; those license files are in `Sovereign/Resources/Fonts/`.
