import SwiftUI

/// FAMRIXY design language: near-black, cream, thin weights, wide tracking,
/// zero corner radius, generous whitespace.
enum Theme {
    static let background = Color(red: 10 / 255, green: 10 / 255, blue: 10 / 255)
    static let cream = Color(red: 245 / 255, green: 240 / 255, blue: 232 / 255)
    static let creamDim = cream.opacity(0.55)
    static let creamFaint = cream.opacity(0.18)
    static let hairline = cream.opacity(0.14)
}

struct BrandHeader: View {
    let text: String
    var size: CGFloat = 13
    var tracking: CGFloat = 3

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: size, weight: .light))
            .tracking(tracking)
            .foregroundStyle(Theme.cream)
    }
}

struct Wordmark: View {
    var size: CGFloat = 34

    var body: some View {
        Text("FAMRIXY")
            .font(.system(size: size, weight: .ultraLight))
            .tracking(size * 0.38)
            .foregroundStyle(Theme.cream)
            // Re-centre the trailing tracking space after the last glyph.
            .padding(.leading, size * 0.38)
    }
}

/// Square, sharp-edged primary button.
struct PrimaryButtonStyle: ButtonStyle {
    var enabled: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .regular))
            .tracking(3)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(enabled ? Theme.cream : Theme.creamFaint)
            .foregroundStyle(enabled ? Theme.background : Theme.creamDim)
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Square, hairline-bordered secondary button.
struct GhostButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .light))
            .tracking(2.5)
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .overlay(Rectangle().strokeBorder(Theme.hairline, lineWidth: 1))
            .foregroundStyle(Theme.cream)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct Hairline: View {
    var body: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1)
    }
}
