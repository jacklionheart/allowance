import Foundation

// MARK: - Protocol

protocol PokemonCardServiceProtocol {
    func search(query: String, limit: Int, offset: Int) async throws -> PokemonSearchPage
}

struct PokemonSearchPage {
    var cards: [PokemonCard]
    var totalMatches: Int
    var hasMore: Bool
}

// MARK: - Starter Shelf

enum StarterPokemonCards {
    static let all: [PokemonCard] = [
        PokemonCard(
            id: "swsh4-44", name: "Pikachu VMAX", setName: "Vivid Voltage", cardNumber: "044",
            imageURL: "https://images.pokemontcg.io/swsh4/44.png",
            highResImageURL: "https://images.pokemontcg.io/swsh4/44_hires.png",
            prices: ConditionPrices(nearMint: 22.90, lightlyPlayed: 18.40, moderatelyPlayed: 14.10),
            tcgplayerProductID: 226434
        ),
        PokemonCard(
            id: "sv3-125", name: "Charizard ex", setName: "Obsidian Flames", cardNumber: "125",
            imageURL: "https://images.pokemontcg.io/sv3/125.png",
            highResImageURL: "https://images.pokemontcg.io/sv3/125_hires.png",
            prices: ConditionPrices(nearMint: 15.50, lightlyPlayed: 12.80, moderatelyPlayed: 9.90),
            tcgplayerProductID: 509980
        ),
        PokemonCard(
            id: "sv3pt5-151", name: "Mew ex", setName: "151", cardNumber: "151",
            imageURL: "https://images.pokemontcg.io/sv3pt5/151.png",
            highResImageURL: "https://images.pokemontcg.io/sv3pt5/151_hires.png",
            prices: ConditionPrices(nearMint: 10.80, lightlyPlayed: 8.90, moderatelyPlayed: 6.80),
            tcgplayerProductID: 516695
        ),
        PokemonCard(
            id: "sv05-104", name: "Gengar ex", setName: "Temporal Forces", cardNumber: "104",
            imageURL: "https://assets.tcgdex.net/en/sv/sv05/104/low.webp",
            highResImageURL: "https://assets.tcgdex.net/en/sv/sv05/104/high.webp",
            prices: ConditionPrices(nearMint: 6.73, lightlyPlayed: 5.72, moderatelyPlayed: 4.37),
            tcgplayerProductID: 542848
        ),
        PokemonCard(
            id: "sv3pt5-166", name: "Bulbasaur", setName: "151", cardNumber: "166",
            imageURL: "https://images.pokemontcg.io/sv3pt5/166.png",
            highResImageURL: "https://images.pokemontcg.io/sv3pt5/166_hires.png",
            prices: ConditionPrices(nearMint: 26.50, lightlyPlayed: 21.50, moderatelyPlayed: 16.50),
            tcgplayerProductID: 517039
        ),
        PokemonCard(
            id: "sv3pt5-170", name: "Squirtle", setName: "151", cardNumber: "170",
            imageURL: "https://images.pokemontcg.io/sv3pt5/170.png",
            highResImageURL: "https://images.pokemontcg.io/sv3pt5/170_hires.png",
            prices: ConditionPrices(nearMint: 28.00, lightlyPlayed: 22.80, moderatelyPlayed: 17.40),
            tcgplayerProductID: 517043
        ),
        PokemonCard(
            id: "swsh7-94", name: "Umbreon V", setName: "Evolving Skies", cardNumber: "094",
            imageURL: "https://images.pokemontcg.io/swsh7/94.png",
            highResImageURL: "https://images.pokemontcg.io/swsh7/94_hires.png",
            prices: ConditionPrices(nearMint: 13.40, lightlyPlayed: 11.20, moderatelyPlayed: 8.50),
            tcgplayerProductID: 246720
        ),
        PokemonCard(
            id: "swsh7-111", name: "Rayquaza VMAX", setName: "Evolving Skies", cardNumber: "111",
            imageURL: "https://images.pokemontcg.io/swsh7/111.png",
            highResImageURL: "https://images.pokemontcg.io/swsh7/111_hires.png",
            prices: ConditionPrices(nearMint: 29.00, lightlyPlayed: 24.50, moderatelyPlayed: 18.90),
            tcgplayerProductID: 246733
        ),
        PokemonCard(
            id: "swsh12-138", name: "Lugia V", setName: "Silver Tempest", cardNumber: "138",
            imageURL: "https://images.pokemontcg.io/swsh12/138.png",
            highResImageURL: "https://images.pokemontcg.io/swsh12/138_hires.png",
            prices: ConditionPrices(nearMint: 11.50, lightlyPlayed: 9.60, moderatelyPlayed: 7.40),
            tcgplayerProductID: 451835
        ),
        PokemonCard(
            id: "sv3pt5-143", name: "Snorlax", setName: "151", cardNumber: "143",
            imageURL: "https://images.pokemontcg.io/sv3pt5/143.png",
            highResImageURL: "https://images.pokemontcg.io/sv3pt5/143_hires.png",
            prices: ConditionPrices(nearMint: 5.90, lightlyPlayed: 4.80, moderatelyPlayed: 3.60),
            tcgplayerProductID: 516687
        ),
        PokemonCard(
            id: "sv6-188", name: "Eevee", setName: "Twilight Masquerade", cardNumber: "188",
            imageURL: "https://images.pokemontcg.io/sv6/188.png",
            highResImageURL: "https://images.pokemontcg.io/sv6/188_hires.png",
            prices: ConditionPrices(nearMint: 16.00, lightlyPlayed: 13.20, moderatelyPlayed: 10.10),
            tcgplayerProductID: 550232
        ),
        PokemonCard(
            id: "sv3pt5-168", name: "Charmander", setName: "151", cardNumber: "168",
            imageURL: "https://images.pokemontcg.io/sv3pt5/168.png",
            highResImageURL: "https://images.pokemontcg.io/sv3pt5/168_hires.png",
            prices: ConditionPrices(nearMint: 29.50, lightlyPlayed: 24.00, moderatelyPlayed: 18.50),
            tcgplayerProductID: 517041
        )
    ]
}

// MARK: - Live TCGdex Service (Complete English Pokémon TCG + Daily TCGplayer Prices)

actor PokemonCardService: PokemonCardServiceProtocol {
    private let session: URLSession
    private var detailCache: [String: PokemonCard] = [:]
    private var listCache: [String: [TCGdexBrief]] = [:]

    init(session: URLSession = .shared) {
        self.session = session
    }

    func search(query: String, limit: Int = 16, offset: Int = 0) async throws -> PokemonSearchPage {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return PokemonSearchPage(cards: StarterPokemonCards.all, totalMatches: StarterPokemonCards.all.count, hasMore: false)
        }

        let cacheKey = trimmed.lowercased()
        let matches: [TCGdexBrief]
        if let cached = listCache[cacheKey] {
            matches = cached
        } else {
            var rows = try await fetchBriefList(term: trimmed)
            if rows.isEmpty && (trimmed.contains("-") || trimmed.contains(" ")) {
                let alt = trimmed.contains("-") ? trimmed.replacingOccurrences(of: "-", with: " ") : trimmed.replacingOccurrences(of: " ", with: "-")
                rows = try await fetchBriefList(term: alt)
            }
            if rows.isEmpty, let firstWord = trimmed.split(separator: " ").first {
                rows = try await fetchBriefList(term: String(firstWord))
            }
            let physical = rows.filter { Self.isPhysicalCard($0) }.reversed()
            matches = Array(physical)
            listCache[cacheKey] = matches
        }

        let slice = Array(matches.dropFirst(offset).prefix(limit))
        let hydrated = await hydrate(slice)
        return PokemonSearchPage(
            cards: hydrated,
            totalMatches: matches.count,
            hasMore: offset + slice.count < matches.count
        )
    }

    static func isPhysicalCard(_ brief: TCGdexBrief) -> Bool {
        guard let image = brief.image, !image.isEmpty else { return false }
        if image.localizedCaseInsensitiveContains("/tcgp/") { return false }
        let upper = brief.id.uppercased()
        if upper.hasPrefix("P-A") || upper.hasPrefix("A1") || upper.hasPrefix("A2") || upper.hasPrefix("B1") {
            return false
        }
        return true
    }

    static func parseCardDetail(from data: Data) throws -> PokemonCard {
        let detail = try JSONDecoder().decode(TCGdexDetail.self, from: data)
        let (prices, productID) = extractTCGplayerPricing(from: detail.pricing?.tcgplayer)
        let baseImg = detail.image ?? ""
        return PokemonCard(
            id: detail.id,
            name: detail.name,
            setName: detail.set?.name ?? "",
            cardNumber: detail.localId ?? "",
            imageURL: baseImg.isEmpty ? "" : "\(baseImg)/low.webp",
            highResImageURL: baseImg.isEmpty ? "" : "\(baseImg)/high.webp",
            prices: prices,
            tcgplayerProductID: productID
        )
    }

    static func extractTCGplayerPricing(from tcg: TCGdexTCGplayer?) -> (ConditionPrices, Int?) {
        guard let tcg else { return (ConditionPrices(), nil) }
        let buckets = [tcg.holofoil, tcg.normal, tcg.reverseHolofoil, tcg.firstEditionHolofoil, tcg.unlimitedHolofoil]
        for bucket in buckets {
            if let bucket, let market = bucket.marketPrice ?? bucket.midPrice ?? bucket.lowPrice, market > 0 {
                return (ConditionPrices.derived(marketPrice: market, lowPrice: bucket.lowPrice), bucket.productId)
            }
        }
        return (ConditionPrices(), nil)
    }

    private func fetchBriefList(term: String) async throws -> [TCGdexBrief] {
        guard let encoded = term.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "https://api.tcgdex.net/v2/en/cards?name=\(encoded)") else {
            return []
        }
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([TCGdexBrief].self, from: data)
    }

    private func hydrate(_ briefs: [TCGdexBrief]) async -> [PokemonCard] {
        await withTaskGroup(of: (Int, PokemonCard).self) { group in
            for (index, brief) in briefs.enumerated() {
                group.addTask {
                    if let cached = await self.cachedDetail(for: brief.id) {
                        return (index, cached)
                    }
                    let card = await self.fetchSingleCard(brief)
                    await self.storeDetail(card)
                    return (index, card)
                }
            }
            var pairs: [(Int, PokemonCard)] = []
            for await pair in group {
                pairs.append(pair)
            }
            return pairs.sorted { $0.0 < $1.0 }.map(\.1)
        }
    }

    private func cachedDetail(for id: String) -> PokemonCard? { detailCache[id] }
    private func storeDetail(_ card: PokemonCard) { detailCache[card.id] = card }

    private func fetchSingleCard(_ brief: TCGdexBrief) async -> PokemonCard {
        if let encoded = brief.id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
           let url = URL(string: "https://api.tcgdex.net/v2/en/cards/\(encoded)"),
           let (data, response) = try? await session.data(from: url),
           let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode),
           let parsed = try? Self.parseCardDetail(from: data) {
            return parsed
        }
        let baseImg = brief.image ?? ""
        return PokemonCard(
            id: brief.id,
            name: brief.name,
            setName: "",
            cardNumber: brief.localId ?? "",
            imageURL: baseImg.isEmpty ? "" : "\(baseImg)/low.webp",
            highResImageURL: baseImg.isEmpty ? "" : "\(baseImg)/high.webp",
            prices: ConditionPrices(),
            tcgplayerProductID: nil
        )
    }
}

// MARK: - TCGdex Wire Types

struct TCGdexBrief: Decodable {
    let id: String
    let localId: String?
    let name: String
    let image: String?
}

struct TCGdexDetail: Decodable {
    let id: String
    let localId: String?
    let name: String
    let image: String?
    let set: TCGdexSet?
    let pricing: TCGdexPricing?
}

struct TCGdexSet: Decodable {
    let id: String?
    let name: String?
}

struct TCGdexPricing: Decodable {
    let tcgplayer: TCGdexTCGplayer?
}

struct TCGdexTCGplayer: Decodable {
    let holofoil: TCGdexPriceBucket?
    let normal: TCGdexPriceBucket?
    let reverseHolofoil: TCGdexPriceBucket?
    let firstEditionHolofoil: TCGdexPriceBucket?
    let unlimitedHolofoil: TCGdexPriceBucket?

    enum CodingKeys: String, CodingKey {
        case holofoil
        case normal
        case reverseHolofoil = "reverse-holofoil"
        case firstEditionHolofoil = "1st-edition-holofoil"
        case unlimitedHolofoil = "unlimited-holofoil"
    }
}

struct TCGdexPriceBucket: Decodable {
    let productId: Int?
    let lowPrice: Double?
    let midPrice: Double?
    let marketPrice: Double?
}
