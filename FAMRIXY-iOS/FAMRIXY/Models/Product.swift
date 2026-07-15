import Foundation

struct ProductVariant: Identifiable, Codable, Hashable {
    let id: String
    let size: String
    let available: Bool
}

struct Product: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let details: String
    let fabricStory: String
    let priceAmount: Decimal
    let imageURLs: [URL]
    let variants: [ProductVariant]

    var soldOut: Bool {
        variants.allSatisfy { !$0.available }
    }

    var priceLabel: String {
        Price.gbp(priceAmount)
    }

    var isOfflinePlaceholder: Bool {
        id.hasPrefix("offline-")
    }
}

enum Price {
    static func gbp(_ amount: Decimal) -> String {
        let number = NSDecimalNumber(decimal: amount)
        let value = number.doubleValue
        if value == value.rounded() {
            return "£\(Int(value))"
        }
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return "£" + (formatter.string(from: number) ?? "\(value)")
    }
}

extension Product {

    static let allSizes = ["S", "M", "L", "XL", "2XL"]

    private static func offlineVariants(for slug: String) -> [ProductVariant] {
        allSizes.map { size in
            ProductVariant(id: "offline-\(slug)-\(size)", size: size, available: true)
        }
    }

    /// Hardcoded Drop 1 catalogue, shown when the live store can't be reached
    /// or before the Storefront token has been configured.
    static let fallbackCatalogue: [Product] = [
        Product(
            id: "offline-solara-01",
            title: "SOLARA 01 BABY TEE",
            details: "Shrunken baby-tee silhouette cut close to the body. Ribbed collar, tonal stitch, FAMRIXY mark at the chest.",
            fabricStory: "190 GSM combed ring-spun cotton with 5% elastane. Pre-shrunk, enzyme-washed for a broken-in hand feel.",
            priceAmount: 45,
            imageURLs: [],
            variants: offlineVariants(for: "solara-01")
        ),
        Product(
            id: "offline-solyx-01",
            title: "SOLYX 01 LONG-SLEEVE",
            details: "Heavyweight long-sleeve with dropped shoulders and extended ribbed cuffs. Understated front, oversized back print.",
            fabricStory: "240 GSM heavyweight combed cotton. Garment-dyed, cold-washed, built to age with you.",
            priceAmount: 70,
            imageURLs: [],
            variants: offlineVariants(for: "solyx-01")
        ),
        Product(
            id: "offline-base-01-black",
            title: "BASE 01 SUNFADE TEE — BLACK",
            details: "Boxy staple tee with a hand-finished sunfade wash. No two pieces fade the same.",
            fabricStory: "220 GSM open-end cotton jersey. Sun-faded in small batches for an irregular, lived-in tone.",
            priceAmount: 55,
            imageURLs: [],
            variants: offlineVariants(for: "base-01-black")
        ),
        Product(
            id: "offline-base-01-grey-apricot",
            title: "BASE 01 SUNFADE TEE — GREY APRICOT",
            details: "The BASE 01 silhouette in a washed grey-apricot tone. Boxy fit, dropped shoulder, silent branding.",
            fabricStory: "220 GSM open-end cotton jersey. Sun-faded in small batches for an irregular, lived-in tone.",
            priceAmount: 55,
            imageURLs: [],
            variants: offlineVariants(for: "base-01-grey-apricot")
        ),
        Product(
            id: "offline-lyra-01",
            title: "LYRA 01 CROPPED CREWNECK",
            details: "Cropped crewneck with a raw-edge hem and compact body. Cut for layering over the SOLARA 01.",
            fabricStory: "320 GSM brushed-back fleece, 100% cotton face. Dense, structured, warm without weight.",
            priceAmount: 55,
            imageURLs: [],
            variants: offlineVariants(for: "lyra-01")
        ),
        Product(
            id: "offline-lunaris-01f",
            title: "LUNARIS 01F GRADIENT TEE",
            details: "Dip-dyed gradient tee moving from near-black into dusk tones. Finished with a tonal chest mark.",
            fabricStory: "220 GSM cotton jersey, hand dip-dyed. Each gradient breaks at a slightly different line.",
            priceAmount: 55,
            imageURLs: [],
            variants: offlineVariants(for: "lunaris-01f")
        ),
    ]
}
