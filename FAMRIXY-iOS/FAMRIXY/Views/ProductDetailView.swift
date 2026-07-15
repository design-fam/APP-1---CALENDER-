import SwiftUI

struct ProductDetailView: View {

    let product: Product

    @EnvironmentObject private var cart: CartManager
    @EnvironmentObject private var wishlist: WishlistStore
    @State private var selectedVariant: ProductVariant?
    @State private var showSizeGuide = false
    @State private var showAddedConfirmation = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                Gallery(product: product)

                VStack(alignment: .leading, spacing: 24) {
                    header
                    Hairline()
                    description
                    fabric
                    Hairline()
                    sizes
                    addToBag
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 56)
            }
        }
        .background(Theme.background)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    wishlist.toggle(product)
                } label: {
                    Image(systemName: wishlist.contains(product) ? "heart.fill" : "heart")
                        .font(.system(size: 15, weight: .light))
                        .foregroundStyle(Theme.cream)
                }
            }
        }
        .sheet(isPresented: $showSizeGuide) {
            SizeGuideView()
        }
        .overlay {
            if showAddedConfirmation {
                addedConfirmation
            }
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(product.title)
                .font(.system(size: 17, weight: .light))
                .tracking(3)
                .foregroundStyle(Theme.cream)
            Text(product.priceLabel)
                .font(.system(size: 14, weight: .light))
                .foregroundStyle(Theme.creamDim)
        }
    }

    @ViewBuilder
    private var description: some View {
        if !product.details.isEmpty {
            Text(product.details)
                .font(.system(size: 12.5, weight: .light))
                .lineSpacing(5)
                .foregroundStyle(Theme.cream.opacity(0.85))
        }
    }

    private var fabric: some View {
        VStack(alignment: .leading, spacing: 8) {
            BrandHeader(text: "FABRIC", size: 10, tracking: 3)
            Text(product.fabricStory)
                .font(.system(size: 12, weight: .light))
                .lineSpacing(5)
                .foregroundStyle(Theme.creamDim)
        }
    }

    private var sizes: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                BrandHeader(text: "SIZE", size: 10, tracking: 3)
                Spacer()
                Button("SIZE GUIDE") {
                    showSizeGuide = true
                }
                .font(.system(size: 10, weight: .light))
                .tracking(2)
                .foregroundStyle(Theme.creamDim)
                .underline()
            }

            HStack(spacing: 10) {
                ForEach(displayVariants) { variant in
                    SizeCell(
                        variant: variant,
                        selected: selectedVariant?.id == variant.id
                    ) {
                        guard variant.available else { return }
                        Haptics.light()
                        selectedVariant = variant
                    }
                }
            }
        }
    }

    /// Prefer the canonical S–2XL order when the variant titles match it.
    private var displayVariants: [ProductVariant] {
        let order = Product.allSizes
        return product.variants.sorted { a, b in
            let ia = order.firstIndex(of: a.size) ?? Int.max
            let ib = order.firstIndex(of: b.size) ?? Int.max
            if ia != ib { return ia < ib }
            return a.size < b.size
        }
    }

    @ViewBuilder
    private var addToBag: some View {
        if product.soldOut {
            Button("SOLD OUT") {}
                .buttonStyle(PrimaryButtonStyle(enabled: false))
                .disabled(true)
        } else {
            Button(selectedVariant == nil ? "SELECT A SIZE" : "ADD TO BAG") {
                guard let selectedVariant else { return }
                cart.add(product: product, variant: selectedVariant)
                withAnimation(.easeOut(duration: 0.25)) {
                    showAddedConfirmation = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    withAnimation(.easeIn(duration: 0.35)) {
                        showAddedConfirmation = false
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle(enabled: selectedVariant != nil))
            .disabled(selectedVariant == nil)
        }
    }

    private var addedConfirmation: some View {
        VStack {
            Spacer()
            Text("ADDED TO BAG")
                .font(.system(size: 11, weight: .regular))
                .tracking(3)
                .foregroundStyle(Theme.background)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(Theme.cream)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .allowsHitTesting(false)
    }
}

// MARK: - Gallery

private struct Gallery: View {
    let product: Product

    @State private var page = 0
    @GestureState private var zoom: CGFloat = 1

    private var urls: [URL?] {
        product.imageURLs.isEmpty ? [nil] : product.imageURLs.map { Optional($0) }
    }

    var body: some View {
        TabView(selection: $page) {
            ForEach(Array(urls.enumerated()), id: \.offset) { index, url in
                RemoteImage(url: url, placeholderTitle: product.title)
                    .scaleEffect(page == index ? zoom : 1, anchor: .center)
                    .gesture(
                        MagnifyGesture()
                            .updating($zoom) { value, state, _ in
                                state = max(1, min(value.magnification, 3.5))
                            }
                    )
                    .animation(.spring(duration: 0.35), value: zoom)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: urls.count > 1 ? .automatic : .never))
        .indexViewStyle(.page(backgroundDisplayMode: .never))
        .frame(height: 520)
        .clipped()
        .background(Theme.background)
    }
}

private struct SizeCell: View {
    let variant: ProductVariant
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(variant.size)
                .font(.system(size: 11, weight: .light))
                .tracking(1)
                .frame(minWidth: 48, minHeight: 48)
                .background(selected ? Theme.cream : Color.clear)
                .foregroundStyle(
                    selected
                        ? Theme.background
                        : (variant.available ? Theme.cream : Theme.creamFaint)
                )
                .overlay(
                    Rectangle().strokeBorder(
                        variant.available ? Theme.hairline : Theme.cream.opacity(0.06),
                        lineWidth: 1
                    )
                )
                .overlay {
                    if !variant.available {
                        Rectangle()
                            .fill(Theme.creamFaint)
                            .frame(height: 1)
                            .rotationEffect(.degrees(-24))
                            .padding(6)
                    }
                }
        }
        .buttonStyle(.plain)
        .disabled(!variant.available)
    }
}
