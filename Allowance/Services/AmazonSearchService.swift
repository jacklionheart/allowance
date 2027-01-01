import Foundation

// MARK: - Starter Shelf

enum StarterAmazonItems {
    static let all: [AmazonItem] = [
        AmazonItem(id: "rover", name: "LEGO Space Rover", price: 29.99, imageURL: nil, sfSymbol: "car.side", accentName: "sky", tags: "lego space toy building"),
        AmazonItem(id: "water", name: "Watercolor set", price: 24.99, imageURL: nil, sfSymbol: "paintpalette", accentName: "coral", tags: "art paint watercolor brush"),
        AmazonItem(id: "tiles", name: "Magna-Tiles Mini", price: 19.99, imageURL: nil, sfSymbol: "square.on.square", accentName: "sun", tags: "magnet building blocks tiles"),
        AmazonItem(id: "capy", name: "Plush Capybara", price: 14.50, imageURL: nil, sfSymbol: "hare", accentName: "berry", tags: "plush stuffed animal capybara"),
        AmazonItem(id: "magic", name: "Magic Kit", price: 16.99, imageURL: nil, sfSymbol: "wand.and.stars", accentName: "lilac", tags: "magic tricks game kit"),
        AmazonItem(id: "pokebook", name: "Pokémon Encyclopedia", price: 15.50, imageURL: nil, sfSymbol: "book.closed", accentName: "nudge", tags: "pokemon book guide"),
        AmazonItem(id: "soccer", name: "Soccer Ball", price: 21.99, imageURL: nil, sfSymbol: "soccerball", accentName: "done", tags: "soccer ball sports outdoor"),
        AmazonItem(id: "markers", name: "Brush Markers", price: 18.00, imageURL: nil, sfSymbol: "pencil.tip", accentName: "mint", tags: "markers art drawing coloring"),
        AmazonItem(id: "dragon", name: "LEGO Creator Dragon", price: 19.99, imageURL: nil, sfSymbol: "flame", accentName: "coral", tags: "lego dragon creator toy"),
        AmazonItem(id: "minecraft", name: "LEGO Minecraft Box", price: 24.99, imageURL: nil, sfSymbol: "cube", accentName: "done", tags: "lego minecraft building toy"),
        AmazonItem(id: "binder", name: "Pokémon Card Binder", price: 16.99, imageURL: nil, sfSymbol: "rectangle.grid.2x2", accentName: "sky", tags: "pokemon binder cards sleeves"),
        AmazonItem(id: "etb", name: "Pokémon Booster Bundle", price: 28.99, imageURL: nil, sfSymbol: "shippingbox", accentName: "sun", tags: "pokemon cards booster pack box"),
        AmazonItem(id: "ttr", name: "Ticket to Ride First Journey", price: 29.99, imageURL: nil, sfSymbol: "tram", accentName: "mint", tags: "board game train family"),
        AmazonItem(id: "uno", name: "UNO Flip Card Game", price: 6.99, imageURL: nil, sfSymbol: "suit.club", accentName: "lilac", tags: "card game uno family"),
        AmazonItem(id: "dogman", name: "Dog Man Box Set", price: 24.50, imageURL: nil, sfSymbol: "books.vertical", accentName: "berry", tags: "book comic dog man reading"),
        AmazonItem(id: "sketch", name: "Hardcover Sketchbook", price: 11.99, imageURL: nil, sfSymbol: "book", accentName: "coral", tags: "sketchbook drawing art paper"),
        AmazonItem(id: "origami", name: "Origami Paper Kit", price: 12.99, imageURL: nil, sfSymbol: "paperplane", accentName: "sun", tags: "craft paper origami art"),
        AmazonItem(id: "rocks", name: "National Geographic Geodes", price: 19.99, imageURL: nil, sfSymbol: "sparkles", accentName: "sky", tags: "science rocks crystal stem kit")
    ]
}

// MARK: - Home Server Bridge & URL Helper

struct ServerConfigResponse: Decodable {
    let amazonLive: Bool
    let provider: String?
}

struct AmazonSearchResponse: Decodable {
    let configured: Bool
    let provider: String?
    let items: [WireAmazonItem]
}

struct WireAmazonItem: Decodable {
    let id: String
    let name: String
    let price: Double
    let img: String?
    let rating: Double?
    let reviews: Int?
    let prime: Bool?
    let url: String?
}

actor AmazonSearchService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchServerConfig(baseURL: String) async -> ServerConfigResponse {
        let clean = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
        guard let url = URL(string: "\(clean)/api/config") else {
            return ServerConfigResponse(amazonLive: false, provider: nil)
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 3.0
        guard let (data, response) = try? await session.data(for: request),
              let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
              let cfg = try? JSONDecoder().decode(ServerConfigResponse.self, from: data) else {
            return ServerConfigResponse(amazonLive: false, provider: nil)
        }
        return cfg
    }

    func search(query: String, baseURL: String) async throws -> (live: Bool, items: [AmazonItem]) {
        let clean = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
        if let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: "\(clean)/api/amazon/search?q=\(encoded)") {
            var request = URLRequest(url: url)
            request.timeoutInterval = 12.0
            if let (data, response) = try? await session.data(for: request),
               let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
               let decoded = try? JSONDecoder().decode(AmazonSearchResponse.self, from: data),
               decoded.configured {
                let items = decoded.items.map { wire in
                    AmazonItem(
                        id: wire.id,
                        name: wire.name,
                        price: wire.price,
                        imageURL: wire.img,
                        sfSymbol: "bag",
                        accentName: "sky",
                        rating: wire.rating,
                        reviewCount: wire.reviews,
                        isPrime: wire.prime ?? false,
                        productURL: wire.url
                    )
                }
                return (true, items)
            }
        }
        return (false, Self.filterLocalShelf(query: query))
    }

    static func filterLocalShelf(query: String) -> [AmazonItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return StarterAmazonItems.all }
        return StarterAmazonItems.all.filter {
            $0.name.lowercased().contains(q) || $0.tags.contains(q)
        }
    }

    static func extractTitleFromURL(_ raw: String) -> String? {
        let withScheme = raw.hasPrefix("http") ? raw : "https://\(raw)"
        guard let url = URL(string: withScheme),
              let host = url.host?.lowercased() else { return nil }
        let parts = url.pathComponents.filter { $0 != "/" && !$0.isEmpty }
        var slug = ""
        if host.contains("amazon") {
            if let dpIdx = parts.firstIndex(of: "dp"), dpIdx > 0 {
                let candidate = parts[dpIdx - 1]
                if candidate.lowercased() != "gp" { slug = candidate }
            }
        } else if host.contains("tcgplayer") {
            if let prodIdx = parts.firstIndex(of: "product"), prodIdx + 2 < parts.count {
                slug = parts[prodIdx + 2].replacingOccurrences(of: "pokemon-", with: "")
            }
        }
        let cleaned = slug
            .removingPercentEncoding?
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !cleaned.isEmpty else { return nil }
        return cleaned.split(separator: " ").prefix(6).map { $0.capitalized }.joined(separator: " ")
    }
}
