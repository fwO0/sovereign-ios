import Foundation
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    let catalogStore: CatalogStore
    let wallet: WalletStore
    let awardSearch: AwardSearchProviding

    init(
        catalogStore: CatalogStore,
        wallet: WalletStore,
        awardSearch: AwardSearchProviding = UnavailableAwardSearchProvider()
    ) {
        self.catalogStore = catalogStore
        self.wallet = wallet
        self.awardSearch = awardSearch
    }

    convenience init() {
        self.init(catalogStore: CatalogStore(), wallet: WalletStore())
    }

    var catalog: Catalog { catalogStore.catalog }

    var heldCards: [CreditCard] {
        wallet.heldCards(in: catalog)
    }
}
