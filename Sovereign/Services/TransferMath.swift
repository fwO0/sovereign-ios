import Foundation

enum TransferMath {
    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }

    static func dayString(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static func parseDay(_ value: String) -> Date? {
        let bits = value.split(separator: "-").compactMap { Int($0) }
        guard bits.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: bits[0], month: bits[1], day: bits[2]))
    }

    static func isBonusActive(_ bonus: TransferBonus, on date: Date) -> Bool {
        let day = dayString(date)
        return bonus.startDate <= day && day <= bonus.endDate
    }

    static func activeBonuses(_ bonuses: [TransferBonus], on date: Date) -> [TransferBonus] {
        bonuses.filter { isBonusActive($0, on: date) }
            .sorted { $0.endDate < $1.endDate }
    }

    static func ratio(
        for transfer: TransferPartner,
        cards: [CreditCard],
        on date: Date
    ) -> (from: Int, to: Int) {
        let day = dayString(date)
        let tiers = Set(cards.filter { $0.programId == transfer.fromProgramId }.map(\.transferTier))

        if let rules = transfer.ratioRules {
            let dated = rules.filter { rule in
                let afterStart = rule.effectiveFrom.map { $0 <= day } ?? true
                let beforeEnd = rule.effectiveTo.map { day <= $0 } ?? true
                return afterStart && beforeEnd
            }
            let matching = dated.filter { rule in
                guard let tier = rule.cardTier else { return true }
                return tiers.contains(tier)
            }
            if let best = matching.max(by: { lhs, rhs in
                (Double(lhs.ratioTo) / Double(max(lhs.ratioFrom, 1))) < (Double(rhs.ratioTo) / Double(max(rhs.ratioFrom, 1)))
            }) {
                return (best.ratioFrom, best.ratioTo)
            }
            if transfer.fromProgramId == "citi-ty",
               let standard = dated.first(where: { $0.cardTier == "standard" }) {
                return (standard.ratioFrom, standard.ratioTo)
            }
        }
        return (transfer.ratioFrom, transfer.ratioTo)
    }

    static func partnerPoints(
        bankPoints: Int,
        ratioFrom: Int,
        ratioTo: Int,
        bonusPercent: Double = 0
    ) -> Int {
        guard bankPoints > 0, ratioFrom > 0 else { return 0 }
        let base = (bankPoints * ratioTo) / ratioFrom
        let boosted = Double(base) * (1 + bonusPercent / 100)
        return Int(boosted.rounded(.down))
    }

    static func bankPointsNeeded(
        partnerPoints: Int,
        ratioFrom: Int,
        ratioTo: Int,
        bonusPercent: Double = 0,
        minimum: Int,
        increment: Int
    ) -> Int {
        guard partnerPoints > 0, ratioTo > 0 else { return 0 }
        let effectiveTo = Double(ratioTo) * (1 + bonusPercent / 100)
        let raw = (Double(partnerPoints) * Double(ratioFrom)) / effectiveTo
        var needed = Int(ceil(raw - 1e-9))
        let step = max(increment, 1)
        if needed % step != 0 {
            needed += step - (needed % step)
        }
        return max(needed, minimum)
    }

    static func matchingBonus(
        from programId: String,
        to partnerId: String,
        bonuses: [TransferBonus],
        on date: Date
    ) -> TransferBonus? {
        activeBonuses(bonuses, on: date).first {
            $0.fromProgramId == programId && $0.toProgramId == partnerId
        }
    }

    static func dollars(points: Int, cpp: Double) -> Double {
        Double(points) * cpp / 100
    }

    static func centsPerPoint(cashUSD: Double, points: Int) -> Double {
        guard points > 0 else { return 0 }
        return (cashUSD / Double(points)) * 100
    }
}
