#!/usr/bin/env python3
"""Generate the versioned SOVEREIGN local catalog.

Figures are sourced. Anything that could not be confirmed on an official
program page is marked verification != official and shown as an estimate.
"""
from __future__ import annotations

import json
from pathlib import Path

VERIFIED = "2026-12-29"
OUT = Path("/agent/Sovereign/Resources/sovereign-catalog.json")

HOW_TO = {
    "chase-ur": [
        "Confirm the award seat or room is available on the partner site before you move points.",
        "Open a loyalty account with the partner in the same name as your Chase account.",
        "Sign in at chase.com, open Ultimate Rewards, and choose Transfer to Travel Partners.",
        "Select the partner, enter your loyalty number, and transfer in 1,000-point increments.",
        "Wait for the points to post, then book on the partner site. Transfers are final.",
    ],
    "amex-mr": [
        "Confirm award availability with the partner before transferring.",
        "Link the partner account in Membership Rewards. The partner account must be in your name or an eligible Additional Card Member's name.",
        "Open Membership Rewards, choose Transfer Points, pick the partner, and enter the amount.",
        "Most partners require 1,000-point increments. JetBlue uses 250 and Qantas uses 500.",
        "Amex says posting typically takes 48 to 72 hours. Transfers cannot be reversed.",
    ],
    "capital-one": [
        "Confirm the award on the partner site first.",
        "Sign in to Capital One, open View Rewards, then Transfer Rewards.",
        "Choose the partner, enter the matching loyalty number, and transfer at least 1,000 miles.",
        "After the 1,000-mile minimum, Capital One lets you add miles in 100-mile increments.",
        "The name on both accounts must match. Transfers are final.",
    ],
    "citi-ty": [
        "Confirm award availability before you transfer.",
        "Sign in to thankyou.com and open Points Transfer.",
        "Link the partner account, then transfer in 1,000-point increments. The minimum is 1,000.",
        "Premium cards (Strata Premier, Strata Elite, Prestige) receive the higher ratio. No-annual-fee ThankYou cards receive the lower ratio unless you pool points onto a premium card first.",
        "Citi says some partners post within 24 hours and others can take up to 14 days. Transfers are final.",
    ],
    "bilt": [
        "Confirm the award with the partner before transferring.",
        "Open the Bilt app or bilt.com, go to Rewards, then Transfer.",
        "Link the partner account in your name.",
        "Blue members transfer at least 2,000 points; Silver, Gold, and Platinum members at least 1,000. All transfers are in 1,000-point increments.",
        "Most transfers finish within 48 hours; Southwest can take up to 72 hours. Transfers cannot be reversed.",
    ],
    "wells-fargo": [
        "Confirm award availability on the partner site.",
        "Sign in to Wells Fargo Rewards online. Transfers are online only.",
        "Link the partner by adding the membership number.",
        "Wells Fargo says there is no minimum transfer amount, so you can move the exact number of points you need.",
        "Transfers are final. Wells Fargo does not publish a standard posting time.",
    ],
    "rove": [
        "Confirm the award on the partner site first.",
        "On rove.com, open Transfer Miles. In the app, tap the globe icon and choose Transfer.",
        "The minimum is 2,000 Rove Miles, or lower with status: 1,500 Gold, 1,000 Platinum, no minimum for Diamond.",
        "Most transfers are instant. Maharaja Club can take up to 5 days.",
        "Transfers are final.",
    ],
}

PROGRAM_TIME = {
    "chase-ur": "Most transfers post by the next business day; Chase says they may take up to 7 business days.",
    "amex-mr": "Amex estimates about 48 hours for most partners.",
    "capital-one": "Capital One terms say rewards are usually available in 1–5 days and may take up to 15 days.",
    "citi-ty": "Citi says some partners post within 24 hours and others can take up to 14 days.",
    "bilt": "Bilt says most transfers finish within 48 hours.",
    "wells-fargo": "Wells Fargo does not publish a standard transfer time.",
    "rove": "Rove says most transfers are instant; some partners take longer.",
}


def src(name, url, verification, note=None, last=VERIFIED):
    d = {
        "name": name,
        "url": url,
        "lastVerified": last,
        "verification": verification,
    }
    if note:
        d["note"] = note
    return d


def program(**kwargs):
    return kwargs


def card(**kwargs):
    return kwargs


def loyalty(**kwargs):
    return kwargs


def transfer(
    frm,
    to,
    ratio_from,
    ratio_to,
    source,
    *,
    minimum=None,
    increment=None,
    typical_time=None,
    quirks=None,
    ratio_rules=None,
    verification=None,
    how_to=None,
):
    item = {
        "id": f"{frm}__{to}",
        "fromProgramId": frm,
        "toProgramId": to,
        "ratioFrom": ratio_from,
        "ratioTo": ratio_to,
        "minimum": minimum,
        "increment": increment,
        "typicalTime": typical_time or PROGRAM_TIME[frm],
        "quirks": quirks or [],
        "howTo": how_to or HOW_TO[frm],
        "source": source,
        "lastVerified": source["lastVerified"],
        "verification": verification or source["verification"],
    }
    if ratio_rules:
        item["ratioRules"] = ratio_rules
    return item


def valuation(program_id, conservative, optimistic, typical, source, notes, verification="secondary"):
    return {
        "programId": program_id,
        "conservativeCpp": conservative,
        "optimisticCpp": optimistic,
        "typicalCpp": typical,
        "notes": notes,
        "source": source,
        "lastVerified": source["lastVerified"],
        "verification": verification,
    }


def main():
    programs = [
        program(
            id="chase-ur",
            name="Chase Ultimate Rewards",
            shortName="Chase UR",
            issuer="Chase",
            kind="bank",
            unitName="points",
            canTransferWithCards=["chase-sapphire-preferred", "chase-sapphire-reserve", "chase-sapphire-reserve-business", "chase-ink-preferred"],
            poolingNote="Freedom and Ink Cash/Unlimited points can be combined onto a Sapphire or Ink Preferred card, then transferred.",
            transferMinimum=1000,
            transferIncrement=1000,
            source=src("Chase Ultimate Rewards transfer guide", "https://www.chase.com/personal/credit-cards/education/basics/how-to-transfer-chase-ultimate-rewards-points", "official"),
        ),
        program(
            id="amex-mr",
            name="American Express Membership Rewards",
            shortName="Amex MR",
            issuer="American Express",
            kind="bank",
            unitName="points",
            canTransferWithCards=["amex-gold", "amex-platinum", "amex-green", "amex-business-gold", "amex-business-platinum", "amex-blue-business-plus"],
            poolingNote="Membership Rewards points from eligible Amex cards pool in one Membership Rewards account.",
            transferMinimum=1000,
            transferIncrement=1000,
            source=src("American Express Membership Rewards transfer page", "https://global.americanexpress.com/rewards/transfer", "official", "Partner ratios read from Amex's transfer page as published by Goliath on 2026-12-29 and Upgraded Points on 2026-12-22."),
        ),
        program(
            id="capital-one",
            name="Capital One Miles",
            shortName="Capital One",
            issuer="Capital One",
            kind="bank",
            unitName="miles",
            canTransferWithCards=["capital-one-venture", "capital-one-venture-x", "capital-one-ventureone", "capital-one-venture-x-business", "capital-one-spark-miles"],
            poolingNote="Capital One miles from eligible Venture and Spark Miles cards can be combined.",
            transferMinimum=1000,
            transferIncrement=100,
            source=src("Capital One miles transfer partners", "https://www.capitalone.com/learn-grow/money-management/venture-miles-transfer-partnerships/", "official", last="2026-11-02"),
        ),
        program(
            id="citi-ty",
            name="Citi ThankYou Rewards",
            shortName="Citi ThankYou",
            issuer="Citi",
            kind="bank",
            unitName="points",
            canTransferWithCards=["citi-strata-premier", "citi-strata-elite", "citi-prestige", "citi-double-cash", "citi-custom-cash", "citi-strata", "citi-thankyou-preferred"],
            poolingNote="ThankYou points can be combined. Transfer at the premium ratio only if a Strata Premier, Strata Elite, or Prestige card is on the account.",
            transferMinimum=1000,
            transferIncrement=1000,
            source=src("Citi ThankYou Points Transfer", "https://www.thankyou.com/partnerProgramsListing.htm", "official"),
        ),
        program(
            id="bilt",
            name="Bilt Rewards",
            shortName="Bilt",
            issuer="Bilt",
            kind="bank",
            unitName="points",
            canTransferWithCards=["bilt-mastercard", "bilt-blue", "bilt-obsidian", "bilt-palladium"],
            poolingNote="Bilt Points earned on rent and Bilt cards sit in one Bilt account.",
            transferMinimum=2000,
            transferIncrement=1000,
            source=src("Bilt transfer partners", "https://support.biltrewards.com/hc/en-us/articles/19086448638989-Bilt-s-Transfer-Partners", "official", last="2026-12-10"),
        ),
        program(
            id="wells-fargo",
            name="Wells Fargo Rewards",
            shortName="Wells Fargo",
            issuer="Wells Fargo",
            kind="bank",
            unitName="points",
            canTransferWithCards=["wells-autograph", "wells-autograph-journey"],
            poolingNote="Autograph and Autograph Journey points can be combined and transferred.",
            transferMinimum=1,
            transferIncrement=1,
            source=src("Wells Fargo Rewards transfer partners, as listed by The Points Guy", "https://thepointsguy.com/loyalty-programs/wells-fargo-transfer-partners", "secondary", "Wells Fargo does not publish the full partner list on a public card page. Ratios below are from issuer releases where available and from TPG, NerdWallet, and CNBC Select."),
        ),
        program(
            id="rove",
            name="Rove Miles",
            shortName="Rove",
            issuer="Rove",
            kind="independent",
            unitName="miles",
            canTransferWithCards=["rove-membership"],
            poolingNote="Rove Miles are earned through Rove, not a credit card.",
            transferMinimum=2000,
            transferIncrement=1,
            source=src("Rove transfer partners", "https://help.rove.com/articles/567953-how-to-transfer-rove-miles-to-partner-programs", "official", last="2026-12-15"),
        ),
    ]

    cards = [
        card(id="chase-sapphire-preferred", name="Chase Sapphire Preferred", issuer="Chase", programId="chase-ur", annualFee=95, canTransfer=True, transferTier="preferred", notes="Transfers to World of Hyatt at 4:3."),
        card(id="chase-sapphire-reserve", name="Chase Sapphire Reserve", issuer="Chase", programId="chase-ur", annualFee=795, canTransfer=True, transferTier="reserve", notes="Transfers to World of Hyatt at 1:1."),
        card(id="chase-sapphire-reserve-business", name="Chase Sapphire Reserve for Business", issuer="Chase", programId="chase-ur", annualFee=795, canTransfer=True, transferTier="reserve", notes="Transfers to World of Hyatt at 1:1."),
        card(id="chase-ink-preferred", name="Chase Ink Business Preferred", issuer="Chase", programId="chase-ur", annualFee=95, canTransfer=True, transferTier="preferred", notes="Transfers to World of Hyatt at 4:3."),
        card(id="chase-freedom-unlimited", name="Chase Freedom Unlimited", issuer="Chase", programId="chase-ur", annualFee=0, canTransfer=False, transferTier="pool", notes="Earns Ultimate Rewards. Transfer only after combining onto a Sapphire or Ink Preferred."),
        card(id="chase-freedom-flex", name="Chase Freedom Flex", issuer="Chase", programId="chase-ur", annualFee=0, canTransfer=False, transferTier="pool", notes="Earns Ultimate Rewards. Transfer only after combining onto a Sapphire or Ink Preferred."),
        card(id="chase-freedom", name="Chase Freedom", issuer="Chase", programId="chase-ur", annualFee=0, canTransfer=False, transferTier="pool", notes="Legacy Freedom card. Combine points onto a Sapphire or Ink Preferred to transfer."),
        card(id="chase-ink-cash", name="Chase Ink Business Cash", issuer="Chase", programId="chase-ur", annualFee=0, canTransfer=False, transferTier="pool", notes="Combine onto Ink Preferred or a Sapphire to transfer."),
        card(id="chase-ink-unlimited", name="Chase Ink Business Unlimited", issuer="Chase", programId="chase-ur", annualFee=0, canTransfer=False, transferTier="pool", notes="Combine onto Ink Preferred or a Sapphire to transfer."),
        card(id="amex-gold", name="American Express Gold", issuer="American Express", programId="amex-mr", annualFee=325, canTransfer=True, transferTier="standard"),
        card(id="amex-platinum", name="American Express Platinum", issuer="American Express", programId="amex-mr", annualFee=895, canTransfer=True, transferTier="standard"),
        card(id="amex-green", name="American Express Green", issuer="American Express", programId="amex-mr", annualFee=150, canTransfer=True, transferTier="standard"),
        card(id="amex-business-gold", name="American Express Business Gold", issuer="American Express", programId="amex-mr", annualFee=375, canTransfer=True, transferTier="standard"),
        card(id="amex-business-platinum", name="American Express Business Platinum", issuer="American Express", programId="amex-mr", annualFee=895, canTransfer=True, transferTier="standard"),
        card(id="amex-blue-business-plus", name="American Express Blue Business Plus", issuer="American Express", programId="amex-mr", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="capital-one-venture", name="Capital One Venture", issuer="Capital One", programId="capital-one", annualFee=95, canTransfer=True, transferTier="standard"),
        card(id="capital-one-venture-x", name="Capital One Venture X", issuer="Capital One", programId="capital-one", annualFee=395, canTransfer=True, transferTier="standard"),
        card(id="capital-one-ventureone", name="Capital One VentureOne", issuer="Capital One", programId="capital-one", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="capital-one-venture-x-business", name="Capital One Venture X Business", issuer="Capital One", programId="capital-one", annualFee=395, canTransfer=True, transferTier="standard"),
        card(id="capital-one-spark-miles", name="Capital One Spark Miles", issuer="Capital One", programId="capital-one", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="citi-strata-premier", name="Citi Strata Premier", issuer="Citi", programId="citi-ty", annualFee=95, canTransfer=True, transferTier="premium"),
        card(id="citi-strata-elite", name="Citi Strata Elite", issuer="Citi", programId="citi-ty", annualFee=595, canTransfer=True, transferTier="premium"),
        card(id="citi-prestige", name="Citi Prestige", issuer="Citi", programId="citi-ty", annualFee=495, canTransfer=True, transferTier="premium", notes="No longer open to new applicants."),
        card(id="citi-double-cash", name="Citi Double Cash", issuer="Citi", programId="citi-ty", annualFee=0, canTransfer=True, transferTier="standard", notes="Transfers at the lower ThankYou ratio unless points are pooled onto a premium Citi card."),
        card(id="citi-custom-cash", name="Citi Custom Cash", issuer="Citi", programId="citi-ty", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="citi-strata", name="Citi Strata", issuer="Citi", programId="citi-ty", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="citi-thankyou-preferred", name="Citi ThankYou Preferred", issuer="Citi", programId="citi-ty", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="bilt-mastercard", name="Bilt Mastercard", issuer="Bilt", programId="bilt", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="bilt-blue", name="Bilt Blue Card", issuer="Bilt", programId="bilt", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="bilt-obsidian", name="Bilt Obsidian Card", issuer="Bilt", programId="bilt", annualFee=95, canTransfer=True, transferTier="standard"),
        card(id="bilt-palladium", name="Bilt Palladium Card", issuer="Bilt", programId="bilt", annualFee=495, canTransfer=True, transferTier="standard"),
        card(id="wells-autograph", name="Wells Fargo Autograph", issuer="Wells Fargo", programId="wells-fargo", annualFee=0, canTransfer=True, transferTier="standard"),
        card(id="wells-autograph-journey", name="Wells Fargo Autograph Journey", issuer="Wells Fargo", programId="wells-fargo", annualFee=95, canTransfer=True, transferTier="standard"),
        card(id="rove-membership", name="Rove membership", issuer="Rove", programId="rove", annualFee=0, canTransfer=True, transferTier="standard", notes="No credit card required."),
    ]

    loyalty_programs = [
        loyalty(id="aerlingus", name="Aer Lingus AerClub", shortName="Aer Lingus", kind="airline", alliance="Avios", unitName="Avios"),
        loyalty(id="aeromexico", name="Aeromexico Rewards", shortName="Aeromexico", kind="airline", alliance="SkyTeam", unitName="points"),
        loyalty(id="aeroplan", name="Air Canada Aeroplan", shortName="Aeroplan", kind="airline", alliance="Star Alliance", unitName="points"),
        loyalty(id="flyingblue", name="Air France-KLM Flying Blue", shortName="Flying Blue", kind="airline", alliance="SkyTeam", unitName="miles"),
        loyalty(id="airindia", name="Air India Maharaja Club", shortName="Air India", kind="airline", alliance="Star Alliance", unitName="points"),
        loyalty(id="american", name="American Airlines AAdvantage", shortName="American", kind="airline", alliance="oneworld", unitName="miles"),
        loyalty(id="ana", name="ANA Mileage Club", shortName="ANA", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="atmos", name="Atmos Rewards", shortName="Atmos", kind="airline", alliance="oneworld", unitName="points"),
        loyalty(id="lifemiles", name="Avianca LifeMiles", shortName="LifeMiles", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="ba", name="British Airways Club", shortName="British Airways", kind="airline", alliance="Avios", unitName="Avios"),
        loyalty(id="cathay", name="Cathay Pacific Asia Miles", shortName="Cathay", kind="airline", alliance="oneworld", unitName="Asia Miles"),
        loyalty(id="copa", name="Copa Airlines ConnectMiles", shortName="Copa", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="delta", name="Delta SkyMiles", shortName="Delta", kind="airline", alliance="SkyTeam", unitName="miles"),
        loyalty(id="emirates", name="Emirates Skywards", shortName="Emirates", kind="airline", alliance=None, unitName="miles"),
        loyalty(id="etihad", name="Etihad Guest", shortName="Etihad", kind="airline", alliance=None, unitName="miles"),
        loyalty(id="eva", name="EVA Air Infinity MileageLands", shortName="EVA Air", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="finnair", name="Finnair Plus", shortName="Finnair", kind="airline", alliance="Avios", unitName="Avios"),
        loyalty(id="frontier", name="Frontier Miles", shortName="Frontier", kind="airline", alliance=None, unitName="miles"),
        loyalty(id="hainan", name="Hainan Airlines Fortune Wings Club", shortName="Hainan", kind="airline", alliance=None, unitName="points"),
        loyalty(id="iberia", name="Iberia Club", shortName="Iberia", kind="airline", alliance="Avios", unitName="Avios"),
        loyalty(id="jal", name="Japan Airlines Mileage Bank", shortName="JAL", kind="airline", alliance="oneworld", unitName="miles"),
        loyalty(id="jetblue", name="JetBlue TrueBlue", shortName="JetBlue", kind="airline", alliance=None, unitName="points"),
        loyalty(id="milesandmore", name="Lufthansa Miles & More", shortName="Miles & More", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="qantas", name="Qantas Frequent Flyer", shortName="Qantas", kind="airline", alliance="oneworld", unitName="points"),
        loyalty(id="qatar", name="Qatar Airways Privilege Club", shortName="Qatar", kind="airline", alliance="Avios", unitName="Avios"),
        loyalty(id="sas", name="SAS EuroBonus", shortName="SAS", kind="airline", alliance="SkyTeam", unitName="points"),
        loyalty(id="krisflyer", name="Singapore Airlines KrisFlyer", shortName="KrisFlyer", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="southwest", name="Southwest Rapid Rewards", shortName="Southwest", kind="airline", alliance=None, unitName="points"),
        loyalty(id="tap", name="TAP Miles&Go", shortName="TAP", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="thai", name="Thai Royal Orchid Plus", shortName="Thai", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="turkish", name="Turkish Airlines Miles&Smiles", shortName="Turkish", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="united", name="United MileagePlus", shortName="United", kind="airline", alliance="Star Alliance", unitName="miles"),
        loyalty(id="vietnam", name="Vietnam Airlines Lotusmiles", shortName="Vietnam Airlines", kind="airline", alliance="SkyTeam", unitName="miles"),
        loyalty(id="virginatlantic", name="Virgin Atlantic Flying Club", shortName="Virgin Atlantic", kind="airline", alliance="SkyTeam", unitName="points"),
        loyalty(id="virginred", name="Virgin Red", shortName="Virgin Red", kind="airline", alliance=None, unitName="points"),
        loyalty(id="accor", name="ALL Accor Live Limitless", shortName="Accor", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="choice", name="Choice Privileges", shortName="Choice", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="hilton", name="Hilton Honors", shortName="Hilton", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="hyatt", name="World of Hyatt", shortName="Hyatt", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="ihg", name="IHG One Rewards", shortName="IHG", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="iprefer", name="I Prefer Hotel Rewards", shortName="I Prefer", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="marriott", name="Marriott Bonvoy", shortName="Marriott", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="lhw", name="Leading Hotels of the World Leaders Club", shortName="Leaders Club", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="wyndham", name="Wyndham Rewards", shortName="Wyndham", kind="hotel", alliance=None, unitName="points"),
        loyalty(id="amtrak", name="Amtrak Guest Rewards", shortName="Amtrak", kind="rail", alliance=None, unitName="points"),
        loyalty(id="fanatics", name="Fanatics FanCash", shortName="Fanatics", kind="lifestyle", alliance=None, unitName="FanCash"),
    ]

    chase_src = src("Chase transfer guide", "https://www.chase.com/personal/credit-cards/education/basics/how-to-transfer-chase-ultimate-rewards-points", "official", last="2026-11-20")
    chase_cathay = src("Cathay Pacific Chase partner page", "https://www.cathaypacific.com/cx/en_US/our-partners/chase.html", "partner-official", "Cathay's official page lists 1,000 Chase points = 1,000 Asia Miles. Chase's public how-to article had not yet added Cathay as of the last check.")
    chase_qantas = src("Qantas international credit card partners", "https://cardsandbanking.qantas.com/international-points-earning-credit-cards", "partner-official", "Qantas lists Chase Ultimate Rewards as a US transfer partner. Chase's public how-to article had not yet added Qantas as of the last check.")
    amex_src = src("Amex Membership Rewards transfer terms, as read from Amex's transfer page", "https://global.americanexpress.com/rewards/transfer", "official", "Ratios, minima, and times taken from Amex's transfer page as published by Goliath on 2026-12-29.")
    cap_src = src("Capital One miles transfer partners", "https://www.capitalone.com/learn-grow/money-management/venture-miles-transfer-partnerships/", "official", last="2026-11-02")
    citi_list = src("Citi ThankYou Points Transfer", "https://www.thankyou.com/partnerProgramsListing.htm", "official")
    citi_ratio = src("Citi ThankYou ratios, checked against Citi's transfer page by Goliath on 2026-12-05 and The Points Guy", "https://www.thankyou.com/partnerProgramsListing.htm", "official", "Citi's public list names the partners. Ratios depend on the card and were read from Citi's transfer table.")
    bilt_src = src("Bilt transfer partners", "https://support.biltrewards.com/hc/en-us/articles/19086448638989-Bilt-s-Transfer-Partners", "official", last="2026-12-10")
    wf_src = src("Wells Fargo transfer partners, TPG / NerdWallet / CNBC Select", "https://thepointsguy.com/loyalty-programs/wells-fargo-transfer-partners", "secondary")
    rove_src = src("Rove transfer partners", "https://help.rove.com/articles/567953-how-to-transfer-rove-miles-to-partner-programs", "official", last="2026-12-15")

    transfers = []

    chase_air = [
        "aerlingus", "aeroplan", "flyingblue", "ba", "iberia", "jetblue",
        "krisflyer", "southwest", "united", "virginatlantic",
    ]
    for pid in chase_air:
        transfers.append(transfer("chase-ur", pid, 1, 1, chase_src, minimum=1000, increment=1000, quirks=["Transfers are final.", "The partner account name must match the Chase account."]))
    transfers.append(transfer("chase-ur", "cathay", 1, 1, chase_cathay, minimum=1000, increment=1000, quirks=["Added November 18, 2026.", "Confirm the partner appears in your Ultimate Rewards account before transferring."], verification="partner-official"))
    transfers.append(transfer("chase-ur", "qantas", 1, 1, chase_qantas, minimum=1000, increment=1000, quirks=["Added November 18, 2026.", "Confirm the partner appears in your Ultimate Rewards account before transferring."], verification="partner-official"))
    for pid in ["ihg", "marriott", "wyndham"]:
        transfers.append(transfer("chase-ur", pid, 1, 1, chase_src, minimum=1000, increment=1000, quirks=["Transfers are final."]))
    transfers.append(transfer(
        "chase-ur", "hyatt", 4, 3, chase_src, minimum=1000, increment=1000,
        quirks=[
            "Sapphire Reserve and Sapphire Reserve for Business transfer at 1:1.",
            "Sapphire Preferred and Ink Business Preferred transfer at 4:3.",
            "Freedom-family points must be combined onto a transfer-eligible card first.",
        ],
        ratio_rules=[
            {"cardTier": "reserve", "ratioFrom": 1, "ratioTo": 1, "effectiveFrom": "2026-10-01"},
            {"cardTier": "preferred", "ratioFrom": 4, "ratioTo": 3, "effectiveFrom": "2026-10-01"},
        ],
    ))

    amex_rows = [
        ("aerlingus", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("aeromexico", 1000, 1600, 1000, 1000, "About 48 hours"),
        ("aeroplan", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("flyingblue", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("ana", 1000, 1000, 1000, 1000, "About 4 days"),
        ("lifemiles", 1000, 1000, 1000, 1000, "About 72 hours"),
        ("ba", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("cathay", 1000, 800, 1000, 1000, "About 48 hours"),
        ("delta", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("emirates", 1000, 800, 1000, 1000, "About 48 hours"),
        ("iberia", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("jetblue", 250, 200, 250, 250, "About 48 hours"),
        ("qantas", 500, 500, 500, 500, "About 48 hours"),
        ("qatar", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("krisflyer", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("virginatlantic", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("choice", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("hilton", 1000, 2000, 1000, 1000, "About 24 hours"),
        ("marriott", 1000, 1000, 1000, 1000, "About 48 hours"),
        ("lhw", 1000, 250, 1000, 1000, "About 72 hours"),
        ("fanatics", 1000, 10, 1000, 1000, "About 48 hours"),
    ]
    for pid, rf, rt, mn, inc, tm in amex_rows:
        quirks = ["Transfers cannot be reversed."]
        if pid in {"delta", "jetblue"}:
            quirks.append("Amex charges a $0.0006 per point excise-tax offset on transfers to US airline programs, capped at $99.")
        if pid == "lifemiles":
            quirks.append("Maximum 750,000 points per transfer.")
        if pid == "qatar":
            quirks.append("Maximum 750,000 points per transfer.")
        if pid == "hilton":
            quirks.append("Maximum 3,000,000 points per transfer.")
        if pid == "choice":
            quirks.append("Maximum 9,999,000 points per transfer.")
        transfers.append(transfer("amex-mr", pid, rf, rt, amex_src, minimum=mn, increment=inc, typical_time=tm, quirks=quirks))

    cap_rows = [
        ("aeromexico", 1, 1), ("aeroplan", 1, 1), ("lifemiles", 1, 1), ("ba", 1, 1),
        ("cathay", 1, 1), ("etihad", 1, 1), ("finnair", 1, 1), ("flyingblue", 1, 1),
        ("qantas", 1, 1), ("qatar", 1, 1), ("krisflyer", 1, 1), ("tap", 1, 1),
        ("turkish", 1, 1), ("virginred", 1, 1), ("copa", 2, 1.5), ("emirates", 2, 1.5),
        ("eva", 2, 1.5), ("jal", 2, 1.5), ("jetblue", 5, 3), ("choice", 1, 1),
        ("wyndham", 1, 1), ("iprefer", 1, 2), ("accor", 2, 1),
    ]
    for pid, rf, rt in cap_rows:
        quirks = ["Minimum transfer is 1,000 miles, then 100-mile increments.", "Names must match.", "Transfers are final."]
        if pid == "choice":
            quirks.append("Choice transfers require a US-based Choice Privileges account.")
        if pid == "copa":
            quirks.append("Copa was added as a Capital One partner on November 2, 2026.")
        # store ratios as integers * 2 when needed
        if isinstance(rt, float) or isinstance(rf, float):
            transfers.append(transfer("capital-one", pid, int(rf * 2), int(rt * 2), cap_src, minimum=1000, increment=100, quirks=quirks))
        else:
            transfers.append(transfer("capital-one", pid, rf, rt, cap_src, minimum=1000, increment=100, quirks=quirks))

    citi_partners = [
        ("american", 1000, 1000, 700),
        ("lifemiles", 1000, 1000, 700),
        ("cathay", 1000, 1000, 700),
        ("copa", 1000, 1000, 700),
        ("emirates", 1000, 800, 560),
        ("etihad", 1000, 1000, 700),
        ("eva", 1000, 1000, 700),
        ("flyingblue", 1000, 1000, 700),
        ("jal", 1000, 1000, 700),
        ("jetblue", 1000, 1000, 700),
        ("qantas", 1000, 1000, 700),
        ("qatar", 1000, 1000, 700),
        ("krisflyer", 1000, 1000, 700),
        ("thai", 1000, 1000, 700),
        ("turkish", 1000, 1000, 700),
        ("virginatlantic", 1000, 1000, 700),
        ("accor", 1000, 500, 350),
        ("choice", 1000, 1500, 1050),
        ("lhw", 1000, 200, 140),
        ("iprefer", 1000, 2000, 1400),
        ("wyndham", 1000, 1000, 700),
    ]
    for pid, rf, premium, standard in citi_partners:
        quirks = [
            "Premium cards receive the higher ratio. No-annual-fee ThankYou cards receive the lower ratio.",
            "Maximum 500,000 points per transfer.",
            "Transfers are final. Names must match.",
        ]
        if pid == "american":
            quirks.append("AAdvantage is not available if the only ThankYou card is a ThankYou Mastercard or an AT&T-branded card.")
        if pid == "qantas":
            quirks.append("One Qantas transfer per member per 24 hours.")
        if pid == "thai":
            quirks.append("Citi says Thai transfers are often completed within 7 days and may take up to 14 days.")
        if pid == "virginatlantic":
            quirks.append("One Virgin Atlantic Flying Club transfer per member per 24 hours. Virgin Atlantic and Virgin Red are listed together by Citi.")
        if pid == "copa":
            quirks.append("Copa was added as a Citi partner in October 2026.")
        if pid == "jal":
            quirks.append("JAL was added as a Citi partner on September 20, 2026.")
        thai_time = "Citi says Thai transfers are often completed within 7 days and may take up to 14 days." if pid == "thai" else None
        transfers.append(transfer(
            "citi-ty", pid, rf, premium, citi_ratio, minimum=1000, increment=1000, typical_time=thai_time, quirks=quirks,
            ratio_rules=[
                {"cardTier": "premium", "ratioFrom": rf, "ratioTo": premium},
                {"cardTier": "standard", "ratioFrom": rf, "ratioTo": standard},
            ],
        ))

    bilt_rows = [
        ("atmos", 1, 1), ("lifemiles", 1, 1), ("united", 1, 1), ("jetblue", 1, 1),
        ("flyingblue", 1, 1), ("virginred", 1, 1), ("virginatlantic", 1, 1),
        ("emirates", 1, 1), ("ba", 1, 1), ("cathay", 1, 1), ("turkish", 1, 1),
        ("aerlingus", 1, 1), ("iberia", 1, 1), ("aeroplan", 1, 1), ("tap", 1, 1),
        ("southwest", 1, 1), ("jal", 1, 1), ("qatar", 1, 1), ("etihad", 1, 1),
        ("milesandmore", 1, 1), ("hilton", 1, 1), ("marriott", 1, 1), ("hyatt", 1, 1),
        ("ihg", 1, 1), ("accor", 3, 2), ("wyndham", 1, 1), ("iprefer", 1, 2),
        ("amtrak", 2, 1),
    ]
    for pid, rf, rt in bilt_rows:
        quirks = [
            "Blue status minimum is 2,000 points; Silver, Gold, and Platinum minimum is 1,000.",
            "Transfers are in 1,000-point increments and cannot be reversed.",
        ]
        tm = "Up to 72 hours" if pid == "southwest" else "Most transfers are immediate; allow up to 48 hours."
        rules = None
        if pid == "hyatt":
            quirks.append("World of Hyatt transfers stay 1:1 through December 31, 2026, then move to 4:3 on January 1, 2027.")
            rules = [
                {"ratioFrom": 1, "ratioTo": 1, "effectiveFrom": "2020-01-01", "effectiveTo": "2026-12-31"},
                {"ratioFrom": 4, "ratioTo": 3, "effectiveFrom": "2027-01-01"},
            ]
        if pid == "marriott":
            quirks.append("Bilt has advertised 5,000 bonus Bonvoy points for every 20,000 points moved in one transfer. Confirm the current offer in the Bilt app.")
        if pid == "milesandmore":
            quirks.append("Miles & More was added on December 10, 2026.")
        transfers.append(transfer("bilt", pid, rf, rt, bilt_src, minimum=2000, increment=1000, typical_time=tm, quirks=quirks, ratio_rules=rules))

    wf_virgin = src(
        "Virgin Red Wells Fargo transfer page",
        "https://www.virgin.com/en-us/virgin-red/earn-virgin-points/transfer-wells-fargo-rewards-r-points-539846",
        "partner-official",
        "Virgin Red states 1 Wells Fargo point = 1 Virgin Point, with no minimum. Transfers are normally immediate and may take up to 72 hours.",
    )
    wf_rows = [
        ("aerlingus", 1, 1), ("flyingblue", 1, 1), ("lifemiles", 1, 1), ("ba", 1, 1),
        ("cathay", 1, 1), ("iberia", 1, 1), ("jetblue", 1, 1), ("virginatlantic", 1, 1),
        ("virginred", 1, 1), ("choice", 1, 2), ("wyndham", 1, 2),
    ]
    for pid, rf, rt in wf_rows:
        virgin = pid in {"virginatlantic", "virginred"}
        quirks = ["No minimum transfer amount.", "Transfers are online only and final.", "Confirm the ratio on the Wells Fargo Rewards transfer screen."]
        if pid in {"choice", "wyndham"}:
            quirks.append("Secondary sources list this hotel partner at 1:2. Wells Fargo's public page names the partner without publishing the ratio.")
        transfers.append(transfer(
            "wells-fargo", pid, rf, rt, wf_virgin if virgin else wf_src, minimum=1, increment=1,
            typical_time="Normally immediate; allow up to 72 hours." if virgin else "Wells Fargo does not publish a standard transfer time.",
            quirks=quirks,
            verification="partner-official" if virgin else "secondary",
        ))

    rove_partners = [
        "aeromexico", "aeroplan", "cathay", "copa", "etihad", "finnair", "flyingblue",
        "frontier", "hainan", "jal", "jetblue", "airindia", "milesandmore", "qantas",
        "qatar", "sas", "thai", "turkish", "vietnam", "virginatlantic", "virginred",
    ]
    for pid in rove_partners:
        quirks = ["Minimum 2,000 miles, lower with Rove status.", "Transfers are final."]
        tm = "Most transfers are instant."
        if pid == "airindia":
            tm = "Maharaja Club transfers can take up to 5 days."
        transfers.append(transfer("rove", pid, 1, 1, rove_src, minimum=2000, increment=1, typical_time=tm, quirks=quirks))
    transfers.append(transfer("rove", "accor", 3, 2, rove_src, minimum=2000, increment=1, typical_time="Most transfers are instant.", quirks=["1,500 Rove Miles = 1,000 ALL points.", "Transfers are final."]))

    bonuses = [
        {
            "id": "chase-virgin-40-2026-12",
            "fromProgramId": "chase-ur",
            "toProgramId": "virginatlantic",
            "bonusPercent": 40,
            "bonusPercentMax": 40,
            "startDate": "2026-11-17",
            "endDate": "2026-12-30",
            "targeted": False,
            "notes": "1,000 Chase points become 1,400 Virgin Atlantic points during the bonus.",
            "source": src("Frequent Miler current transfer bonuses; The Points Guy; Upgraded Points", "https://frequentmiler.com/current-point-transfer-bonuses/", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
        {
            "id": "amex-hilton-30-2026-12",
            "fromProgramId": "amex-mr",
            "toProgramId": "hilton",
            "bonusPercent": 30,
            "bonusPercentMax": 30,
            "startDate": "2026-12-14",
            "endDate": "2026-12-31",
            "targeted": True,
            "notes": "Standard ratio is 1:2, so 1,000 Membership Rewards points become 2,600 Hilton points. Offer window is 12:00 a.m. MST on Dec 14 through 11:59 p.m. MST on Dec 31. May be targeted.",
            "source": src("LoyaltyLobby, citing Amex terms; Frequent Miler", "https://loyaltylobby.com/2026/12/14/amex-mr-us-to-hilton-honors-30-conversion-bonus-december-14-31-2026/", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
        {
            "id": "capitalone-copa-30-2026-12",
            "fromProgramId": "capital-one",
            "toProgramId": "copa",
            "bonusPercent": 30,
            "bonusPercentMax": 30,
            "startDate": "2026-11-02",
            "endDate": "2026-12-31",
            "targeted": False,
            "notes": "Standard ratio is 2:1.5, so 1,000 Capital One miles become 975 ConnectMiles with the 30% bonus.",
            "source": src("The Points Guy; Upgraded Points; Frequent Miler", "https://thepointsguy.com/loyalty-programs/current-transfer-bonuses", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
        {
            "id": "rove-copa-2026-12",
            "fromProgramId": "rove",
            "toProgramId": "copa",
            "bonusPercent": 40,
            "bonusPercentMax": 55,
            "startDate": "2026-11-26",
            "endDate": "2026-12-31",
            "targeted": False,
            "notes": "Member and Gold: 40%. Platinum: 50%. Diamond: 55%. The app uses the Member rate unless a higher status is selected.",
            "source": src("Frequent Miler; AwardWallet; Upgraded Points", "https://frequentmiler.com/current-point-transfer-bonuses/", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
        {
            "id": "rove-jal-2026-12",
            "fromProgramId": "rove",
            "toProgramId": "jal",
            "bonusPercent": 50,
            "bonusPercentMax": 65,
            "startDate": "2026-12-17",
            "endDate": "2026-12-31",
            "targeted": False,
            "notes": "Rove extended this bonus through December 31, 2026 at 11:59 p.m. ET. Member and Gold: 50%. Platinum: 60%. Diamond: 65%.",
            "source": src("Rove blog: JAL transfer bonus extended through December 31", "https://www.rove.com/blog/jal-mileage-bank-transfer-bonus-extended-through-december-31", "official", last="2026-12-25"),
            "lastVerified": VERIFIED,
            "verification": "official",
        },
        {
            "id": "chase-aeroplan-card-10-2026",
            "fromProgramId": "chase-ur",
            "toProgramId": "aeroplan",
            "bonusPercent": 10,
            "bonusPercentMax": 10,
            "startDate": "2026-01-01",
            "endDate": "2026-12-31",
            "targeted": True,
            "appliesAutomatically": False,
            "notes": "Cardholder benefit for primary Chase Aeroplan cardmembers: 10% on a single transfer of at least 50,000 Ultimate Rewards points, capped at 25,000 bonus Aeroplan points per calendar year. Not a public Chase transfer bonus, so ranking does not apply it automatically.",
            "source": src("The Points Guy current transfer bonuses; AwardWallet", "https://thepointsguy.com/loyalty-programs/current-transfer-bonuses", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
        {
            "id": "rove-turkish-2026-12",
            "fromProgramId": "rove",
            "toProgramId": "turkish",
            "bonusPercent": 50,
            "bonusPercentMax": 65,
            "startDate": "2026-12-17",
            "endDate": "2026-12-24",
            "targeted": False,
            "notes": "Ended December 24, 2026. Kept in the dataset so the app can hide it after the end date.",
            "source": src("Frequent Miler expired transfer bonuses", "https://frequentmiler.com/current-point-transfer-bonuses/", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
    ]

    upcoming = [
        {
            "id": "bilt-hyatt-4-3-2027",
            "programId": "bilt",
            "partnerId": "hyatt",
            "title": "Bilt to World of Hyatt moves to 4:3",
            "detail": "Bilt's World of Hyatt transfer page says the ratio changes to 4:3 beginning January 1, 2027. Through December 31, 2026 the ratio stays 1:1. The change applies to every Bilt member and card.",
            "effectiveDate": "2027-01-01",
            "source": src("Bilt World of Hyatt transfer page", "https://www.bilt.com/rewards/partner/world-of-hyatt/transfer", "official"),
            "lastVerified": VERIFIED,
            "verification": "official",
        },
        {
            "id": "chase-hyatt-preferred-4-3",
            "programId": "chase-ur",
            "partnerId": "hyatt",
            "title": "Chase Hyatt ratio depends on the card",
            "detail": "Sapphire Reserve cards still transfer to Hyatt at 1:1. Sapphire Preferred and Ink Business Preferred transfer at 4:3.",
            "effectiveDate": "2026-10-01",
            "source": src("Chase Sapphire Preferred rewards terms, as reported by NerdWallet and AwardWallet", "https://www.nerdwallet.com/travel/news/bilt-hyatt-devaluation", "secondary"),
            "lastVerified": VERIFIED,
            "verification": "secondary",
        },
    ]

    tpg = src("The Points Guy December 2026 valuations", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "secondary", last="2026-12-01")
    issuer_floor = src("Issuer cash or portal redemption values", "https://sovereignpoints.com", "secondary", "Conservative figures use the issuer's own cash or portal floor where one is published, otherwise a published low-end travel valuation.")

    valuations = [
        valuation("chase-ur", 1.0, 2.1, 2.05, tpg, "Conservative is Chase's 1¢ cash/portal floor. Optimistic is TPG's December 2026 transfer valuation of 2.1¢."),
        valuation("amex-mr", 0.6, 2.2, 2.0, tpg, "Conservative is Amex statement-credit value around 0.6¢. Optimistic uses Upgraded Points' December 2026 figure of 2.2¢; TPG lists 2.0¢."),
        valuation("capital-one", 1.0, 1.85, 1.85, tpg, "Conservative is Capital One's 1¢ travel value. Optimistic is TPG's December 2026 valuation of 1.85¢."),
        valuation("citi-ty", 1.0, 1.95, 1.8, tpg, "Conservative is Citi's 1¢ cash value on Double Cash. Optimistic is TPG's December 2026 valuation of 1.95¢. No-annual-fee cards transfer at a lower ratio."),
        valuation("bilt", 1.25, 2.2, 2.2, tpg, "Conservative is Bilt Travel portal value of 1.25¢. Optimistic is TPG's December 2026 valuation of 2.2¢. TPG discloses that its founder is a Bilt advisor and investor."),
        valuation("wells-fargo", 1.0, 1.8, 1.8, tpg, "Conservative is Wells Fargo's 1¢ cash value. Optimistic is TPG's December 2026 valuation of 1.8¢."),
        valuation("rove", 1.0, 2.05, 2.05, tpg, "Rove has no published cash floor. Conservative is shown at 1.0¢ as a planning floor and marked as an estimate. Optimistic is TPG's December 2026 valuation of 2.05¢.", verification="unverified"),
        valuation("aerlingus", 1.0, 1.35, 1.35, tpg, "Avios valuation from TPG December 2026."),
        valuation("ba", 1.0, 1.35, 1.35, tpg, "Avios valuation from TPG December 2026."),
        valuation("iberia", 1.0, 1.35, 1.35, tpg, "Avios valuation from TPG December 2026."),
        valuation("qatar", 1.0, 1.35, 1.35, tpg, "Avios valuation from TPG December 2026."),
        valuation("finnair", 1.0, 1.35, 1.35, tpg, "Avios valuation from TPG December 2026."),
        valuation("aeroplan", 1.0, 1.4, 1.4, tpg, "TPG December 2026."),
        valuation("flyingblue", 1.0, 1.45, 1.45, tpg, "TPG December 2026."),
        valuation("lifemiles", 1.0, 1.65, 1.65, tpg, "TPG December 2026."),
        valuation("united", 1.0, 1.2, 1.2, tpg, "TPG December 2026."),
        valuation("delta", 1.0, 1.2, 1.2, tpg, "TPG December 2026."),
        valuation("virginatlantic", 1.0, 1.5, 1.5, tpg, "TPG December 2026."),
        valuation("krisflyer", 1.0, 1.25, 1.25, tpg, "TPG December 2026."),
        valuation("southwest", 1.0, 1.25, 1.25, tpg, "TPG December 2026."),
        valuation("jetblue", 1.0, 1.35, 1.35, tpg, "TPG December 2026."),
        valuation("american", 1.0, 1.45, 1.45, tpg, "TPG December 2026."),
        valuation("ana", 1.0, 1.3, 1.3, tpg, "TPG December 2026."),
        valuation("cathay", 1.0, 1.3, 1.3, tpg, "TPG December 2026."),
        valuation("emirates", 0.8, 1.0, 1.0, tpg, "TPG December 2026."),
        valuation("etihad", 0.8, 1.1, 1.1, tpg, "TPG December 2026."),
        valuation("turkish", 0.8, 1.1, 1.1, tpg, "TPG December 2026."),
        valuation("qantas", 1.0, 1.25, 1.25, tpg, "TPG December 2026."),
        valuation("atmos", 1.0, 1.6, 1.6, tpg, "TPG December 2026."),
        valuation("aeromexico", 0.6, 0.8, 0.8, tpg, "TPG December 2026."),
        valuation("frontier", 0.8, 1.3, 1.3, tpg, "TPG December 2026."),
        valuation("hyatt", 1.2, 1.65, 1.65, tpg, "TPG December 2026 hotel valuation."),
        valuation("marriott", 0.5, 0.7, 0.7, tpg, "TPG December 2026."),
        valuation("hilton", 0.3, 0.4, 0.4, tpg, "TPG December 2026."),
        valuation("ihg", 0.4, 0.55, 0.55, tpg, "TPG December 2026."),
        valuation("wyndham", 0.4, 0.55, 0.55, tpg, "TPG December 2026."),
        valuation("choice", 0.6, 0.8, 0.8, tpg, "TPG December 2026."),
        valuation("accor", 2.0, 2.2, 2.2, tpg, "Accor points have a published euro redemption value. TPG lists 2.2¢ for December 2026."),
        valuation("jal", 1.0, 1.3, 1.3, src("Planning estimate; TPG December 2026 did not publish a JAL figure in the fetched table", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified", last="2026-12-01"), "No TPG December 2026 figure was available in the source table. Treat as an estimate.", verification="unverified"),
        valuation("copa", 1.0, 1.3, 1.3, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("eva", 1.0, 1.3, 1.3, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("tap", 1.0, 1.2, 1.2, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("thai", 1.0, 1.2, 1.2, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("milesandmore", 1.0, 1.3, 1.3, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("virginred", 1.0, 1.5, 1.5, tpg, "Virgin Red points can be used with Virgin Atlantic. Valued with Virgin Atlantic as a planning estimate.", verification="unverified"),
        valuation("iprefer", 0.5, 0.8, 0.6, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "No TPG December 2026 figure was available. Treat as an estimate.", verification="unverified"),
        valuation("lhw", 1.0, 2.0, 1.5, src("Planning estimate", "https://thepointsguy.com/loyalty-programs/monthly-valuations", "unverified"), "Leaders Club points are not in TPG's December 2026 table. Treat as an estimate.", verification="unverified"),
        valuation("amtrak", 2.0, 2.9, 2.5, src("Planning estimate", "https://www.amtrak.com/guestrewards", "unverified"), "Amtrak points are often cited near 2.5–2.9¢. Treat as an estimate.", verification="unverified"),
        valuation("fanatics", 1.0, 1.0, 1.0, amex_src, "Amex transfers 1,000 Membership Rewards points to 10 FanCash. FanCash is a shopping credit, not a travel currency."),
    ]

    # silence unused
    _ = issuer_floor

    flight_estimates = []
    # region, cabin, partner, miles, cash, source note
    bands = {
        "domestic": {
            "economy": (12500, 25000, 280),
            "premium": (20000, 40000, 520),
            "business": (25000, 55000, 780),
            "first": (35000, 70000, 1100),
        },
        "caribbean": {
            "economy": (15000, 30000, 380),
            "premium": (25000, 45000, 700),
            "business": (35000, 70000, 1200),
            "first": (50000, 90000, 1800),
        },
        "europe": {
            "economy": (22000, 45000, 750),
            "premium": (40000, 70000, 1600),
            "business": (60000, 120000, 3800),
            "first": (90000, 160000, 7000),
        },
        "asia": {
            "economy": (35000, 60000, 1100),
            "premium": (55000, 90000, 2400),
            "business": (75000, 140000, 5500),
            "first": (110000, 180000, 12000),
        },
        "southamerica": {
            "economy": (25000, 45000, 800),
            "premium": (40000, 70000, 1600),
            "business": (55000, 110000, 3200),
            "first": (80000, 140000, 5500),
        },
        "oceania": {
            "economy": (40000, 70000, 1400),
            "premium": (65000, 100000, 2800),
            "business": (80000, 150000, 7000),
            "first": (120000, 200000, 14000),
        },
        "middleeast": {
            "economy": (35000, 60000, 1100),
            "premium": (55000, 90000, 2400),
            "business": (75000, 140000, 5500),
            "first": (110000, 190000, 11000),
        },
    }
    partners_for_region = {
        "domestic": ["united", "delta", "american", "jetblue", "southwest", "aeroplan", "turkish", "lifemiles"],
        "caribbean": ["united", "delta", "american", "jetblue", "flyingblue", "ba", "aeroplan"],
        "europe": ["virginatlantic", "flyingblue", "aeroplan", "united", "ba", "iberia", "aerlingus", "turkish", "lifemiles", "ana", "qatar"],
        "asia": ["ana", "jal", "cathay", "krisflyer", "aeroplan", "united", "american", "qatar", "eva"],
        "southamerica": ["american", "united", "copa", "lifemiles", "aeromexico", "delta"],
        "oceania": ["qantas", "united", "american", "aeroplan", "cathay"],
        "middleeast": ["qatar", "emirates", "etihad", "turkish", "united", "aeroplan"],
    }
    estimate_src = src(
        "Typical saver-award ranges compiled from published program charts and December 2026 award-travel reporting",
        "https://thepointsguy.com/loyalty-programs/monthly-valuations",
        "unverified",
        "These are planning estimates, not live award prices. Confirm the partner award chart and current availability before transferring.",
    )
    for region, cabins in bands.items():
        for cabin, (low, high, cash) in cabins.items():
            flight_estimates.append({
                "id": f"{region}-{cabin}",
                "region": region,
                "cabin": cabin,
                "milesLow": low,
                "milesHigh": high,
                "typicalCashUSD": cash,
                "oneWay": True,
                "source": estimate_src,
                "lastVerified": VERIFIED,
                "verification": "unverified",
            })

    hotel_src_hyatt = src("World of Hyatt award chart, as published by The Points Guy on 2026-05-20", "https://thepointsguy.com/loyalty-programs/hyatt-award-chart", "secondary", last="2026-05-20")
    hotel_src_wyndham = src("Wyndham Rewards award tiers effective 2026-09-15", "https://help.wyndhamrewards.com/s/article/What-changes-were-made-to-Award-Night-redemption-tiers?language=en_US", "official", last="2026-09-15")
    hotel_src_dynamic = src("Typical dynamic award ranges from Frequent Miler, TPG, and program reporting", "https://frequentmiler.com/choice-privileges-complete-guide/", "unverified", "Marriott, Hilton, IHG, Choice, and Accor do not publish a single fixed chart that maps cleanly to every city. Figures are estimates.")

    hotel_estimates = [
        {"programId": "hyatt", "tier": "budget", "pointsLow": 3000, "pointsHigh": 15000, "typicalCashUSD": 140, "chartBased": True, "source": hotel_src_hyatt, "lastVerified": "2026-05-20", "verification": "secondary"},
        {"programId": "hyatt", "tier": "midscale", "pointsLow": 8000, "pointsHigh": 25000, "typicalCashUSD": 220, "chartBased": True, "source": hotel_src_hyatt, "lastVerified": "2026-05-20", "verification": "secondary"},
        {"programId": "hyatt", "tier": "upscale", "pointsLow": 15000, "pointsHigh": 40000, "typicalCashUSD": 380, "chartBased": True, "source": hotel_src_hyatt, "lastVerified": "2026-05-20", "verification": "secondary"},
        {"programId": "hyatt", "tier": "luxury", "pointsLow": 25000, "pointsHigh": 75000, "typicalCashUSD": 750, "chartBased": True, "source": hotel_src_hyatt, "lastVerified": "2026-05-20", "verification": "secondary"},
        {"programId": "wyndham", "tier": "budget", "pointsLow": 5000, "pointsHigh": 15000, "typicalCashUSD": 110, "chartBased": True, "source": hotel_src_wyndham, "lastVerified": "2026-09-15", "verification": "official"},
        {"programId": "wyndham", "tier": "midscale", "pointsLow": 15000, "pointsHigh": 30000, "typicalCashUSD": 180, "chartBased": True, "source": hotel_src_wyndham, "lastVerified": "2026-09-15", "verification": "official"},
        {"programId": "wyndham", "tier": "upscale", "pointsLow": 30000, "pointsHigh": 45000, "typicalCashUSD": 280, "chartBased": True, "source": hotel_src_wyndham, "lastVerified": "2026-09-15", "verification": "official"},
        {"programId": "wyndham", "tier": "luxury", "pointsLow": 30000, "pointsHigh": 45000, "typicalCashUSD": 420, "chartBased": True, "source": hotel_src_wyndham, "lastVerified": "2026-09-15", "verification": "official"},
        {"programId": "marriott", "tier": "budget", "pointsLow": 15000, "pointsHigh": 30000, "typicalCashUSD": 140, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "marriott", "tier": "midscale", "pointsLow": 25000, "pointsHigh": 50000, "typicalCashUSD": 230, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "marriott", "tier": "upscale", "pointsLow": 40000, "pointsHigh": 80000, "typicalCashUSD": 400, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "marriott", "tier": "luxury", "pointsLow": 70000, "pointsHigh": 120000, "typicalCashUSD": 800, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "hilton", "tier": "budget", "pointsLow": 20000, "pointsHigh": 40000, "typicalCashUSD": 140, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "hilton", "tier": "midscale", "pointsLow": 35000, "pointsHigh": 60000, "typicalCashUSD": 230, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "hilton", "tier": "upscale", "pointsLow": 50000, "pointsHigh": 90000, "typicalCashUSD": 400, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "hilton", "tier": "luxury", "pointsLow": 80000, "pointsHigh": 150000, "typicalCashUSD": 850, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "ihg", "tier": "budget", "pointsLow": 12000, "pointsHigh": 25000, "typicalCashUSD": 130, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "ihg", "tier": "midscale", "pointsLow": 20000, "pointsHigh": 40000, "typicalCashUSD": 210, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "ihg", "tier": "upscale", "pointsLow": 35000, "pointsHigh": 70000, "typicalCashUSD": 360, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "ihg", "tier": "luxury", "pointsLow": 60000, "pointsHigh": 100000, "typicalCashUSD": 700, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "choice", "tier": "budget", "pointsLow": 6000, "pointsHigh": 15000, "typicalCashUSD": 100, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "choice", "tier": "midscale", "pointsLow": 8000, "pointsHigh": 25000, "typicalCashUSD": 160, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "choice", "tier": "upscale", "pointsLow": 15000, "pointsHigh": 35000, "typicalCashUSD": 260, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "choice", "tier": "luxury", "pointsLow": 25000, "pointsHigh": 50000, "typicalCashUSD": 400, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "accor", "tier": "budget", "pointsLow": 2000, "pointsHigh": 4000, "typicalCashUSD": 120, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "accor", "tier": "midscale", "pointsLow": 4000, "pointsHigh": 8000, "typicalCashUSD": 200, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "accor", "tier": "upscale", "pointsLow": 8000, "pointsHigh": 16000, "typicalCashUSD": 350, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
        {"programId": "accor", "tier": "luxury", "pointsLow": 14000, "pointsHigh": 28000, "typicalCashUSD": 700, "chartBased": False, "source": hotel_src_dynamic, "lastVerified": VERIFIED, "verification": "unverified"},
    ]

    sweet_spots = [
        {"id": "hyatt-chart", "title": "World of Hyatt still publishes an award chart", "kind": "hotel", "partnerId": "hyatt", "programIds": ["chase-ur", "bilt"], "detail": "Hyatt Category 1–4 nights remain one of the clearest uses of Chase or Bilt points. Confirm the category and the night's price level on hyatt.com.", "source": hotel_src_hyatt, "verification": "secondary"},
        {"id": "virgin-delta-one", "title": "Virgin Atlantic Flying Club for Delta One", "kind": "flight", "partnerId": "virginatlantic", "programIds": ["chase-ur", "amex-mr", "citi-ty", "bilt"], "detail": "When saver space exists, Virgin points can book Delta One at a lower price than Delta SkyMiles. Confirm the seat on virginatlantic.com before transferring.", "source": src("Award-travel reporting; live prices vary", "https://thepointsguy.com/loyalty-programs/current-transfer-bonuses", "unverified"), "verification": "unverified"},
        {"id": "ana-virgin", "title": "ANA awards booked with Virgin Atlantic points", "kind": "flight", "partnerId": "virginatlantic", "programIds": ["chase-ur", "amex-mr", "citi-ty", "bilt"], "detail": "Virgin Atlantic has published partner awards on ANA. Prices and fuel surcharges change; confirm the current chart before transferring.", "source": src("Award-travel reporting", "https://thepointsguy.com", "unverified"), "verification": "unverified"},
        {"id": "turkish-united", "title": "Turkish Miles&Smiles for United domestic awards", "kind": "flight", "partnerId": "turkish", "programIds": ["capital-one", "citi-ty", "bilt", "rove"], "detail": "Turkish has published a partner chart that can price some United domestic awards below United's own dynamic rates. Confirm the current Miles&Smiles chart.", "source": src("Award-travel reporting", "https://thepointsguy.com", "unverified"), "verification": "unverified"},
        {"id": "ba-shorthaul", "title": "British Airways Avios on short nonstop flights", "kind": "flight", "partnerId": "ba", "programIds": ["chase-ur", "amex-mr", "capital-one", "bilt", "wells-fargo"], "detail": "Avios distance pricing can be efficient on short American, Alaska, or Aer Lingus flights. Taxes and peak dates change the math.", "source": src("Award-travel reporting", "https://thepointsguy.com", "unverified"), "verification": "unverified"},
        {"id": "iberia-madrid", "title": "Iberia off-peak awards to Madrid", "kind": "flight", "partnerId": "iberia", "programIds": ["chase-ur", "amex-mr", "bilt", "wells-fargo"], "detail": "Iberia publishes off-peak prices from the US East Coast to Madrid. Confirm dates and the current chart.", "source": src("Award-travel reporting", "https://thepointsguy.com", "unverified"), "verification": "unverified"},
        {"id": "aeroplan-stopover", "title": "Aeroplan stopovers on one-way awards", "kind": "flight", "partnerId": "aeroplan", "programIds": ["chase-ur", "amex-mr", "capital-one", "bilt", "rove"], "detail": "Aeroplan allows a stopover on many one-way awards for extra points. Confirm the current stopover fee and routing rules.", "source": src("Award-travel reporting", "https://thepointsguy.com", "unverified"), "verification": "unverified"},
        {"id": "wyndham-vacasa", "title": "Wyndham points for Vacasa rentals", "kind": "hotel", "partnerId": "wyndham", "programIds": ["chase-ur", "capital-one", "citi-ty", "bilt", "wells-fargo"], "detail": "Wyndham has allowed points bookings on some Vacasa rentals. Availability and pricing change; confirm on Wyndham's site.", "source": src("Award-travel reporting", "https://www.wyndhamhotels.com/wyndham-rewards/redeem", "unverified"), "verification": "unverified"},
        {"id": "choice-nordic", "title": "Choice Privileges in Scandinavia", "kind": "hotel", "partnerId": "choice", "programIds": ["amex-mr", "capital-one", "citi-ty", "wells-fargo"], "detail": "Choice hotels in Norway, Sweden, and Denmark have sometimes priced well below cash rates. Japan and other markets have moved; always check the live points price.", "source": src("Choice Privileges reporting", "https://thepointsguy.com/loyalty-programs/redeem-choice-privileges-points", "unverified"), "verification": "unverified"},
        {"id": "flyingblue-promo", "title": "Flying Blue Promo Rewards", "kind": "flight", "partnerId": "flyingblue", "programIds": ["chase-ur", "amex-mr", "capital-one", "citi-ty", "bilt", "wells-fargo", "rove"], "detail": "Air France-KLM publishes monthly Promo Rewards with discounted award prices on select routes. Check the current month before transferring.", "source": src("Flying Blue Promo Rewards", "https://www.flyingblue.com", "unverified"), "verification": "unverified"},
    ]

    airports = [
        {"code": "JFK", "city": "New York", "region": "us"},
        {"code": "EWR", "city": "Newark", "region": "us"},
        {"code": "LGA", "city": "New York", "region": "us"},
        {"code": "BOS", "city": "Boston", "region": "us"},
        {"code": "IAD", "city": "Washington", "region": "us"},
        {"code": "DCA", "city": "Washington", "region": "us"},
        {"code": "ATL", "city": "Atlanta", "region": "us"},
        {"code": "MIA", "city": "Miami", "region": "us"},
        {"code": "MCO", "city": "Orlando", "region": "us"},
        {"code": "ORD", "city": "Chicago", "region": "us"},
        {"code": "DFW", "city": "Dallas", "region": "us"},
        {"code": "IAH", "city": "Houston", "region": "us"},
        {"code": "DEN", "city": "Denver", "region": "us"},
        {"code": "PHX", "city": "Phoenix", "region": "us"},
        {"code": "LAS", "city": "Las Vegas", "region": "us"},
        {"code": "LAX", "city": "Los Angeles", "region": "us"},
        {"code": "SFO", "city": "San Francisco", "region": "us"},
        {"code": "SEA", "city": "Seattle", "region": "us"},
        {"code": "YYZ", "city": "Toronto", "region": "canada"},
        {"code": "YVR", "city": "Vancouver", "region": "canada"},
        {"code": "MEX", "city": "Mexico City", "region": "caribbean"},
        {"code": "CUN", "city": "Cancun", "region": "caribbean"},
        {"code": "SJU", "city": "San Juan", "region": "caribbean"},
        {"code": "LHR", "city": "London", "region": "europe"},
        {"code": "CDG", "city": "Paris", "region": "europe"},
        {"code": "AMS", "city": "Amsterdam", "region": "europe"},
        {"code": "FRA", "city": "Frankfurt", "region": "europe"},
        {"code": "MAD", "city": "Madrid", "region": "europe"},
        {"code": "FCO", "city": "Rome", "region": "europe"},
        {"code": "LIS", "city": "Lisbon", "region": "europe"},
        {"code": "DUB", "city": "Dublin", "region": "europe"},
        {"code": "ZRH", "city": "Zurich", "region": "europe"},
        {"code": "HND", "city": "Tokyo", "region": "asia"},
        {"code": "NRT", "city": "Tokyo", "region": "asia"},
        {"code": "ICN", "city": "Seoul", "region": "asia"},
        {"code": "HKG", "city": "Hong Kong", "region": "asia"},
        {"code": "SIN", "city": "Singapore", "region": "asia"},
        {"code": "BKK", "city": "Bangkok", "region": "asia"},
        {"code": "DEL", "city": "Delhi", "region": "asia"},
        {"code": "SYD", "city": "Sydney", "region": "oceania"},
        {"code": "AKL", "city": "Auckland", "region": "oceania"},
        {"code": "GRU", "city": "Sao Paulo", "region": "southamerica"},
        {"code": "EZE", "city": "Buenos Aires", "region": "southamerica"},
        {"code": "BOG", "city": "Bogota", "region": "southamerica"},
        {"code": "LIM", "city": "Lima", "region": "southamerica"},
        {"code": "DXB", "city": "Dubai", "region": "middleeast"},
        {"code": "DOH", "city": "Doha", "region": "middleeast"},
        {"code": "AUH", "city": "Abu Dhabi", "region": "middleeast"},
        {"code": "JNB", "city": "Johannesburg", "region": "middleeast"},
        {"code": "CPT", "city": "Cape Town", "region": "middleeast"},
    ]

    cities = [
        {"name": "New York", "tier": "luxury", "aliases": ["nyc", "manhattan", "brooklyn"]},
        {"name": "Paris", "tier": "luxury", "aliases": ["paris france"]},
        {"name": "London", "tier": "luxury", "aliases": []},
        {"name": "Tokyo", "tier": "upscale", "aliases": []},
        {"name": "Singapore", "tier": "luxury", "aliases": []},
        {"name": "Hong Kong", "tier": "luxury", "aliases": []},
        {"name": "Dubai", "tier": "luxury", "aliases": []},
        {"name": "Maldives", "tier": "luxury", "aliases": []},
        {"name": "Bora Bora", "tier": "luxury", "aliases": []},
        {"name": "Los Angeles", "tier": "upscale", "aliases": ["la"]},
        {"name": "San Francisco", "tier": "upscale", "aliases": ["sf"]},
        {"name": "Chicago", "tier": "upscale", "aliases": []},
        {"name": "Miami", "tier": "upscale", "aliases": []},
        {"name": "Boston", "tier": "upscale", "aliases": []},
        {"name": "Washington", "tier": "upscale", "aliases": ["dc", "washington dc"]},
        {"name": "Seattle", "tier": "upscale", "aliases": []},
        {"name": "Austin", "tier": "midscale", "aliases": []},
        {"name": "Denver", "tier": "midscale", "aliases": []},
        {"name": "Atlanta", "tier": "midscale", "aliases": []},
        {"name": "Dallas", "tier": "midscale", "aliases": []},
        {"name": "Phoenix", "tier": "midscale", "aliases": []},
        {"name": "Orlando", "tier": "midscale", "aliases": []},
        {"name": "Las Vegas", "tier": "upscale", "aliases": ["vegas"]},
        {"name": "Honolulu", "tier": "upscale", "aliases": ["hawaii"]},
        {"name": "Cancun", "tier": "upscale", "aliases": []},
        {"name": "Rome", "tier": "upscale", "aliases": []},
        {"name": "Madrid", "tier": "upscale", "aliases": []},
        {"name": "Lisbon", "tier": "midscale", "aliases": []},
        {"name": "Amsterdam", "tier": "upscale", "aliases": []},
        {"name": "Barcelona", "tier": "upscale", "aliases": []},
        {"name": "Dublin", "tier": "midscale", "aliases": []},
        {"name": "Sydney", "tier": "upscale", "aliases": []},
        {"name": "Mexico City", "tier": "midscale", "aliases": []},
        {"name": "Toronto", "tier": "upscale", "aliases": []},
        {"name": "Bangkok", "tier": "midscale", "aliases": []},
        {"name": "Seoul", "tier": "upscale", "aliases": []},
        {"name": "Cape Town", "tier": "upscale", "aliases": []},
        {"name": "Small town / roadside", "tier": "budget", "aliases": ["road trip", "interstate"]},
    ]

    catalog = {
        "schemaVersion": 1,
        "datasetVersion": "2026.12.29.2",
        "publishedAt": "2026-12-29",
        "lastVerified": VERIFIED,
        "remoteCatalogURL": None,
        "disclaimer": "Transfer ratios, bonuses, valuations, and award prices change. Confirm every figure on the issuer or partner page before you transfer. Award estimates are not live availability or live cash prices.",
        "programs": programs,
        "cards": cards,
        "loyaltyPrograms": loyalty_programs,
        "transfers": transfers,
        "bonuses": bonuses,
        "upcomingChanges": upcoming,
        "valuations": valuations,
        "flightEstimates": flight_estimates,
        "hotelEstimates": hotel_estimates,
        "sweetSpots": sweet_spots,
        "airports": airports,
        "cities": cities,
        "flightPartnersByRegion": partners_for_region,
    }

    OUT.write_text(json.dumps(catalog, indent=2) + "\n")
    print(f"Wrote {OUT}")
    print(f"programs={len(programs)} cards={len(cards)} partners={len(loyalty_programs)} transfers={len(transfers)} bonuses={len(bonuses)}")


if __name__ == "__main__":
    main()
