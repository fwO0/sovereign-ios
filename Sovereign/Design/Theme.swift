import SwiftUI

enum SovereignTheme {
    static let ivory = Color(red: 250 / 255, green: 248 / 255, blue: 243 / 255)
    static let panel = Color(red: 242 / 255, green: 239 / 255, blue: 232 / 255)
    static let surface = Color.white
    static let ink = Color(red: 25 / 255, green: 26 / 255, blue: 24 / 255)
    static let secondary = Color(red: 89 / 255, green: 92 / 255, blue: 86 / 255)
    static let muted = Color(red: 102 / 255, green: 105 / 255, blue: 98 / 255)
    static let border = Color(red: 222 / 255, green: 220 / 255, blue: 212 / 255)
    static let control = Color(red: 128 / 255, green: 129 / 255, blue: 123 / 255)
    static let gold = Color(red: 198 / 255, green: 161 / 255, blue: 91 / 255)
    static let goldText = Color(red: 124 / 255, green: 94 / 255, blue: 16 / 255)
    static let positive = Color(red: 35 / 255, green: 96 / 255, blue: 68 / 255)
    static let negative = Color(red: 150 / 255, green: 62 / 255, blue: 56 / 255)

    static func newsreader(_ size: CGFloat, weight: Font.Weight = .medium, italic: Bool = false) -> Font {
        let name = italic ? "Newsreader16pt-Italic" : "Newsreader16pt-Regular"
        return Font.custom(name, size: size).weight(weight)
    }

    static func inter(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom("Inter-Regular", size: size).weight(weight)
    }
}

struct SovereignCard<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(SovereignTheme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .stroke(SovereignTheme.border, lineWidth: 1)
            )
    }
}

struct Eyebrow: View {
    let text: String
    var body: some View {
        Text(text.uppercased())
            .font(SovereignTheme.inter(11, weight: .semibold))
            .tracking(1.4)
            .foregroundStyle(SovereignTheme.goldText)
    }
}

struct EstimateBadge: View {
    var text: String = "Estimate"
    var body: some View {
        Text(text.uppercased())
            .font(SovereignTheme.inter(10, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(SovereignTheme.goldText)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .overlay(
                RoundedRectangle(cornerRadius: 2)
                    .stroke(SovereignTheme.gold.opacity(0.7), lineWidth: 1)
            )
            .accessibilityLabel(text)
    }
}

struct PrimaryButton: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(SovereignTheme.inter(15, weight: .medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(SovereignTheme.ink)
                .foregroundStyle(Color.white)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isButton)
    }
}

struct BrandHeader: View {
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: 12) {
            Image("Coin")
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Image("Wordmark")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 16)
                    .accessibilityLabel("SOVEREIGN")
                if let subtitle {
                    Text(subtitle)
                        .font(SovereignTheme.inter(11, weight: .medium))
                        .foregroundStyle(SovereignTheme.muted)
                }
            }
            Spacer()
        }
    }
}

struct ScreenBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(SovereignTheme.ivory.ignoresSafeArea())
            .toolbarBackground(SovereignTheme.ivory, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

extension View {
    func sovereignScreen() -> some View {
        modifier(ScreenBackground())
    }
}
