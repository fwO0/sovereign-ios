import SwiftUI

struct HotelsView: View {
    @EnvironmentObject private var catalogStore: CatalogStore
    @EnvironmentObject private var wallet: WalletStore

    @State private var city = "Paris"
    @State private var flexible = true
    @State private var checkIn = Date()
    @State private var checkOut = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
    @State private var didSearch = false

    private var catalog: Catalog { catalogStore.catalog }

    private var nights: Int {
        if flexible { return 3 }
        let days = Calendar.current.dateComponents([.day], from: checkIn, to: checkOut).day ?? 1
        return max(days, 1)
    }

    private var options: [HotelOption] {
        RankingEngine.hotelOptions(
            city: city,
            nights: nights,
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
                    Eyebrow(text: "Hotels")
                    Text("A stay, priced in points")
                        .font(SovereignTheme.newsreader(32))
                    Text("Enter a city and dates. SOVEREIGN estimates points per night for Hyatt, Marriott, Hilton, IHG, Wyndham, Choice, and Accor programs you can reach from Wallet.")
                        .font(SovereignTheme.inter(16))
                        .foregroundStyle(SovereignTheme.secondary)

                    SovereignCard {
                        VStack(alignment: .leading, spacing: 14) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("CITY")
                                    .font(SovereignTheme.inter(11, weight: .semibold))
                                    .tracking(1.0)
                                    .foregroundStyle(SovereignTheme.muted)
                                TextField("Paris", text: $city)
                                    .padding(12)
                                    .background(SovereignTheme.ivory)
                                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(SovereignTheme.border))
                                    .accessibilityLabel("City")
                            }
                            Toggle("Flexible dates", isOn: $flexible)
                                .tint(SovereignTheme.ink)
                            if !flexible {
                                DatePicker("Check-in", selection: $checkIn, displayedComponents: .date)
                                DatePicker("Check-out", selection: $checkOut, in: checkIn..., displayedComponents: .date)
                            }
                            PrimaryButton(title: "Show hotel options") {
                                didSearch = true
                            }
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
                Text("Best paths for \(nights) night\(nights == 1 ? "" : "s")")
                    .font(SovereignTheme.newsreader(24))
                Spacer()
                EstimateBadge(text: "Estimates")
            }
            Text("Hyatt and Wyndham use published award charts. Other hotel programs price dynamically, so those ranges are estimates. Confirm the live points price before transferring.")
                .font(SovereignTheme.inter(14))
                .foregroundStyle(SovereignTheme.secondary)

            if options.isEmpty {
                SovereignCard {
                    Text("No reachable hotel partners with the current wallet. Add a card that can transfer.")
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
                            if option.isEstimate { EstimateBadge() }
                        }
                        Text(option.transferPath)
                            .font(SovereignTheme.inter(14))
                            .foregroundStyle(SovereignTheme.goldText)
                        Text("\(option.pointsLow.formatted())–\(option.pointsHigh.formatted()) \(option.partner.unitName) for the stay")
                            .font(SovereignTheme.inter(14))
                        Text("\(option.bankPointsLow.formatted())–\(option.bankPointsHigh.formatted()) \(option.bankProgram.unitName) to transfer")
                            .font(SovereignTheme.inter(14))
                            .foregroundStyle(SovereignTheme.secondary)
                        Text(String(format: "About %.2f¢ per bank point at the low estimate", option.estimatedCpp))
                            .font(SovereignTheme.inter(13))
                            .foregroundStyle(SovereignTheme.muted)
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
}
