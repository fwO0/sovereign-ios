import Foundation

struct SourceRef: Codable, Hashable {
    var name: String
    var url: String
    var lastVerified: String
    var verification: String
    var note: String?
}

struct BankProgram: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var shortName: String
    var issuer: String
    var kind: String
    var unitName: String
    var canTransferWithCards: [String]
    var poolingNote: String
    var transferMinimum: Int
    var transferIncrement: Int
    var source: SourceRef
}

struct CreditCard: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var issuer: String
    var programId: String
    var annualFee: Int
    var canTransfer: Bool
    var transferTier: String
    var notes: String?
}

struct LoyaltyProgram: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var shortName: String
    var kind: String
    var alliance: String?
    var unitName: String
}

struct RatioRule: Codable, Hashable {
    var cardTier: String?
    var ratioFrom: Int
    var ratioTo: Int
    var effectiveFrom: String?
    var effectiveTo: String?
}

struct TransferPartner: Codable, Identifiable, Hashable {
    var id: String
    var fromProgramId: String
    var toProgramId: String
    var ratioFrom: Int
    var ratioTo: Int
    var minimum: Int?
    var increment: Int?
    var typicalTime: String
    var quirks: [String]
    var howTo: [String]
    var ratioRules: [RatioRule]?
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct TransferBonus: Codable, Identifiable, Hashable {
    var id: String
    var fromProgramId: String
    var toProgramId: String
    var bonusPercent: Double
    var bonusPercentMax: Double
    var startDate: String
    var endDate: String
    var targeted: Bool
    var appliesAutomatically: Bool?
    var notes: String
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct UpcomingChange: Codable, Identifiable, Hashable {
    var id: String
    var programId: String
    var partnerId: String
    var title: String
    var detail: String
    var effectiveDate: String
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct PointValuation: Codable, Identifiable, Hashable {
    var id: String { programId }
    var programId: String
    var conservativeCpp: Double
    var optimisticCpp: Double
    var typicalCpp: Double
    var notes: String
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct FlightEstimate: Codable, Identifiable, Hashable {
    var id: String
    var region: String
    var cabin: String
    var milesLow: Int
    var milesHigh: Int
    var typicalCashUSD: Double
    var oneWay: Bool
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct HotelEstimate: Codable, Hashable {
    var programId: String
    var tier: String
    var pointsLow: Int
    var pointsHigh: Int
    var typicalCashUSD: Double
    var chartBased: Bool
    var source: SourceRef
    var lastVerified: String
    var verification: String
}

struct SweetSpot: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var kind: String
    var partnerId: String
    var programIds: [String]
    var detail: String
    var source: SourceRef
    var verification: String
}

struct Airport: Codable, Identifiable, Hashable {
    var id: String { code }
    var code: String
    var city: String
    var region: String
}

struct CityRecord: Codable, Identifiable, Hashable {
    var id: String { name }
    var name: String
    var tier: String
    var aliases: [String]
}

struct Catalog: Codable {
    var schemaVersion: Int
    var datasetVersion: String
    var publishedAt: String
    var lastVerified: String
    var remoteCatalogURL: String?
    var disclaimer: String
    var programs: [BankProgram]
    var cards: [CreditCard]
    var loyaltyPrograms: [LoyaltyProgram]
    var transfers: [TransferPartner]
    var bonuses: [TransferBonus]
    var upcomingChanges: [UpcomingChange]
    var valuations: [PointValuation]
    var flightEstimates: [FlightEstimate]
    var hotelEstimates: [HotelEstimate]
    var sweetSpots: [SweetSpot]
    var airports: [Airport]
    var cities: [CityRecord]
    var flightPartnersByRegion: [String: [String]]
}

struct DealFeed: Codable {
    var schemaVersion: Int
    var feedVersion: String
    var isSample: Bool
    var updatedAt: String
    var deals: [DealItem]
}

struct DealItem: Codable, Identifiable, Hashable {
    var id: String
    var title: String
    var kind: String
    var summary: String
    var valueLabel: String
    var expires: String
    var isSample: Bool
    var sourceURL: String
}

enum Cabin: String, CaseIterable, Identifiable {
    case economy, premium, business, first
    var id: String { rawValue }
    var title: String {
        switch self {
        case .economy: return "Economy"
        case .premium: return "Premium"
        case .business: return "Business"
        case .first: return "First"
        }
    }
}
