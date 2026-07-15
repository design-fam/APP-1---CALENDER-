import SwiftUI

struct InfoView: View {

    @Environment(\.openURL) private var openURL
    @State private var showSizeGuide = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    BrandHeader(text: "INFO", size: 18, tracking: 6)
                        .padding(.top, 18)
                        .padding(.bottom, 36)

                    story
                        .padding(.bottom, 44)

                    linkRow("SIZE GUIDE") { showSizeGuide = true }
                    linkRow("CONTACT — \(Config.contactEmail.uppercased())") {
                        if let url = URL(string: "mailto:\(Config.contactEmail)") {
                            openURL(url)
                        }
                    }
                    linkRow("INSTAGRAM — @FAMRIXY.STUDIO") { openURL(Config.instagramURL) }
                    linkRow("TIKTOK — @FAMRIXY") { openURL(Config.tiktokURL) }

                    Spacer().frame(height: 44)

                    BrandHeader(text: "SUPPORT", size: 10, tracking: 3)
                        .padding(.bottom, 12)

                    linkRow("SHIPPING") { openURL(Config.shippingURL) }
                    linkRow("RETURNS — 21 DAYS") { openURL(Config.returnsURL) }
                    linkRow("PRIVACY") { openURL(Config.privacyURL) }
                    linkRow("TERMS") { openURL(Config.termsURL) }

                    footer
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 48)
            }
            .background(Theme.background)
            .sheet(isPresented: $showSizeGuide) {
                SizeGuideView()
            }
        }
    }

    private var story: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("BORN IN LONDON")
                .font(.system(size: 15, weight: .thin))
                .tracking(5)
                .foregroundStyle(Theme.cream)

            Text("FAMRIXY is a London studio working at the edge of streetwear and quiet luxury. Small runs, heavyweight fabrics, and finishes that age with the wearer. Nothing loud. Nothing disposable. Each drop is cut, washed, and finished in limited numbers — when a piece is gone, it is gone.")
                .font(.system(size: 12.5, weight: .light))
                .lineSpacing(6)
                .foregroundStyle(Theme.cream.opacity(0.8))
        }
    }

    private func linkRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 0) {
                HStack {
                    Text(title)
                        .font(.system(size: 11.5, weight: .light))
                        .tracking(2.5)
                        .foregroundStyle(Theme.cream)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .light))
                        .foregroundStyle(Theme.creamDim)
                }
                .padding(.vertical, 18)
                Hairline()
            }
        }
        .buttonStyle(.plain)
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            Wordmark(size: 12)
                .padding(.leading, -5)
            Text("FAMRIXY.COM — LONDON")
                .font(.system(size: 9, weight: .light))
                .tracking(2.5)
                .foregroundStyle(Theme.creamDim)
            Text("APP VERSION 1.0.0")
                .font(.system(size: 9, weight: .light))
                .tracking(2.5)
                .foregroundStyle(Theme.creamFaint)
        }
        .padding(.top, 56)
    }
}
