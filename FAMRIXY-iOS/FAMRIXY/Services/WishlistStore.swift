import Foundation

/// On-device wishlist. Stores full product snapshots so SAVED works offline.
@MainActor
final class WishlistStore: ObservableObject {

    @Published private(set) var saved: [Product] = [] {
        didSet { persist() }
    }

    private static let storageKey = "famrixy.wishlist.products"

    init() {
        restore()
    }

    func contains(_ product: Product) -> Bool {
        saved.contains { $0.id == product.id }
    }

    func toggle(_ product: Product) {
        if let index = saved.firstIndex(where: { $0.id == product.id }) {
            saved.remove(at: index)
        } else {
            saved.append(product)
            Haptics.impact()
        }
    }

    func remove(_ product: Product) {
        saved.removeAll { $0.id == product.id }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private func restore() {
        guard
            let data = UserDefaults.standard.data(forKey: Self.storageKey),
            let stored = try? JSONDecoder().decode([Product].self, from: data)
        else { return }
        saved = stored
    }
}
