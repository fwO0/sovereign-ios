import XCTest
@testable import Sovereign

@MainActor
final class RankingEngineTests: XCTestCase {
    func testCatalogLoadsAndContainsEveryMajorProgram() throws {
        let catalog = try loadCatalog()
        let ids = Set(catalog.programs.map(\.id))
        XCTAssertEqual(ids, ["chase-ur", "amex-mr", "capital-one", "citi-ty", "bilt", "wells-fargo", "rove"])
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "chase-ur" }.count, 16)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "amex-mr" }.count, 21)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "capital-one" }.count, 23)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "citi-ty" }.count, 21)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "bilt" }.count, 28)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "wells-fargo" }.count, 11)
        XCTAssertEqual(catalog.transfers.filter { $0.fromProgramId == "rove" }.count, 22)
    }

    func testExpiredBonusIsExcludedFromActiveList() throws {
        let catalog = try loadCatalog()
        let day = try XCTUnwrap(TransferMath.parseDay("2026-12-29"))
        let active = TransferMath.activeBonuses(catalog.bonuses, on: day)
        XCTAssertFalse(active.contains { $0.id == "rove-turkish-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "chase-virgin-40-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "amex-hilton-30-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "capitalone-copa-30-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "rove-copa-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "rove-jal-2026-12" })
        XCTAssertTrue(active.contains { $0.id == "chase-aeroplan-card-10-2026" })
        let afterVirgin = try XCTUnwrap(TransferMath.parseDay("2026-12-31"))
        let stillOpen = TransferMath.activeBonuses(catalog.bonuses, on: afterVirgin)
        XCTAssertFalse(stillOpen.contains { $0.id == "chase-virgin-40-2026-12" })
        XCTAssertTrue(stillOpen.contains { $0.id == "amex-hilton-30-2026-12" })
        let newYear = try XCTUnwrap(TransferMath.parseDay("2027-01-01"))
        XCTAssertTrue(TransferMath.activeBonuses(catalog.bonuses, on: newYear).isEmpty)
    }

    func testCatalogBiltHyattRatioUsesEffectiveDates() throws {
        let catalog = try loadCatalog()
        let transfer = try XCTUnwrap(catalog.transfers.first { $0.id == "bilt__hyatt" })
        let dec = try XCTUnwrap(TransferMath.parseDay("2026-12-31"))
        let jan = try XCTUnwrap(TransferMath.parseDay("2027-01-01"))
        let before = TransferMath.ratio(for: transfer, cards: [], on: dec)
        let after = TransferMath.ratio(for: transfer, cards: [], on: jan)
        XCTAssertEqual(before.from, 1)
        XCTAssertEqual(before.to, 1)
        XCTAssertEqual(after.from, 4)
        XCTAssertEqual(after.to, 3)
        XCTAssertTrue(catalog.upcomingChanges.contains { $0.id == "bilt-hyatt-4-3-2027" && $0.effectiveDate == "2027-01-01" })
    }

    func testFlightRankingPrefersBetterValueAndUsesWallet() throws {
        let catalog = try loadCatalog()
        let wallet = WalletSnapshot(
            cardIds: ["chase-sapphire-preferred", "amex-gold"],
            balances: ["chase-ur": 120_000, "amex-mr": 80_000],
            includeRove: false
        )
        let cards = catalog.cards.filter { wallet.cardIds.contains($0.id) }
        let options = RankingEngine.flightOptions(
            origin: "JFK",
            destination: "LHR",
            cabin: .business,
            catalog: catalog,
            wallet: wallet,
            cards: cards,
            date: Date()
        )
        XCTAssertFalse(options.isEmpty)
        XCTAssertTrue(options.allSatisfy { $0.bankProgram.id == "chase-ur" || $0.bankProgram.id == "amex-mr" })
        if options.count >= 2 {
            XCTAssertGreaterThanOrEqual(options[0].score, options[1].score)
        }
        XCTAssertTrue(options.contains { $0.partner.id == "virginatlantic" && $0.bankProgram.id == "chase-ur" })
    }

    func testHotelRankingIncludesHyattForChase() throws {
        let catalog = try loadCatalog()
        let wallet = WalletSnapshot(
            cardIds: ["chase-sapphire-reserve"],
            balances: ["chase-ur": 90_000],
            includeRove: false
        )
        let cards = catalog.cards.filter { wallet.cardIds.contains($0.id) }
        let options = RankingEngine.hotelOptions(
            city: "Paris",
            nights: 3,
            catalog: catalog,
            wallet: wallet,
            cards: cards,
            date: Date()
        )
        XCTAssertTrue(options.contains { $0.partner.id == "hyatt" })
        XCTAssertTrue(options.contains { $0.partner.id == "marriott" })
        XCTAssertFalse(options.contains { $0.partner.id == "hilton" })
    }

    func testFreedomAloneCannotTransfer() throws {
        let catalog = try loadCatalog()
        let wallet = WalletSnapshot(cardIds: ["chase-freedom-unlimited"], balances: ["chase-ur": 50_000], includeRove: false)
        let cards = catalog.cards.filter { wallet.cardIds.contains($0.id) }
        let programs = RankingEngine.reachableBankPrograms(wallet: wallet, catalog: catalog, cards: cards)
        XCTAssertFalse(programs.contains("chase-ur"))
    }

    private func loadCatalog() throws -> Catalog {
        let bundle = Bundle(for: RankingEngineTests.self)
        if let url = bundle.url(forResource: "sovereign-catalog", withExtension: "json") {
            return try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: url))
        }
        let host = Bundle(for: CatalogStore.self)
        return try CatalogStore.loadBundled(bundle: host)
    }
}
