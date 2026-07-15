import SwiftUI
import UIKit
import ShopifyCheckoutSheetKit

@main
struct FAMRIXYApp: App {

    @StateObject private var productStore = ProductStore()
    @StateObject private var cart = CartManager()
    @StateObject private var wishlist = WishlistStore()

    init() {
        // Checkout sheet matches the app's dark identity.
        ShopifyCheckoutSheetKit.configure { configuration in
            configuration.colorScheme = .dark
        }

        // Solid near-black tab bar with cream selection.
        let background = UIColor(red: 10 / 255, green: 10 / 255, blue: 10 / 255, alpha: 1)
        let cream = UIColor(red: 245 / 255, green: 240 / 255, blue: 232 / 255, alpha: 1)
        let dim = cream.withAlphaComponent(0.45)

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = background
        appearance.shadowColor = cream.withAlphaComponent(0.12)
        for item in [appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance] {
            item.selected.iconColor = cream
            item.selected.titleTextAttributes = [
                .foregroundColor: cream,
                .font: UIFont.systemFont(ofSize: 9, weight: .light),
                .kern: 1.5,
            ]
            item.normal.iconColor = dim
            item.normal.titleTextAttributes = [
                .foregroundColor: dim,
                .font: UIFont.systemFont(ofSize: 9, weight: .light),
                .kern: 1.5,
            ]
        }
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(productStore)
                .environmentObject(cart)
                .environmentObject(wishlist)
                .preferredColorScheme(.dark)
                .tint(Theme.cream)
        }
    }
}
