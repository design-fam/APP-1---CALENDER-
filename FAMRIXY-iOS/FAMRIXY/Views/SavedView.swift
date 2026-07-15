import SwiftUI

struct SavedView: View {

    @EnvironmentObject private var wishlist: WishlistStore

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader(text: "SAVED", size: 18, tracking: 6)
                        .padding(.top, 18)

                    if wishlist.saved.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, spacing: 28) {
                            ForEach(wishlist.saved) { product in
                                NavigationLink(value: product) {
                                    ProductCard(product: product)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("Remove from saved", role: .destructive) {
                                        wishlist.remove(product)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .navigationDestination(for: Product.self) { product in
                ProductDetailView(product: product)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "heart")
                .font(.system(size: 26, weight: .ultraLight))
                .foregroundStyle(Theme.creamDim)
            Text("NOTHING SAVED YET")
                .font(.system(size: 12, weight: .light))
                .tracking(3)
                .foregroundStyle(Theme.cream)
            Text("Tap the heart on any piece to keep it here.")
                .font(.system(size: 11, weight: .light))
                .foregroundStyle(Theme.creamDim)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
    }
}
