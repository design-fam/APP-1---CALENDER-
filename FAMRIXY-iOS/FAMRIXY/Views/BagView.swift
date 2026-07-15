import SwiftUI

struct BagView: View {

    @EnvironmentObject private var cart: CartManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if cart.lines.isEmpty {
                    emptyState
                } else {
                    filledBag
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.background)
            .alert(
                "CHECKOUT",
                isPresented: Binding(
                    get: { cart.checkoutErrorMessage != nil },
                    set: { if !$0 { cart.checkoutErrorMessage = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(cart.checkoutErrorMessage ?? "")
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            BrandHeader(text: "BAG", size: 18, tracking: 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 18)
            Spacer()
            Image(systemName: "bag")
                .font(.system(size: 26, weight: .ultraLight))
                .foregroundStyle(Theme.creamDim)
            Text("YOUR BAG IS EMPTY")
                .font(.system(size: 12, weight: .light))
                .tracking(3)
                .foregroundStyle(Theme.cream)
            Text("Pieces you add will appear here.")
                .font(.system(size: 11, weight: .light))
                .foregroundStyle(Theme.creamDim)
            Spacer()
            Spacer()
        }
    }

    private var filledBag: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    BrandHeader(text: "BAG", size: 18, tracking: 6)
                        .padding(.top, 18)

                    VStack(spacing: 0) {
                        ForEach(cart.lines) { line in
                            BagRow(line: line)
                            Hairline()
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }

            summary
        }
    }

    private var summary: some View {
        VStack(spacing: 16) {
            Hairline()
            HStack {
                Text("SUBTOTAL")
                    .font(.system(size: 11, weight: .light))
                    .tracking(3)
                    .foregroundStyle(Theme.creamDim)
                Spacer()
                Text(cart.subtotalLabel)
                    .font(.system(size: 15, weight: .light))
                    .foregroundStyle(Theme.cream)
            }
            .padding(.horizontal, 24)

            Text(Config.freeShippingNote)
                .font(.system(size: 10, weight: .light))
                .tracking(2)
                .foregroundStyle(Theme.creamDim)

            Button {
                Haptics.impact()
                Task { await cart.beginCheckout() }
            } label: {
                if cart.isPreparingCheckout {
                    ProgressView()
                        .tint(Theme.background)
                } else {
                    Text("CHECKOUT")
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(cart.isPreparingCheckout)
            .padding(.horizontal, 24)
            .padding(.bottom, 12)
        }
        .background(Theme.background)
    }
}

private struct BagRow: View {
    @EnvironmentObject private var cart: CartManager
    let line: CartManager.Line

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            RemoteImage(url: line.product.imageURLs.first, placeholderTitle: line.product.title)
                .frame(width: 88, height: 116)

            VStack(alignment: .leading, spacing: 8) {
                Text(line.product.title)
                    .font(.system(size: 11, weight: .light))
                    .tracking(1.5)
                    .foregroundStyle(Theme.cream)
                    .lineLimit(2)

                Text("SIZE \(line.variant.size)")
                    .font(.system(size: 10, weight: .light))
                    .tracking(2)
                    .foregroundStyle(Theme.creamDim)

                Text(Price.gbp(line.product.priceAmount * Decimal(line.quantity)))
                    .font(.system(size: 12, weight: .light))
                    .foregroundStyle(Theme.cream)

                HStack(spacing: 18) {
                    stepper
                    Button("REMOVE") {
                        withAnimation(.easeOut(duration: 0.2)) {
                            cart.remove(line)
                        }
                    }
                    .font(.system(size: 9.5, weight: .light))
                    .tracking(2)
                    .foregroundStyle(Theme.creamDim)
                    .underline()
                }
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 18)
    }

    private var stepper: some View {
        HStack(spacing: 0) {
            Button {
                Haptics.light()
                cart.setQuantity(line.quantity - 1, for: line)
            } label: {
                Text("−")
                    .frame(width: 32, height: 32)
            }
            Text("\(line.quantity)")
                .font(.system(size: 11, weight: .light))
                .frame(width: 32, height: 32)
            Button {
                Haptics.light()
                cart.setQuantity(line.quantity + 1, for: line)
            } label: {
                Text("+")
                    .frame(width: 32, height: 32)
            }
        }
        .font(.system(size: 14, weight: .light))
        .foregroundStyle(Theme.cream)
        .overlay(Rectangle().strokeBorder(Theme.hairline, lineWidth: 1))
    }
}
