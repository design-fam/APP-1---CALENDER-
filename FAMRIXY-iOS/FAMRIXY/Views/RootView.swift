import SwiftUI

struct RootView: View {

    @EnvironmentObject private var cart: CartManager
    @State private var showLaunch = true

    var body: some View {
        ZStack {
            TabView {
                HomeView()
                    .tabItem { Label("HOME", systemImage: "house") }
                ShopView()
                    .tabItem { Label("SHOP", systemImage: "square.grid.2x2") }
                SavedView()
                    .tabItem { Label("SAVED", systemImage: "heart") }
                BagView()
                    .tabItem { Label("BAG", systemImage: "bag") }
                    .badge(cart.itemCount > 0 ? cart.itemCount : 0)
                InfoView()
                    .tabItem { Label("INFO", systemImage: "info.circle") }
            }

            if showLaunch {
                LaunchOverlay()
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .fullScreenCover(isPresented: $cart.showOrderConfirmed) {
            OrderConfirmedView()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.9) {
                withAnimation(.easeInOut(duration: 0.9)) {
                    showLaunch = false
                }
            }
        }
    }
}

/// FAMRIXY wordmark fades in on black, then the overlay dissolves into Home.
private struct LaunchOverlay: View {
    @State private var revealed = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            Wordmark(size: 30)
                .opacity(revealed ? 1 : 0)
                .scaleEffect(revealed ? 1 : 0.97)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.1)) {
                revealed = true
            }
        }
    }
}

/// Full-screen state shown after Shopify reports the checkout completed.
struct OrderConfirmedView: View {
    @EnvironmentObject private var cart: CartManager
    @State private var revealed = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 28) {
                Spacer()
                Text("ORDER CONFIRMED")
                    .font(.system(size: 20, weight: .thin))
                    .tracking(6)
                    .foregroundStyle(Theme.cream)
                Wordmark(size: 15)
                Text("A confirmation is on its way to your inbox.")
                    .font(.system(size: 12, weight: .light))
                    .foregroundStyle(Theme.creamDim)
                Spacer()
                Button("CONTINUE") {
                    cart.showOrderConfirmed = false
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .opacity(revealed ? 1 : 0)
        }
        .onAppear {
            Haptics.success()
            withAnimation(.easeOut(duration: 0.7)) {
                revealed = true
            }
        }
    }
}
