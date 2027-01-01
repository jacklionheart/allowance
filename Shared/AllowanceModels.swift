import Foundation

// MARK: - Money Formatting

enum MoneyFormat {
    static func dollars(_ amount: Double) -> String {
        let rounded = (amount * 100).rounded() / 100
        return String(format: "$%.2f", rounded)
    }

    static func short(_ amount: Double) -> String {
        let cents = Int((amount * 100).rounded())
        if cents > 0 && cents < 100 {
            return "\(cents)¢"
        }
        return dollars(amount)
    }
}

// MARK: - Kid & Theme Identity

enum KidID: String, Codable, CaseIterable, Identifiable, Hashable {
    case gaia
    case luca

    var id: String { rawValue }
    var initial: String {
        switch self {
        case .gaia: return "G"
        case .luca: return "L"
        }
    }
}

enum TaskIconKind: String, Codable, CaseIterable, Hashable {
    case dishes
    case bed
    case towel
    case toys
    case table
    case cat
    case music
    case check

    var sfSymbol: String {
        switch self {
        case .dishes: return "fork.knife.circle"
        case .bed: return "bed.double"
        case .towel: return "tshirt"
        case .toys: return "cube.transparent"
        case .table: return "fork.knife"
        case .cat: return "pawprint"
        case .music: return "music.note"
        case .check: return "checkmark.circle"
        }
    }

    static func infer(from name: String) -> TaskIconKind {
        let s = name.lowercased()
        if s.contains("dish") { return .dishes }
        if s.contains("bed") { return .bed }
        if s.contains("towel") || s.contains("laundry") || s.contains("fold") { return .towel }
        if s.contains("toy") || s.contains("tidy") { return .toys }
        if s.contains("table") { return .table }
        if s.contains("cat") || s.contains("dog") || s.contains("pet") { return .cat }
        if s.contains("music") || s.contains("piano") || s.contains("violin") { return .music }
        return .check
    }
}

// MARK: - Tasks

struct AllowanceTask: Identifiable, Codable, Hashable {
    var id: String
    var label: String
    var icon: TaskIconKind
    var price: Double
    var weeklyCap: Int
    var completedCount: Int
    var isMusic: Bool = false
}

// MARK: - Goals (TCGplayer Pokémon Cards, Amazon, Custom)

enum CardCondition: String, Codable, CaseIterable, Identifiable, Hashable {
    case lightlyPlayed = "LP"
    case nearMint = "NM"
    case moderatelyPlayed = "MP"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lightlyPlayed: return "Lightly Played"
        case .nearMint: return "Near Mint"
        case .moderatelyPlayed: return "Moderately Played"
        }
    }

    var shortLabel: String { rawValue }
}

struct ConditionPrices: Codable, Hashable {
    var nearMint: Double?
    var lightlyPlayed: Double?
    var moderatelyPlayed: Double?

    func price(for condition: CardCondition) -> Double? {
        switch condition {
        case .nearMint: return nearMint
        case .lightlyPlayed: return lightlyPlayed
        case .moderatelyPlayed: return moderatelyPlayed
        }
    }

    static func derived(marketPrice: Double, lowPrice: Double? = nil) -> ConditionPrices {
        let nm = (marketPrice * 100).rounded() / 100
        let low = lowPrice ?? (marketPrice * 0.75)
        let blendedLP = min(marketPrice * 0.86, marketPrice * 0.85 + min(marketPrice, low) * 0.15)
        let lp = (max(0.25, blendedLP) * 100).rounded() / 100
        let mp = (max(0.25, marketPrice * 0.65) * 100).rounded() / 100
        return ConditionPrices(nearMint: nm, lightlyPlayed: lp, moderatelyPlayed: mp)
    }
}

struct PokemonCard: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var setName: String
    var cardNumber: String
    var imageURL: String
    var highResImageURL: String
    var prices: ConditionPrices
    var tcgplayerProductID: Int?

    func tcgplayerURL(condition: CardCondition) -> URL? {
        let condParam = condition.displayName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Lightly%20Played"
        if let productID = tcgplayerProductID {
            return URL(string: "https://www.tcgplayer.com/product/\(productID)?Condition=\(condParam)&Language=English")
        }
        let q = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
        return URL(string: "https://www.tcgplayer.com/search/pokemon/product?q=\(q)")
    }
}

struct AmazonItem: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var price: Double
    var imageURL: String?
    var sfSymbol: String
    var accentName: String
    var rating: Double?
    var reviewCount: Int?
    var isPrime: Bool = false
    var productURL: String?
    var tags: String = ""

    var resolvedURL: URL? {
        if let productURL, let url = URL(string: productURL) {
            return url
        }
        let q = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
        return URL(string: "https://www.amazon.com/s?k=\(q)")
    }
}

enum GoalKind: String, Codable, Hashable {
    case pokemonCard
    case amazon
    case custom
}

struct Goal: Identifiable, Codable, Hashable {
    var id: String
    var kind: GoalKind
    var title: String
    var price: Double
    var overridePrice: Double?
    var sourceLabel: String
    var imageURL: String?
    var sfSymbol: String?
    var setName: String?
    var cardNumber: String?
    var cardCondition: CardCondition?
    var cardPrices: ConditionPrices?
    var tcgplayerProductID: Int?
    var externalURL: String?

    func effectivePrice(defaultCondition: CardCondition) -> Double {
        if let overridePrice { return overridePrice }
        if kind == .pokemonCard, let cardPrices {
            let cond = cardCondition ?? defaultCondition
            if let p = cardPrices.price(for: cond) { return p }
        }
        return price
    }

    func effectiveCondition(defaultCondition: CardCondition) -> CardCondition {
        cardCondition ?? defaultCondition
    }

    func subtitle(defaultCondition: CardCondition) -> String {
        let p = MoneyFormat.dollars(effectivePrice(defaultCondition: defaultCondition))
        switch kind {
        case .pokemonCard:
            let cond = effectiveCondition(defaultCondition: defaultCondition).shortLabel
            let setPart = [setName, cardNumber.map { "#\($0)" }].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " ")
            return setPart.isEmpty ? "TCGplayer · \(cond) · \(p)" : "\(setPart) · \(cond) · \(p)"
        case .amazon:
            return "Amazon · \(p)"
        case .custom:
            return "\(sourceLabel) · \(p)"
        }
    }

    func lookupURL(defaultCondition: CardCondition) -> URL? {
        if let externalURL, let url = URL(string: externalURL) { return url }
        if kind == .pokemonCard {
            let cond = effectiveCondition(defaultCondition: defaultCondition)
            let condParam = cond.displayName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "Lightly%20Played"
            if let productID = tcgplayerProductID {
                return URL(string: "https://www.tcgplayer.com/product/\(productID)?Condition=\(condParam)&Language=English")
            }
            let q = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? title
            return URL(string: "https://www.tcgplayer.com/search/pokemon/product?q=\(q)")
        }
        let q = title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? title
        return URL(string: "https://www.amazon.com/s?k=\(q)")
    }

    static func from(card: PokemonCard, condition: CardCondition, fallbackPrice: Double? = nil) -> Goal {
        let resolvedPrice = card.prices.price(for: condition) ?? fallbackPrice ?? 1.0
        return Goal(
            id: "goal-\(card.id)",
            kind: .pokemonCard,
            title: card.name,
            price: resolvedPrice,
            overridePrice: card.prices.price(for: condition) == nil ? fallbackPrice : nil,
            sourceLabel: "TCGplayer",
            imageURL: card.highResImageURL.isEmpty ? card.imageURL : card.highResImageURL,
            sfSymbol: nil,
            setName: card.setName,
            cardNumber: card.cardNumber,
            cardCondition: condition,
            cardPrices: card.prices,
            tcgplayerProductID: card.tcgplayerProductID,
            externalURL: nil
        )
    }

    static func from(amazonItem: AmazonItem) -> Goal {
        Goal(
            id: "goal-\(amazonItem.id)",
            kind: .amazon,
            title: amazonItem.name,
            price: amazonItem.price,
            overridePrice: nil,
            sourceLabel: "Amazon",
            imageURL: amazonItem.imageURL,
            sfSymbol: amazonItem.sfSymbol,
            setName: nil,
            cardNumber: nil,
            cardCondition: nil,
            cardPrices: nil,
            tcgplayerProductID: nil,
            externalURL: amazonItem.productURL
        )
    }
}

// MARK: - Extras, Review Queue & Bank History

enum ExtraKind: String, Codable, CaseIterable, Identifiable, Hashable {
    case book
    case feast
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .book: return "Read a book"
        case .feast: return "Feast Academy"
        case .other: return "Something else"
        }
    }

    var sfSymbol: String {
        switch self {
        case .book: return "book.closed"
        case .feast: return "pencil.and.outline"
        case .other: return "sparkles"
        }
    }

    var defaultAmount: Double {
        switch self {
        case .book: return 1.0
        case .feast: return 1.0
        case .other: return 0.5
        }
    }

    var prompt: String {
        switch self {
        case .book: return "Which book?"
        case .feast: return "Which chapter?"
        case .other: return "What did you do?"
        }
    }
}

struct ExtraEntry: Identifiable, Codable, Hashable {
    var id: String
    var kind: ExtraKind
    var note: String
    var amount: Double
    var approved: Bool
}

struct BankTransaction: Identifiable, Codable, Hashable {
    var id: String
    var dateLabel: String
    var title: String
    var amount: Double // positive = deposit, negative = purchase deduction
}

enum ReviewItemKind: String, Codable, Hashable {
    case task
    case extra
}

struct ReviewItem: Identifiable, Codable, Hashable {
    var id: String
    var kidID: KidID
    var kind: ReviewItemKind
    var taskID: String?
    var extraID: String?
    var label: String
    var whenLabel: String
}

// MARK: - Kid & Household State

struct KidProfile: Identifiable, Codable, Hashable {
    var id: KidID
    var name: String
    var credit: Double
    var tasks: [AllowanceTask]
    var activeGoal: Goal?
    var upNext: [Goal]
    var extras: [ExtraEntry]
    var history: [BankTransaction]
}

struct HouseholdSettings: Codable, Hashable {
    var defaultCondition: CardCondition = .lightlyPlayed
    var payForMusic: Bool = true
    var showCreditOnLockScreen: Bool = false
    var isEveningMode: Bool = false
    var homeServerURL: String = "http://localhost:8000"
    var parentPasscode: String = "1234"
}

struct HouseholdState: Codable, Hashable {
    var gaia: KidProfile
    var luca: KidProfile
    var reviewQueue: [ReviewItem]
    var settings: HouseholdSettings

    subscript(kidID: KidID) -> KidProfile {
        get { kidID == .gaia ? gaia : luca }
        set {
            if kidID == .gaia { gaia = newValue } else { luca = newValue }
        }
    }
}

// MARK: - WidgetKit Snapshot (shared with AllowanceWidgets)

struct KidWidgetSummary: Codable, Hashable, Identifiable {
    var id: KidID
    var name: String
    var credit: Double
    var goalTitle: String?
    var goalProgress: Double // 0.0 ... 1.0
    var musicDone: Int
    var musicCap: Int
    var musicPending: Bool
}

struct HouseholdSnapshot: Codable, Hashable {
    var updatedAt: Date
    var waitingCount: Int
    var showCreditOnLockScreen: Bool
    var gaia: KidWidgetSummary
    var luca: KidWidgetSummary

    static let placeholder = HouseholdSnapshot(
        updatedAt: Date(),
        waitingCount: 4,
        showCreditOnLockScreen: false,
        gaia: KidWidgetSummary(id: .gaia, name: "Gaia", credit: 18.50, goalTitle: "Watercolor set", goalProgress: 0.74, musicDone: 3, musicCap: 7, musicPending: true),
        luca: KidWidgetSummary(id: .luca, name: "Luca", credit: 14.00, goalTitle: "Pikachu VMAX", goalProgress: 0.76, musicDone: 2, musicCap: 7, musicPending: false)
    )
}
