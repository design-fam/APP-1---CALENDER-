import Foundation

enum ShopifyError: LocalizedError {
    case notConfigured
    case badResponse
    case graphQL(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "The live store is not configured yet. Add your Storefront API token in Config.swift."
        case .badResponse:
            return "The store could not be reached. Check your connection and try again."
        case .graphQL(let message):
            return message
        }
    }
}

/// Thin async client for the Shopify Storefront GraphQL API.
struct ShopifyService {

    static let shared = ShopifyService()

    private static let cartIDKey = "famrixy.cart.id"

    // MARK: - Products

    func fetchProducts() async throws -> [Product] {
        let query = """
        {
          products(first: 50, sortKey: CREATED_AT, reverse: true) {
            edges {
              node {
                id
                title
                description
                images(first: 10) { edges { node { url } } }
                variants(first: 10) {
                  edges {
                    node {
                      id
                      title
                      availableForSale
                      price { amount currencyCode }
                    }
                  }
                }
              }
            }
          }
        }
        """
        let data = try await execute(query: query, variables: nil)

        guard
            let productsDict = data["products"] as? [String: Any],
            let edges = productsDict["edges"] as? [[String: Any]]
        else { throw ShopifyError.badResponse }

        var products: [Product] = []
        for edge in edges {
            guard
                let node = edge["node"] as? [String: Any],
                let id = node["id"] as? String,
                let title = node["title"] as? String
            else { continue }

            let description = (node["description"] as? String) ?? ""

            var imageURLs: [URL] = []
            if let images = node["images"] as? [String: Any],
               let imageEdges = images["edges"] as? [[String: Any]] {
                for imageEdge in imageEdges {
                    if let imageNode = imageEdge["node"] as? [String: Any],
                       let urlString = imageNode["url"] as? String,
                       let url = URL(string: urlString) {
                        imageURLs.append(url)
                    }
                }
            }

            var variants: [ProductVariant] = []
            var price: Decimal = 0
            if let variantsDict = node["variants"] as? [String: Any],
               let variantEdges = variantsDict["edges"] as? [[String: Any]] {
                for variantEdge in variantEdges {
                    guard
                        let variantNode = variantEdge["node"] as? [String: Any],
                        let variantID = variantNode["id"] as? String
                    else { continue }
                    let sizeTitle = (variantNode["title"] as? String) ?? "ONE SIZE"
                    let available = (variantNode["availableForSale"] as? Bool) ?? false
                    if let priceDict = variantNode["price"] as? [String: Any],
                       let amountString = priceDict["amount"] as? String,
                       let amount = Decimal(string: amountString) {
                        price = amount
                    }
                    variants.append(ProductVariant(id: variantID, size: sizeTitle.uppercased(), available: available))
                }
            }

            products.append(Product(
                id: id,
                title: title.uppercased(),
                details: description,
                fabricStory: "Heavyweight combed cotton, cut and finished in small runs. Cold wash, dry flat.",
                priceAmount: price,
                imageURLs: imageURLs,
                variants: variants
            ))
        }
        return products
    }

    // MARK: - Cart

    struct Cart {
        let id: String
        let checkoutURL: URL
    }

    var persistedCartID: String? {
        UserDefaults.standard.string(forKey: Self.cartIDKey)
    }

    func persistCartID(_ id: String) {
        UserDefaults.standard.set(id, forKey: Self.cartIDKey)
    }

    func clearPersistedCartID() {
        UserDefaults.standard.removeObject(forKey: Self.cartIDKey)
    }

    func createCart(lines: [(merchandiseID: String, quantity: Int)]) async throws -> Cart {
        let mutation = """
        mutation cartCreate($input: CartInput!) {
          cartCreate(input: $input) {
            cart { id checkoutUrl }
            userErrors { message }
          }
        }
        """
        let lineInputs: [[String: Any]] = lines.map {
            ["merchandiseId": $0.merchandiseID, "quantity": $0.quantity]
        }
        let variables: [String: Any] = ["input": ["lines": lineInputs]]
        let data = try await execute(query: mutation, variables: variables)
        let cart = try parseCartPayload(data, key: "cartCreate")
        persistCartID(cart.id)
        return cart
    }

    func addLines(cartID: String, lines: [(merchandiseID: String, quantity: Int)]) async throws -> Cart {
        let mutation = """
        mutation cartLinesAdd($cartId: ID!, $lines: [CartLineInput!]!) {
          cartLinesAdd(cartId: $cartId, lines: $lines) {
            cart { id checkoutUrl }
            userErrors { message }
          }
        }
        """
        let lineInputs: [[String: Any]] = lines.map {
            ["merchandiseId": $0.merchandiseID, "quantity": $0.quantity]
        }
        let variables: [String: Any] = ["cartId": cartID, "lines": lineInputs]
        let data = try await execute(query: mutation, variables: variables)
        return try parseCartPayload(data, key: "cartLinesAdd")
    }

    func updateLine(cartID: String, lineID: String, quantity: Int) async throws -> Cart {
        let mutation = """
        mutation cartLinesUpdate($cartId: ID!, $lines: [CartLineUpdateInput!]!) {
          cartLinesUpdate(cartId: $cartId, lines: $lines) {
            cart { id checkoutUrl }
            userErrors { message }
          }
        }
        """
        let variables: [String: Any] = [
            "cartId": cartID,
            "lines": [["id": lineID, "quantity": quantity]],
        ]
        let data = try await execute(query: mutation, variables: variables)
        return try parseCartPayload(data, key: "cartLinesUpdate")
    }

    func removeLines(cartID: String, lineIDs: [String]) async throws -> Cart {
        let mutation = """
        mutation cartLinesRemove($cartId: ID!, $lineIds: [ID!]!) {
          cartLinesRemove(cartId: $cartId, lineIds: $lineIds) {
            cart { id checkoutUrl }
            userErrors { message }
          }
        }
        """
        let variables: [String: Any] = ["cartId": cartID, "lineIds": lineIDs]
        let data = try await execute(query: mutation, variables: variables)
        return try parseCartPayload(data, key: "cartLinesRemove")
    }

    private func parseCartPayload(_ data: [String: Any], key: String) throws -> Cart {
        guard let payload = data[key] as? [String: Any] else { throw ShopifyError.badResponse }
        if let errors = payload["userErrors"] as? [[String: Any]],
           let first = errors.first,
           let message = first["message"] as? String {
            throw ShopifyError.graphQL(message)
        }
        guard
            let cartDict = payload["cart"] as? [String: Any],
            let id = cartDict["id"] as? String,
            let urlString = cartDict["checkoutUrl"] as? String,
            let url = URL(string: urlString)
        else { throw ShopifyError.badResponse }
        return Cart(id: id, checkoutURL: url)
    }

    // MARK: - Transport

    private func execute(query: String, variables: [String: Any]?) async throws -> [String: Any] {
        guard Config.isLiveStoreConfigured else { throw ShopifyError.notConfigured }

        var request = URLRequest(url: Config.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(Config.storefrontAccessToken, forHTTPHeaderField: "X-Shopify-Storefront-Access-Token")

        var body: [String: Any] = ["query": query]
        if let variables {
            body["variables"] = variables
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw ShopifyError.badResponse
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ShopifyError.badResponse
        }
        if let errors = json["errors"] as? [[String: Any]],
           let first = errors.first,
           let message = first["message"] as? String {
            throw ShopifyError.graphQL(message)
        }
        guard let dataDict = json["data"] as? [String: Any] else {
            throw ShopifyError.badResponse
        }
        return dataDict
    }
}
