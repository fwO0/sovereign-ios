import Foundation

struct WalletSnapshot: Codable, Equatable {
    var cardIds: [String]
    var balances: [String: Int]
    var includeRove: Bool

    static let empty = WalletSnapshot(cardIds: [], balances: [:], includeRove: false)
}

@MainActor
final class WalletStore: ObservableObject {
    @Published var snapshot: WalletSnapshot {
        didSet { persist() }
    }

    private let defaults: UserDefaults
    private let key = "sovereign.wallet.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode(WalletSnapshot.self, from: data) {
            snapshot = decoded
        } else {
            snapshot = .empty
        }
        if ProcessInfo.processInfo.arguments.contains("-seedDemoWallet") {
            seedDemo()
        }
    }

    var selectedCards: [String] { snapshot.cardIds }

    func toggleCard(_ id: String) {
        if let idx = snapshot.cardIds.firstIndex(of: id) {
            snapshot.cardIds.remove(at: idx)
        } else {
            snapshot.cardIds.append(id)
        }
    }

    func setBalance(programId: String, points: Int) {
        snapshot.balances[programId] = max(0, points)
    }

    func balance(for programId: String) -> Int {
        snapshot.balances[programId] ?? 0
    }

    func heldCards(in catalog: Catalog) -> [CreditCard] {
        catalog.cards.filter { snapshot.cardIds.contains($0.id) }
    }

    func reachableProgramIds(in catalog: Catalog) -> [String] {
        var ids = Set(heldCards(in: catalog).map(\.programId))
        if snapshot.includeRove { ids.insert("rove") }
        return catalog.programs.map(\.id).filter { ids.contains($0) }
    }

    func canTransfer(programId: String, catalog: Catalog) -> Bool {
        if programId == "rove" { return snapshot.includeRove }
        let cards = heldCards(in: catalog).filter { $0.programId == programId }
        return cards.contains(where: \.canTransfer)
    }

    func seedDemo() {
        snapshot = WalletSnapshot(
            cardIds: [
                "chase-sapphire-preferred",
                "chase-freedom-unlimited",
                "amex-gold",
                "capital-one-venture-x",
                "citi-strata-premier",
                "bilt-mastercard",
                "wells-autograph"
            ],
            balances: [
                "chase-ur": 128_000,
                "amex-mr": 96_000,
                "capital-one": 84_000,
                "citi-ty": 62_000,
                "bilt": 41_000,
                "wells-fargo": 28_000
            ],
            includeRove: false
        )
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: key)
        }
    }
}
