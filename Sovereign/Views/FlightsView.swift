import SwiftUI

struct FlightsView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore

    @State private var origin = "JFK"
    @State private var destination = "LHR"
    @State private var cabin: Cabin = .business
    @State private var flexible = true
    @State private var date = Date()
    @State private var didSearch = false

    private var catalog: Catalog { catalogStore.catalog }

    private var options: [FlightOption] {
        RankingEngine.flightOptions(
            origin: origin,
            destination: destination,
            cabin: cabin,
            catalog: catalog,
            wallet: wallet.snapshot,
            cards: wallet.heldCards(in: catalog),
            date: Date()
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader()
                    Eyebrow(text: "Flights")
                    Text("Where the points can go")
                        .font(SovereignTheme.newsreader(32))
                    Text("Enter a route and cabin. SOVEREIGN shows airline programs you can reach from the cards in Wallet, with estimated miles and the transfer path. Live award seats are not searched in this version.")
                        .font(SovereignTheme.inter(16))
                        .foregroundStyle(SovereignTheme.secondary)

                    SovereignCard {
                        VStack(alignment: .leading, spacing: 14) {
                            field("Origin", text: $origin, prompt: "JFK or New York")
                            field("Destination", text: $destination, prompt: "LHR or London")
                            Picker("Cabin", selection: $cabin) {
                                ForEach(Cabin.allCases) { cabin in
                                    Text(cabin.title).tag(cabin)
                                }
                            }
                            .pickerStyle(.segmented)
                            Toggle("Flexible dates", isOn: $flexible)
                                .tint(SovereignTheme.ink)
                            if !flexible {
                                DatePicker("Date", selection: $date, displayedComponents: .date)
                            }
                            PrimaryButton(title: "Show transfer options") {
                                didSearch = true
                            }
                        }
                    }

                    if wallet.heldCards(in: catalog).isEmpty && !wallet.snapshot.includeRove {
                        SovereignCard {
                            Text("Add the cards you hold in Wallet so the ranking can use your transfer partners.")
                                .font(SovereignTheme.inter(15))
                                .foregroundStyle(SovereignTheme.secondary)
                        }
                    }

                    if didSearch {
                        results
                    }
                }
                .padding(20)
            }
            .sovereignScreen()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var results: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Ranked options")
                    .font(SovereignTheme.newsreader(24))
                Spacer()
                EstimateBadge(text: "Estimates")
            }
            Text("Miles are typical one-way saver ranges for this region and cabin. They are not live award prices.")
                .font(SovereignTheme.inter(14))
                .foregroundStyle(SovereignTheme.secondary)

            if options.isEmpty {
                SovereignCard {
                    Text("No reachable airline partners for this route with the current wallet. Add a card that can transfer, or try another destination.")
                        .font(SovereignTheme.inter(15))
                        .foregroundStyle(SovereignTheme.secondary)
                }
            }

            ForEach(Array(options.prefix(12).enumerated()), id: \.element.id) { index, option in
                SovereignCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("#\(index + 1)  \(option.partner.name)")
                                .font(SovereignTheme.inter(16, weight: .semibold))
                            Spacer()
                            EstimateBadge()
                        }
                        Text(option.transferPath)
                            .font(SovereignTheme.inter(14))
                            .foregroundStyle(SovereignTheme.goldText)
                        Text("\(option.milesLow.formatted())–\(option.milesHigh.formatted()) \(option.partner.unitName) · \(option.bankPointsLow.formatted())–\(option.bankPointsHigh.formatted()) \(option.bankProgram.unitName)")
                            .font(SovereignTheme.inter(14))
                        Text(String(format: "About %.2f¢ per bank point at the low estimate", option.estimatedCpp))
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.secondary)
                        Text(option.typicalTime)
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.muted)
                        if option.canCoverWithBalance {
                            Text("Your \(option.bankProgram.shortName) balance can cover the low estimate.")
                                .font(SovereignTheme.inter(13, weight: .medium))
                                .foregroundStyle(SovereignTheme.positive)
                        }
                        if let sweet = option.sweetSpot {
                            Text("Sweet spot: \(sweet.title)")
                                .font(SovereignTheme.newsreader(16, italic: true))
                                .foregroundStyle(SovereignTheme.goldText)
                            Text(sweet.detail)
                                .font(SovereignTheme.inter(13))
                                .foregroundStyle(SovereignTheme.secondary)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func field(_ title: String, text: Binding<String>, prompt: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(SovereignTheme.inter(11, weight: .semibold))
                .tracking(1.0)
                .foregroundStyle(SovereignTheme.muted)
            TextField(prompt, text: text)
                .textInputAutocapitalization(.characters)
                .padding(12)
                .background(SovereignTheme.ivory)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
                .accessibilityLabel(title)
        }
    }
}
