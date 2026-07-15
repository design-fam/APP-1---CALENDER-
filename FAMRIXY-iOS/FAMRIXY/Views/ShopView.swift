import SwiftUI

struct ShopView: View {

    @EnvironmentObject private var store: ProductStore
    @State private var query = ""

    private var filtered: [Product] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return store.products }
        return store.products.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    BrandHeader(text: "SHOP", size: 18, tracking: 6)
                        .padding(.top, 18)

                    searchField

                    if case .offline(let reason) = store.state {
                        offlineBanner(reason: reason)
                    }

                    content
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .background(Theme.background)
            .refreshable { await store.load() }
            .task { await store.loadIfNeeded() }
            .navigationDestination(for: Product.self) { product in
                ProductDetailView(product: product)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.state {
        case .idle, .loading:
            LazyVGrid(columns: columns, spacing: 28) {
                ForEach(0..<6, id: \.self) { _ in
                    VStack(alignment: .leading, spacing: 10) {
                        SkeletonBlock()
                            .aspectRatio(3 / 4, contentMode: .fit)
                        SkeletonBlock().frame(width: 110, height: 10)
                        SkeletonBlock().frame(width: 44, height: 10)
                    }
                }
            }
        case .live, .offline:
            if filtered.isEmpty {
                VStack(spacing: 12) {
                    Text("NO RESULTS")
                        .font(.system(size: 12, weight: .light))
                        .tracking(3)
                        .foregroundStyle(Theme.creamDim)
                    Text("Try a different search.")
                        .font(.system(size: 11, weight: .light))
                        .foregroundStyle(Theme.creamDim)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 80)
            } else {
                LazyVGrid(columns: columns, spacing: 28) {
                    ForEach(filtered) { product in
                        NavigationLink(value: product) {
                            ProductCard(product: product)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12, weight: .light))
                .foregroundStyle(Theme.creamDim)
            TextField(
                "",
                text: $query,
                prompt: Text("SEARCH").font(.system(size: 11)).foregroundStyle(Theme.creamDim)
            )
            .font(.system(size: 13, weight: .light))
            .foregroundStyle(Theme.cream)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.characters)
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .light))
                        .foregroundStyle(Theme.creamDim)
                }
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .overlay(Rectangle().strokeBorder(Theme.hairline, lineWidth: 1))
    }

    private func offlineBanner(reason: String) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("OFFLINE PREVIEW")
                    .font(.system(size: 10, weight: .regular))
                    .tracking(2.5)
                    .foregroundStyle(Theme.cream)
                Text(reason)
                    .font(.system(size: 10, weight: .light))
                    .foregroundStyle(Theme.creamDim)
                    .lineLimit(2)
            }
            Spacer()
            Button("RETRY") {
                Task { await store.load() }
            }
            .font(.system(size: 10, weight: .regular))
            .tracking(2)
            .foregroundStyle(Theme.cream)
        }
        .padding(14)
        .overlay(Rectangle().strokeBorder(Theme.hairline, lineWidth: 1))
    }
}

struct ProductCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            RemoteImage(url: product.imageURLs.first, placeholderTitle: product.title)
                .aspectRatio(3 / 4, contentMode: .fit)
                .overlay(alignment: .topLeading) {
                    if product.soldOut {
                        Text("SOLD OUT")
                            .font(.system(size: 9, weight: .regular))
                            .tracking(2)
                            .foregroundStyle(Theme.background)
                            .padding(.vertical, 5)
                            .padding(.horizontal, 8)
                            .background(Theme.cream)
                            .padding(8)
                    }
                }

            Text(product.title)
                .font(.system(size: 10.5, weight: .light))
                .tracking(1.5)
                .foregroundStyle(Theme.cream)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Text(product.priceLabel)
                .font(.system(size: 10.5, weight: .light))
                .foregroundStyle(Theme.creamDim)
        }
    }
}
