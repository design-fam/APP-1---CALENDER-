import Foundation

/// Central configuration for the FAMRIXY app.
enum Config {

    // TODO: Paste your Shopify Storefront API access token here.
    // Generate it in Shopify admin → Sales channels → Headless (or a custom app
    // with Storefront API scopes: unauthenticated_read_product_listings,
    // unauthenticated_write_checkouts, unauthenticated_read_checkouts).
    static let storefrontAccessToken = ""

    static let shopDomain = "famrixy.com"
    static let apiVersion = "2025-01"

    static var endpoint: URL {
        URL(string: "https://\(shopDomain)/api/\(apiVersion)/graphql.json")!
    }

    /// True once a Storefront token has been pasted in.
    static var isLiveStoreConfigured: Bool {
        !storefrontAccessToken.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // Brand links
    static let contactEmail = "info@famrixy.com"
    static let instagramURL = URL(string: "https://www.instagram.com/famrixy.studio")!
    static let tiktokURL = URL(string: "https://www.tiktok.com/@famrixy")!
    static let shippingURL = URL(string: "https://famrixy.com/policies/shipping-policy")!
    static let returnsURL = URL(string: "https://famrixy.com/policies/refund-policy")!
    static let privacyURL = URL(string: "https://famrixy.com/pages/privacy-policy")!
    static let termsURL = URL(string: "https://famrixy.com/policies/terms-of-service")!

    static let freeShippingNote = "FREE UK SHIPPING ON ORDERS OVER £100"
}
