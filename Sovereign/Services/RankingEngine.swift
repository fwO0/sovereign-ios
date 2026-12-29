import Foundation

struct FlightOption: Identifiable, Hashable {
    var id: String
    var partner: LoyaltyProgram
    var bankProgram: BankProgram
    var milesLow: Int
    var milesHigh: Int
    var bankPointsLow: Int
    var bankPointsHigh: Int
    var ratioLabel: String
    var bonusPercent: Double
    var transferPath: String
    var typicalTime: String
    var estimatedCpp: Double
    var simplicity: Double
    var score: Double
    var sweetSpot: SweetSpot?
    var isEstimate: Bool
    var canCoverWithBalance: Bool
}

struct HotelOption: Identifiable, Hashable {
    var id: String
    var partner: LoyaltyProgram
    var bankProgram: BankProgram
    var pointsLow: Int
    var pointsHigh: Int
    var bankPointsLow: Int
    var bankPointsHigh: Int
    var ratioLabel: String
    var bonusPercent: Double
    var transferPath: String
    var estimatedCpp: Double
    var simplicity: Double
    var score: Double
    var sweetSpot: SweetSpot?
    var isEstimate: Bool
    var nights: Int
}

enum RankingEngine {
    static func region(origin: String, destination: String, catalog: Catalog) -> String {
        let from = airport(origin, catalog: catalog)
        let to = airport(destination, catalog: catalog)
        let destRegion = to?.region ?? inferRegion(destination)
        let originRegion = from?.region ?? inferRegion(origin)
        if destRegion == "us" && originRegion == "us" { return "domestic" }
        if destRegion == "canada" || originRegion == "canada" { return "caribbean" }
        if ["caribbean", "europe", "asia", "southamerica", "oceania", "middleeast"].contains(destRegion) {
            return destRegion
        }
        if destRegion == "us" { return originRegion == "us" ? "domestic" : originRegion }
        return "europe"
    }

    static func airport(_ raw: String, catalog: Catalog) -> Airport? {
        let q = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let exact = catalog.airports.first(where: { $0.code == q }) { return exact }
        let lower = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return catalog.airports.first { $0.city.lowercased() == lower }
    }

    static func inferRegion(_ raw: String) -> String {
        let q = raw.lowercased()
        let europe = ["london", "paris", "rome", "madrid", "lisbon", "amsterdam", "dublin", "frankfurt", "zurich"]
        let asia = ["tokyo", "seoul", "hong kong", "singapore", "bangkok", "delhi"]
        if europe.contains(where: { q.contains($0) }) { return "europe" }
        if asia.contains(where: { q.contains($0) }) { return "asia" }
        if q.contains("sydney") || q.contains("auckland") { return "oceania" }
        if q.contains("dubai") || q.contains("doha") { return "middleeast" }
        if q.contains("cancun") || q.contains("mexico") { return "caribbean" }
        return "us"
    }

    static func cityTier(_ raw: String, catalog: Catalog) -> String {
        let q = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let city = catalog.cities.first(where: { $0.name.lowercased() == q || $0.aliases.contains(q) }) {
            return city.tier
        }
        if ["new york", "paris", "london", "maldives", "dubai"].contains(where: { q.contains($0) }) {
            return "luxury"
        }
        return "upscale"
    }

    static func flightOptions(
        origin: String,
        destination: String,
        cabin: Cabin,
        catalog: Catalog,
        wallet: WalletSnapshot,
        cards: [CreditCard],
        date: Date
    ) -> [FlightOption] {
        let region = region(origin: origin, destination: destination, catalog: catalog)
        guard let estimate = catalog.flightEstimates.first(where: { $0.region == region && $0.cabin == cabin.rawValue }) else {
            return []
        }
        let reachablePartners = Set(catalog.flightPartnersByRegion[region] ?? [])
        let heldPrograms = reachableBankPrograms(wallet: wallet, catalog: catalog, cards: cards)
        var options: [FlightOption] = []

        for transfer in catalog.transfers {
            guard heldPrograms.contains(transfer.fromProgramId) else { continue }
            guard reachablePartners.contains(transfer.toProgramId) else { continue }
            guard let partner = catalog.loyaltyPrograms.first(where: { $0.id == transfer.toProgramId }),
                  partner.kind == "airline" || partner.id == "virginred" else { continue }
            guard let bank = catalog.programs.first(where: { $0.id == transfer.fromProgramId }) else { continue }

            let ratio = TransferMath.ratio(for: transfer, cards: cards, on: date)
            let bonus = TransferMath.matchingBonus(from: bank.id, to: partner.id, bonuses: catalog.bonuses, on: date)
            let bonusPercent = (bonus?.appliesAutomatically ?? true) ? (bonus?.bonusPercent ?? 0) : 0
            let minTransfer = transfer.minimum ?? bank.transferMinimum
            let increment = transfer.increment ?? bank.transferIncrement
            let bankLow = TransferMath.bankPointsNeeded(
                partnerPoints: estimate.milesLow,
                ratioFrom: ratio.from,
                ratioTo: ratio.to,
                bonusPercent: bonusPercent,
                minimum: minTransfer,
                increment: increment
            )
            let bankHigh = TransferMath.bankPointsNeeded(
                partnerPoints: estimate.milesHigh,
                ratioFrom: ratio.from,
                ratioTo: ratio.to,
                bonusPercent: bonusPercent,
                minimum: minTransfer,
                increment: increment
            )
            let cpp = TransferMath.centsPerPoint(cashUSD: estimate.typicalCashUSD, points: bankLow)
            let simplicity = simplicityScore(transfer: transfer, ratio: ratio, bonusPercent: bonusPercent)
            let valueScore = min(cpp / 3.0, 1.5)
            let score = (valueScore * 0.65) + (simplicity * 0.35)
            let path = pathLabel(bank: bank, partner: partner, ratio: ratio, bonusPercent: bonusPercent)
            let sweet = catalog.sweetSpots.first { $0.partnerId == partner.id && $0.kind == "flight" && $0.programIds.contains(bank.id) }
            let balance = wallet.balances[bank.id] ?? 0
            options.append(
                FlightOption(
                    id: "\(bank.id)-\(partner.id)",
                    partner: partner,
                    bankProgram: bank,
                    milesLow: estimate.milesLow,
                    milesHigh: estimate.milesHigh,
                    bankPointsLow: bankLow,
                    bankPointsHigh: bankHigh,
                    ratioLabel: ratioLabel(ratio),
                    bonusPercent: bonusPercent,
                    transferPath: path,
                    typicalTime: transfer.typicalTime,
                    estimatedCpp: cpp,
                    simplicity: simplicity,
                    score: score,
                    sweetSpot: sweet,
                    isEstimate: true,
                    canCoverWithBalance: balance >= bankLow
                )
            )
        }

        return options.sorted {
            if $0.canCoverWithBalance != $1.canCoverWithBalance { return $0.canCoverWithBalance && !$1.canCoverWithBalance }
            if abs($0.score - $1.score) > 0.001 { return $0.score > $1.score }
            return $0.bankPointsLow < $1.bankPointsLow
        }
    }

    static func hotelOptions(
        city: String,
        nights: Int,
        catalog: Catalog,
        wallet: WalletSnapshot,
        cards: [CreditCard],
        date: Date
    ) -> [HotelOption] {
        let tier = cityTier(city, catalog: catalog)
        let stay = max(nights, 1)
        let heldPrograms = reachableBankPrograms(wallet: wallet, catalog: catalog, cards: cards)
        let hotelIds = ["hyatt", "marriott", "hilton", "ihg", "wyndham", "choice", "accor"]
        var options: [HotelOption] = []

        for transfer in catalog.transfers {
            guard heldPrograms.contains(transfer.fromProgramId) else { continue }
            guard hotelIds.contains(transfer.toProgramId) else { continue }
            guard let estimate = catalog.hotelEstimates.first(where: { $0.programId == transfer.toProgramId && $0.tier == tier })
                    ?? catalog.hotelEstimates.first(where: { $0.programId == transfer.toProgramId && $0.tier == "upscale" })
            else { continue }
            guard let partner = catalog.loyaltyPrograms.first(where: { $0.id == transfer.toProgramId }) else { continue }
            guard let bank = catalog.programs.first(where: { $0.id == transfer.fromProgramId }) else { continue }

            let ratio = TransferMath.ratio(for: transfer, cards: cards, on: date)
            let bonus = TransferMath.matchingBonus(from: bank.id, to: partner.id, bonuses: catalog.bonuses, on: date)
            let bonusPercent = (bonus?.appliesAutomatically ?? true) ? (bonus?.bonusPercent ?? 0) : 0
            let minTransfer = transfer.minimum ?? bank.transferMinimum
            let increment = transfer.increment ?? bank.transferIncrement
            let partnerLow = estimate.pointsLow * stay
            let partnerHigh = estimate.pointsHigh * stay
            let bankLow = TransferMath.bankPointsNeeded(
                partnerPoints: partnerLow,
                ratioFrom: ratio.from,
                ratioTo: ratio.to,
                bonusPercent: bonusPercent,
                minimum: minTransfer,
                increment: increment
            )
            let bankHigh = TransferMath.bankPointsNeeded(
                partnerPoints: partnerHigh,
                ratioFrom: ratio.from,
                ratioTo: ratio.to,
                bonusPercent: bonusPercent,
                minimum: minTransfer,
                increment: increment
            )
            let cpp = TransferMath.centsPerPoint(cashUSD: estimate.typicalCashUSD * Double(stay), points: bankLow)
            let simplicity = simplicityScore(transfer: transfer, ratio: ratio, bonusPercent: bonusPercent)
            let score = (min(cpp / 2.5, 1.5) * 0.65) + (simplicity * 0.35)
            let sweet = catalog.sweetSpots.first { $0.partnerId == partner.id && $0.kind == "hotel" && $0.programIds.contains(bank.id) }
            options.append(
                HotelOption(
                    id: "\(bank.id)-\(partner.id)",
                    partner: partner,
                    bankProgram: bank,
                    pointsLow: partnerLow,
                    pointsHigh: partnerHigh,
                    bankPointsLow: bankLow,
                    bankPointsHigh: bankHigh,
                    ratioLabel: ratioLabel(ratio),
                    bonusPercent: bonusPercent,
                    transferPath: pathLabel(bank: bank, partner: partner, ratio: ratio, bonusPercent: bonusPercent),
                    estimatedCpp: cpp,
                    simplicity: simplicity,
                    score: score,
                    sweetSpot: sweet,
                    isEstimate: estimate.verification != "official" || !estimate.chartBased,
                    nights: stay
                )
            )
        }

        return options.sorted {
            if abs($0.score - $1.score) > 0.001 { return $0.score > $1.score }
            return $0.bankPointsLow < $1.bankPointsLow
        }
    }

    static func reachableBankPrograms(wallet: WalletSnapshot, catalog: Catalog, cards: [CreditCard]) -> Set<String> {
        var ids = Set<String>()
        for program in catalog.programs {
            if program.id == "rove" {
                if wallet.includeRove { ids.insert("rove") }
                continue
            }
            let held = cards.filter { wallet.cardIds.contains($0.id) && $0.programId == program.id }
            if held.contains(where: \.canTransfer) {
                ids.insert(program.id)
            }
        }
        return ids
    }

    private static func simplicityScore(transfer: TransferPartner, ratio: (from: Int, to: Int), bonusPercent: Double) -> Double {
        var score = 0.55
        if ratio.from == ratio.to { score += 0.25 }
        if ratio.to > ratio.from { score += 0.1 }
        if transfer.typicalTime.localizedCaseInsensitiveContains("instant") || transfer.typicalTime.localizedCaseInsensitiveContains("immediate") {
            score += 0.15
        }
        if bonusPercent > 0 { score += 0.05 }
        if transfer.verification != "official" && transfer.verification != "partner-official" { score -= 0.05 }
        return min(max(score, 0), 1)
    }

    private static func ratioLabel(_ ratio: (from: Int, to: Int)) -> String {
        if ratio.from == ratio.to { return "1:1" }
        let g = gcd(ratio.from, ratio.to)
        return "\(ratio.from / g):\(ratio.to / g)"
    }

    private static func pathLabel(bank: BankProgram, partner: LoyaltyProgram, ratio: (from: Int, to: Int), bonusPercent: Double) -> String {
        var path = "\(bank.shortName) → \(partner.shortName) \(ratioLabel(ratio))"
        if bonusPercent > 0 {
            path += " + \(Int(bonusPercent))% bonus"
        }
        path += " → book \(partner.shortName)"
        return path
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = abs(a), y = abs(b)
        while y != 0 { (x, y) = (y, x % y) }
        return max(x, 1)
    }
}
