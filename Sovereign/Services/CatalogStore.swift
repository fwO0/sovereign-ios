import Foundation

@MainActor
final class CatalogStore: ObservableObject {
    @Published private(set) var catalog: Catalog
    @Published private(set) var loadError: String?
    @Published var remoteCatalogURL: String {
        didSet { UserDefaults.standard.set(remoteCatalogURL, forKey: Self.remoteKey) }
    }
    @Published var dealsFeedURL: String {
        didSet { UserDefaults.standard.set(dealsFeedURL, forKey: Self.dealsKey) }
    }

    private static let remoteKey = "sovereign.remoteCatalogURL"
    private static let dealsKey = "sovereign.dealsFeedURL"

    init(bundle: Bundle = .main) {
        remoteCatalogURL = UserDefaults.standard.string(forKey: Self.remoteKey) ?? ""
        dealsFeedURL = UserDefaults.standard.string(forKey: Self.dealsKey) ?? ""
        do {
            catalog = try Self.loadBundled(bundle: bundle)
        } catch {
            loadError = error.localizedDescription
            catalog = Catalog(
                schemaVersion: 1,
                datasetVersion: "missing",
                publishedAt: "",
                lastVerified: "",
                remoteCatalogURL: nil,
                disclaimer: "Catalog failed to load.",
                programs: [],
                cards: [],
                loyaltyPrograms: [],
                transfers: [],
                bonuses: [],
                upcomingChanges: [],
                valuations: [],
                flightEstimates: [],
                hotelEstimates: [],
                sweetSpots: [],
                airports: [],
                cities: [],
                flightPartnersByRegion: [:]
            )
        }
    }

    nonisolated static func loadBundled(bundle: Bundle = .main) throws -> Catalog {
        guard let url = bundle.url(forResource: "sovereign-catalog", withExtension: "json") else {
            throw CatalogError.missingFile
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(Catalog.self, from: data)
    }

    func refreshFromRemoteIfConfigured() async {
        let trimmed = remoteCatalogURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: trimmed), !trimmed.isEmpty else { return }
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                throw CatalogError.badStatus(http.statusCode)
            }
            let decoded = try JSONDecoder().decode(Catalog.self, from: data)
            guard decoded.schemaVersion == catalog.schemaVersion || decoded.schemaVersion == 1 else {
                throw CatalogError.unsupportedSchema(decoded.schemaVersion)
            }
            catalog = decoded
            loadError = nil
        } catch {
            loadError = "Could not refresh the remote catalog. Showing the bundled data. \(error.localizedDescription)"
        }
    }

    func program(_ id: String) -> BankProgram? {
        catalog.programs.first { $0.id == id }
    }

    func card(_ id: String) -> CreditCard? {
        catalog.cards.first { $0.id == id }
    }

    func loyalty(_ id: String) -> LoyaltyProgram? {
        catalog.loyaltyPrograms.first { $0.id == id }
    }

    func valuation(_ id: String) -> PointValuation? {
        catalog.valuations.first { $0.programId == id }
    }
}

enum CatalogError: LocalizedError {
    case missingFile
    case badStatus(Int)
    case unsupportedSchema(Int)

    var errorDescription: String? {
        switch self {
        case .missingFile: return "The bundled catalog is missing."
        case .badStatus(let code): return "The remote catalog returned HTTP \(code)."
        case .unsupportedSchema(let version): return "Catalog schema \(version) is not supported."
        }
    }
}
