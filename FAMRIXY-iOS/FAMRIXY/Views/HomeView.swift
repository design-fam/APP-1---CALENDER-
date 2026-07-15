import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var store: ProductStore
    @Environment(\.openURL) private var openURL

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    hero
                    dropBanner
                    lookbook
                    dropTwoTeaser
                }
            }
            .background(Theme.background)
            .ignoresSafeArea(edges: .top)
            .task { await store.loadIfNeeded() }
        }
    }

    // MARK: Hero

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            RemoteImage(url: store.products.first?.imageURLs.first, placeholderTitle: "FAMRIXY")
                .frame(height: 560)
                .frame(maxWidth: .infinity)
                .overlay(
                    LinearGradient(
                        colors: [.clear, .clear, Theme.background.opacity(0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(alignment: .leading, spacing: 12) {
                Wordmark(size: 30)
                    .padding(.leading, -12)
                Text("LONDON — DROP 1")
                    .font(.system(size: 11, weight: .light))
                    .tracking(4)
                    .foregroundStyle(Theme.creamDim)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
    }

    private var dropBanner: some View {
        Text("DROP 1 IS LIVE")
            .font(.system(size: 12, weight: .regular))
            .tracking(5)
            .foregroundStyle(Theme.background)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Theme.cream)
    }

    // MARK: Lookbook

    private var lookbook: some View {
        VStack(alignment: .leading, spacing: 18) {
            BrandHeader(text: "LOOKBOOK", size: 12, tracking: 4)
                .padding(.horizontal, 24)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(store.products) { product in
                        NavigationLink(value: product) {
                            LookbookCard(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.top, 44)
        .navigationDestination(for: Product.self) { product in
            ProductDetailView(product: product)
        }
    }

    // MARK: Drop 2

    private var dropTwoTeaser: some View {
        VStack(spacing: 20) {
            Hairline()
                .padding(.horizontal, 24)
                .padding(.top, 52)

            Text("DROP 2")
                .font(.system(size: 24, weight: .ultraLight))
                .tracking(10)
                .foregroundStyle(Theme.cream)
                .padding(.top, 36)

            Text("COMING SOON")
                .font(.system(size: 11, weight: .light))
                .tracking(5)
                .foregroundStyle(Theme.creamDim)

            Button("NOTIFY ME") {
                let subject = "NOTIFY ME - DROP 2"
                    .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                if let url = URL(string: "mailto:\(Config.contactEmail)?subject=\(subject)") {
                    openURL(url)
                }
            }
            .buttonStyle(GhostButtonStyle())
            .padding(.top, 8)
            .padding(.bottom, 72)
        }
    }
}

private struct LookbookCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RemoteImage(url: product.imageURLs.first, placeholderTitle: product.title)
                .frame(width: 264, height: 340)

            Text(product.title)
                .font(.system(size: 11, weight: .light))
                .tracking(2)
                .foregroundStyle(Theme.cream)
                .lineLimit(1)

            Text(product.priceLabel)
                .font(.system(size: 11, weight: .light))
                .foregroundStyle(Theme.creamDim)
        }
        .frame(width: 264)
    }
}
