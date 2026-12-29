import Foundation

/// Live award seat search is out of scope for v1.
/// A later provider (for example seats.aero) can implement this protocol
/// once a paid API key is available. The UI already labels bundled figures as estimates.
protocol AwardSearchProviding: Sendable {
    func searchFlights(_ query: FlightSearchQuery) async throws -> [LiveFlightAward]
    func searchHotels(_ query: HotelSearchQuery) async throws -> [LiveHotelAward]
}

struct FlightSearchQuery: Sendable {
    var origin: String
    var destination: String
    var cabin: Cabin
    var departure: Date?
    var flexible: Bool
}

struct HotelSearchQuery: Sendable {
    var city: String
    var checkIn: Date?
    var checkOut: Date?
    var flexible: Bool
}

struct LiveFlightAward: Sendable, Identifiable {
    var id: String
    var programId: String
    var miles: Int
    var cabin: Cabin
    var airline: String
}

struct LiveHotelAward: Sendable, Identifiable {
    var id: String
    var programId: String
    var pointsPerNight: Int
    var propertyName: String
}

struct UnavailableAwardSearchProvider: AwardSearchProviding {
    func searchFlights(_ query: FlightSearchQuery) async throws -> [LiveFlightAward] {
        throw AwardSearchError.notConfigured
    }

    func searchHotels(_ query: HotelSearchQuery) async throws -> [LiveHotelAward] {
        throw AwardSearchError.notConfigured
    }
}

enum AwardSearchError: LocalizedError {
    case notConfigured
    var errorDescription: String? {
        "Live award search is not configured. Version 1 uses bundled estimates only."
    }
}
