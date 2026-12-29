import SwiftUI

struct WalletView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore
    @State private var query = ""

    private var catalog: Catalog { catalogStore.catalog }

    private var filteredCards: [CreditCard] {
        let cards = catalog.cards
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return cards }
        return cards.filter {
            $0.name.localizedCaseInsensitiveContains(q) || $0.issuer.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    BrandHeader(subtitle: "The art of being rewarded.")
                    VStack(alignment: .leading, spacing: 8) {
                        Eyebrow(text: "My Wallet")
                        Text("The cards you hold")
                            .font(SovereignTheme.newsreader(32))
                            .foregroundStyle(SovereignTheme.ink)
                        Text("Choose the cards in your wallet and enter each program’s balance. Everything stays on this device.")
                            .font(SovereignTheme.inter(16))
                            .foregroundStyle(SovereignTheme.secondary)
                    }

                    Toggle(isOn: $wallet.snapshot.includeRove) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("I have Rove Miles")
                                .font(SovereignTheme.inter(16, weight: .medium))
                            Text("Rove does not require a credit card.")
                                .font(SovereignTheme.inter(13))
                                .foregroundStyle(SovereignTheme.secondary)
                        }
                    }
                    .tint(SovereignTheme.ink)
                    .padding(16)
                    .background(SovereignTheme.panel)

                    balancesSection

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Cards")
                            .font(SovereignTheme.newsreader(24))
                        TextField("Search cards", text: $query)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(SovereignTheme.surface)
                            .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
                            .accessibilityLabel("Search cards")

                        ForEach(groupedCards, id: \.issuer) { group in
                            Text(group.issuer.uppercased())
                                .font(SovereignTheme.inter(12, weight: .semibold))
                                .tracking(1.1)
                                .foregroundStyle(SovereignTheme.muted)
                                .padding(.top, 8)
                            ForEach(group.cards) { card in
                                cardRow(card)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .sovereignScreen()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var groupedCards: [(issuer: String, cards: [CreditCard])] {
        let issuers = Array(Set(filteredCards.map(\.issuer))).sorted()
        return issuers.map { issuer in
            (issuer, filteredCards.filter { $0.issuer == issuer })
        }
    }

    private var balancesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Balances")
                .font(SovereignTheme.newsreader(24))
            let programs = catalog.programs.filter { program in
                if program.id == "rove" { return wallet.snapshot.includeRove }
                return wallet.heldCards(in: catalog).contains { $0.programId == program.id }
            }
            if programs.isEmpty {
                Text("Select a card to enter a balance.")
                    .font(SovereignTheme.inter(15))
                    .foregroundStyle(SovereignTheme.secondary)
            }
            ForEach(programs) { program in
                SovereignCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(program.name)
                            .font(SovereignTheme.inter(16, weight: .semibold))
                        if !wallet.canTransfer(programId: program.id, catalog: catalog) {
                            Text(program.poolingNote)
                                .font(SovereignTheme.inter(13))
                                .foregroundStyle(SovereignTheme.secondary)
                        }
                        HStack {
                            Text(program.unitName.capitalized)
                                .font(SovereignTheme.inter(13))
                                .foregroundStyle(SovereignTheme.muted)
                            Spacer()
                            TextField("0", value: Binding(
                                get: { wallet.balance(for: program.id) },
                                set: { wallet.setBalance(programId: program.id, points: $0) }
                            ), format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .font(SovereignTheme.inter(20, weight: .medium))
                            .frame(width: 140)
                            .accessibilityLabel("\(program.name) balance")
                        }
                    }
                }
            }
        }
    }

    private func cardRow(_ card: CreditCard) -> some View {
        let selected = wallet.snapshot.cardIds.contains(card.id)
        return Button {
            wallet.toggleCard(card.id)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: selected ? "checkmark.square.fill" : "square")
                    .foregroundStyle(selected ? SovereignTheme.ink : SovereignTheme.control)
                    .font(.system(size: 20))
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name)
                        .font(SovereignTheme.inter(16, weight: .medium))
                        .foregroundStyle(SovereignTheme.ink)
                    Text(card.canTransfer ? "Can transfer to partners" : "Pool onto a transfer card")
                        .font(SovereignTheme.inter(13))
                        .foregroundStyle(SovereignTheme.secondary)
                    if let notes = card.notes {
                        Text(notes)
                            .font(SovereignTheme.inter(12))
                            .foregroundStyle(SovereignTheme.muted)
                    }
                }
                Spacer()
            }
            .padding(14)
            .background(selected ? SovereignTheme.panel : SovereignTheme.surface)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(card.name), \(selected ? "selected" : "not selected")")
        .accessibilityAddTraits(selected ? [.isSelected] : [])
    }
}
