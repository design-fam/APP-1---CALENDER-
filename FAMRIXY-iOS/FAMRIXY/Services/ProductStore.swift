import Foundation

/// Loads the catalogue from the Storefront API, falling back to the
/// hardcoded Drop 1 lookbook when the store can't be reached.
@MainActor
final class ProductStore: ObservableObject {

    enum State: Equatable {
        case idle
        case loading
        case live
        case offline(reason: String)
    }

    @Published private(set) var products: [Product] = []
    @Published private(set) var state: State = .idle

    func loadIfNeeded() async {
        guard state == .idle else { return }
        await load()
    }

    func load() async {
        if products.isEmpty {
            state = .loading
        }
        do {
            let fetched = try await ShopifyService.shared.fetchProducts()
            if fetched.isEmpty {
                products = Product.fallbackCatalogue
                state = .offline(reason: "No live products yet — showing the Drop 1 lookbook.")
            } else {
                products = fetched
                state = .live
            }
        } catch {
            products = Product.fallbackCatalogue
            let reason = (error as? ShopifyError)?.errorDescription
                ?? "The store could not be reached."
            state = .offline(reason: reason)
        }
    }

    func product(withID id: String) -> Product? {
        products.first { $0.id == id }
    }
}
