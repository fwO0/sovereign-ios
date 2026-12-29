import SwiftUI

private enum SovereignTab: String, CaseIterable, Identifiable {
    case wallet, value, flights, hotels, transfer, deals

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wallet: return "Wallet"
        case .value: return "Value"
        case .flights: return "Flights"
        case .hotels: return "Hotels"
        case .transfer: return "Transfer"
        case .deals: return "Deals"
        }
    }

    var symbol: String {
        switch self {
        case .wallet: return "creditcard"
        case .value: return "chart.bar"
        case .flights: return "airplane"
        case .hotels: return "building.2"
        case .transfer: return "arrow.left.arrow.right"
        case .deals: return "sparkles"
        }
    }
}

struct RootTabView: View {
    @EnvironmentObject private var app: AppModel
    @State private var tab: SovereignTab = .wallet

    var body: some View {
        ZStack {
            WalletView().opacity(tab == .wallet ? 1 : 0).allowsHitTesting(tab == .wallet).accessibilityHidden(tab != .wallet)
            PointsValueView().opacity(tab == .value ? 1 : 0).allowsHitTesting(tab == .value).accessibilityHidden(tab != .value)
            FlightsView().opacity(tab == .flights ? 1 : 0).allowsHitTesting(tab == .flights).accessibilityHidden(tab != .flights)
            HotelsView().opacity(tab == .hotels ? 1 : 0).allowsHitTesting(tab == .hotels).accessibilityHidden(tab != .hotels)
            TransferGuideView().opacity(tab == .transfer ? 1 : 0).allowsHitTesting(tab == .transfer).accessibilityHidden(tab != .transfer)
            DealsView().opacity(tab == .deals ? 1 : 0).allowsHitTesting(tab == .deals).accessibilityHidden(tab != .deals)
        }
        .accessibilityHidden(false)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            tabBar
        }
        .task {
            await app.catalogStore.refreshFromRemoteIfConfigured()
        }
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(SovereignTab.allCases) { item in
                Button {
                    tab = item
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.symbol)
                            .font(.system(size: 16, weight: .medium))
                        Text(item.title)
                            .font(SovereignTheme.inter(10, weight: .medium))
                    }
                    .foregroundStyle(tab == item ? SovereignTheme.ink : SovereignTheme.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(tab == item ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 4)
        .background(SovereignTheme.ivory.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(SovereignTheme.border)
                .frame(height: 1)
        }
    }
}
