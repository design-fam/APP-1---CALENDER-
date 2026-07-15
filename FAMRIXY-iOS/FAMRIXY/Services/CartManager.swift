import Foundation
import SwiftUI
import UIKit
import SafariServices
import ShopifyCheckoutSheetKit

/// The bag. Local-first: line items live on device, and a Shopify cart is
/// created from them at checkout time (its ID is persisted for reuse by
/// the Storefront API). Checkout is presented with Shopify's Checkout
/// Sheet Kit — Apple Pay, Shop Pay, Klarna, PayPal and cards, all inside
/// Shopify's PCI-compliant sheet — with an SFSafariViewController fallback.
@MainActor
final class CartManager: NSObject, ObservableObject {

    struct Line: Identifiable, Codable, Hashable {
        let id: UUID
        let product: Product
        let variant: ProductVariant
        var quantity: Int
    }

    @Published private(set) var lines: [Line] = [] {
        didSet { persist() }
    }
    @Published var isPreparingCheckout = false
    @Published var checkoutErrorMessage: String?
    @Published var showOrderConfirmed = false

    private static let storageKey = "famrixy.bag.lines"

    override init() {
        super.init()
        restore()
    }

    // MARK: - Bag operations

    var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }

    var subtotal: Decimal {
        lines.reduce(Decimal(0)) { $0 + $1.product.priceAmount * Decimal($1.quantity) }
    }

    var subtotalLabel: String {
        Price.gbp(subtotal)
    }

    func add(product: Product, variant: ProductVariant) {
        if let index = lines.firstIndex(where: { $0.variant.id == variant.id }) {
            lines[index].quantity += 1
        } else {
            lines.append(Line(id: UUID(), product: product, variant: variant, quantity: 1))
        }
        Haptics.impact()
    }

    func setQuantity(_ quantity: Int, for line: Line) {
        guard let index = lines.firstIndex(where: { $0.id == line.id }) else { return }
        if quantity <= 0 {
            lines.remove(at: index)
        } else {
            lines[index].quantity = min(quantity, 10)
        }
    }

    func remove(_ line: Line) {
        lines.removeAll { $0.id == line.id }
    }

    func clear() {
        lines.removeAll()
    }

    // MARK: - Checkout

    func beginCheckout() async {
        checkoutErrorMessage = nil
        guard !lines.isEmpty else { return }

        guard Config.isLiveStoreConfigured else {
            checkoutErrorMessage = "Checkout opens once the live store is connected. Add the Storefront token in Config.swift."
            return
        }
        guard !lines.contains(where: { $0.product.isOfflinePlaceholder }) else {
            checkoutErrorMessage = "These pieces were added from the offline lookbook. Reconnect to the store, re-add them, and try again."
            return
        }

        isPreparingCheckout = true
        defer { isPreparingCheckout = false }

        do {
            let cart = try await ShopifyService.shared.createCart(
                lines: lines.map { (merchandiseID: $0.variant.id, quantity: $0.quantity) }
            )
            presentCheckoutSheet(url: cart.checkoutURL)
        } catch {
            checkoutErrorMessage = (error as? ShopifyError)?.errorDescription
                ?? "Checkout could not be started. Please try again."
        }
    }

    private func completeOrder() {
        clear()
        ShopifyService.shared.clearPersistedCartID()
        Haptics.success()
        showOrderConfirmed = true
    }

    // MARK: - Presentation

    private var presenter: UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }
        var top = window?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    private func presentCheckoutSheet(url: URL) {
        lastCheckoutURL = url
        guard let presenter else {
            presentSafariFallback(url: url)
            return
        }
        ShopifyCheckoutSheetKit.present(checkout: url, from: presenter, delegate: self)
    }

    private func presentSafariFallback(url: URL) {
        guard let presenter else { return }
        let safari = SFSafariViewController(url: url)
        safari.preferredBarTintColor = UIColor(red: 10 / 255, green: 10 / 255, blue: 10 / 255, alpha: 1)
        safari.preferredControlTintColor = UIColor(red: 245 / 255, green: 240 / 255, blue: 232 / 255, alpha: 1)
        presenter.present(safari, animated: true)
    }

    private var lastCheckoutURL: URL?
}

// MARK: - CheckoutDelegate

extension CartManager: CheckoutDelegate {

    nonisolated func checkoutDidComplete(event: CheckoutCompletedEvent) {
        Task { @MainActor in
            self.presenter?.dismiss(animated: true) {
                Task { @MainActor in
                    self.completeOrder()
                }
            }
        }
    }

    nonisolated func checkoutDidCancel() {
        Task { @MainActor in
            self.presenter?.dismiss(animated: true)
        }
    }

    nonisolated func checkoutDidFail(error: CheckoutError) {
        Task { @MainActor in
            self.presenter?.dismiss(animated: true) {
                Task { @MainActor in
                    if let url = self.lastCheckoutURL {
                        self.presentSafariFallback(url: url)
                    } else {
                        self.checkoutErrorMessage = "Checkout could not be opened. Please try again."
                    }
                }
            }
        }
    }

    nonisolated func checkoutDidClickLink(url: URL) {
        Task { @MainActor in
            UIApplication.shared.open(url)
        }
    }

    nonisolated func checkoutDidEmitWebPixelEvent(event: PixelEvent) {
        // Analytics pixels are intentionally not forwarded — the app does no tracking.
    }
}

// MARK: - Persistence

private extension CartManager {

    func persist() {
        if let data = try? JSONEncoder().encode(lines) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    func restore() {
        guard
            let data = UserDefaults.standard.data(forKey: Self.storageKey),
            let stored = try? JSONDecoder().decode([Line].self, from: data)
        else { return }
        lines = stored
    }
}
