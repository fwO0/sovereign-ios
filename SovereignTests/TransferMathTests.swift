import XCTest
@testable import Sovereign

@MainActor
final class TransferMathTests: XCTestCase {
    func testOneToOneTransfer() {
        XCTAssertEqual(TransferMath.partnerPoints(bankPoints: 10_000, ratioFrom: 1, ratioTo: 1), 10_000)
    }

    func testAmexHiltonRatioAndBonus() {
        let base = TransferMath.partnerPoints(bankPoints: 1_000, ratioFrom: 1, ratioTo: 2)
        XCTAssertEqual(base, 2_000)
        let boosted = TransferMath.partnerPoints(bankPoints: 1_000, ratioFrom: 1, ratioTo: 2, bonusPercent: 30)
        XCTAssertEqual(boosted, 2_600)
    }

    func testCapitalOneCopaBonus() {
        let base = TransferMath.partnerPoints(bankPoints: 1_000, ratioFrom: 4, ratioTo: 3)
        XCTAssertEqual(base, 750)
        let boosted = TransferMath.partnerPoints(bankPoints: 1_000, ratioFrom: 4, ratioTo: 3, bonusPercent: 30)
        XCTAssertEqual(boosted, 975)
    }

    func testChaseVirginBonus() {
        let boosted = TransferMath.partnerPoints(bankPoints: 1_000, ratioFrom: 1, ratioTo: 1, bonusPercent: 40)
        XCTAssertEqual(boosted, 1_400)
    }

    func testBankPointsNeededRoundsUpToIncrement() {
        let needed = TransferMath.bankPointsNeeded(
            partnerPoints: 15_000,
            ratioFrom: 1,
            ratioTo: 1,
            bonusPercent: 40,
            minimum: 1_000,
            increment: 1_000
        )
        XCTAssertEqual(needed, 11_000)
    }

    func testBonusHidesAfterEndDate() throws {
        let bonus = TransferBonus(
            id: "t",
            fromProgramId: "chase-ur",
            toProgramId: "virginatlantic",
            bonusPercent: 40,
            bonusPercentMax: 40,
            startDate: "2026-11-17",
            endDate: "2026-12-30",
            targeted: false,
            appliesAutomatically: true,
            notes: "",
            source: SourceRef(name: "test", url: "https://example.com", lastVerified: "2026-12-29", verification: "secondary", note: nil),
            lastVerified: "2026-12-29",
            verification: "secondary"
        )
        let during = try XCTUnwrap(TransferMath.parseDay("2026-12-29"))
        let after = try XCTUnwrap(TransferMath.parseDay("2026-12-31"))
        XCTAssertTrue(TransferMath.isBonusActive(bonus, on: during))
        XCTAssertFalse(TransferMath.isBonusActive(bonus, on: after))
        XCTAssertEqual(TransferMath.activeBonuses([bonus], on: after).count, 0)
    }

    func testBiltHyattRatioChangesOnJanuaryFirst() throws {
        let transfer = TransferPartner(
            id: "bilt__hyatt",
            fromProgramId: "bilt",
            toProgramId: "hyatt",
            ratioFrom: 1,
            ratioTo: 1,
            minimum: 2_000,
            increment: 1_000,
            typicalTime: "48 hours",
            quirks: [],
            howTo: [],
            ratioRules: [
                RatioRule(cardTier: nil, ratioFrom: 1, ratioTo: 1, effectiveFrom: "2020-01-01", effectiveTo: "2026-12-31"),
                RatioRule(cardTier: nil, ratioFrom: 4, ratioTo: 3, effectiveFrom: "2027-01-01", effectiveTo: nil)
            ],
            source: SourceRef(name: "test", url: "https://example.com", lastVerified: "2026-12-29", verification: "official", note: nil),
            lastVerified: "2026-12-29",
            verification: "official"
        )
        let dec = try XCTUnwrap(TransferMath.parseDay("2026-12-31"))
        let jan = try XCTUnwrap(TransferMath.parseDay("2027-01-01"))
        let before = TransferMath.ratio(for: transfer, cards: [], on: dec)
        let after = TransferMath.ratio(for: transfer, cards: [], on: jan)
        XCTAssertEqual(before.from, 1)
        XCTAssertEqual(before.to, 1)
        XCTAssertEqual(after.from, 4)
        XCTAssertEqual(after.to, 3)
    }

    func testChaseHyattDependsOnCard() throws {
        let transfer = TransferPartner(
            id: "chase-ur__hyatt",
            fromProgramId: "chase-ur",
            toProgramId: "hyatt",
            ratioFrom: 4,
            ratioTo: 3,
            minimum: 1_000,
            increment: 1_000,
            typicalTime: "next day",
            quirks: [],
            howTo: [],
            ratioRules: [
                RatioRule(cardTier: "reserve", ratioFrom: 1, ratioTo: 1, effectiveFrom: "2026-10-01", effectiveTo: nil),
                RatioRule(cardTier: "preferred", ratioFrom: 4, ratioTo: 3, effectiveFrom: "2026-10-01", effectiveTo: nil)
            ],
            source: SourceRef(name: "test", url: "https://example.com", lastVerified: "2026-12-29", verification: "official", note: nil),
            lastVerified: "2026-12-29",
            verification: "official"
        )
        let preferred = CreditCard(id: "chase-sapphire-preferred", name: "CSP", issuer: "Chase", programId: "chase-ur", annualFee: 95, canTransfer: true, transferTier: "preferred", notes: nil)
        let reserve = CreditCard(id: "chase-sapphire-reserve", name: "CSR", issuer: "Chase", programId: "chase-ur", annualFee: 795, canTransfer: true, transferTier: "reserve", notes: nil)
        let day = try XCTUnwrap(TransferMath.parseDay("2026-12-29"))
        let preferredRatio = TransferMath.ratio(for: transfer, cards: [preferred], on: day)
        let reserveRatio = TransferMath.ratio(for: transfer, cards: [reserve], on: day)
        XCTAssertEqual(preferredRatio.from, 4)
        XCTAssertEqual(preferredRatio.to, 3)
        XCTAssertEqual(reserveRatio.from, 1)
        XCTAssertEqual(reserveRatio.to, 1)
    }

    func testCitiPremiumBeatsNoFee() throws {
        let transfer = TransferPartner(
            id: "citi-ty__united-missing",
            fromProgramId: "citi-ty",
            toProgramId: "flyingblue",
            ratioFrom: 1_000,
            ratioTo: 1_000,
            minimum: 1_000,
            increment: 1_000,
            typicalTime: "1-14 days",
            quirks: [],
            howTo: [],
            ratioRules: [
                RatioRule(cardTier: "premium", ratioFrom: 1_000, ratioTo: 1_000, effectiveFrom: nil, effectiveTo: nil),
                RatioRule(cardTier: "standard", ratioFrom: 1_000, ratioTo: 700, effectiveFrom: nil, effectiveTo: nil)
            ],
            source: SourceRef(name: "test", url: "https://example.com", lastVerified: "2026-12-29", verification: "official", note: nil),
            lastVerified: "2026-12-29",
            verification: "official"
        )
        let premier = CreditCard(id: "citi-strata-premier", name: "Premier", issuer: "Citi", programId: "citi-ty", annualFee: 95, canTransfer: true, transferTier: "premium", notes: nil)
        let doubleCash = CreditCard(id: "citi-double-cash", name: "Double Cash", issuer: "Citi", programId: "citi-ty", annualFee: 0, canTransfer: true, transferTier: "standard", notes: nil)
        let day = Date()
        let premium = TransferMath.ratio(for: transfer, cards: [premier], on: day)
        let standard = TransferMath.ratio(for: transfer, cards: [doubleCash], on: day)
        XCTAssertEqual(premium.to, 1_000)
        XCTAssertEqual(standard.to, 700)
    }
}
