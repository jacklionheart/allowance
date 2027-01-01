import XCTest
@testable import Allowance

final class AllowanceTests: XCTestCase {
    func testWeeklyCapBlocksExtraLogging() {
        let store = AllowanceStore(state: AllowanceStore.seedState(), persistChanges: false)
        // Fold towels on Gaia is 3 of 3 already
        let logged = store.logTask(kidID: .gaia, taskID: "g3")
        XCTAssertFalse(logged)
    }

    func testApprovingTaskAddsToRunningBankCredit() {
        let store = AllowanceStore(state: AllowanceStore.seedState(), persistChanges: false)
        let before = store.state.gaia.credit
        // q1 is Gaia's Dishes ($0.50)
        store.approve(reviewID: "q1")
        XCTAssertEqual(store.state.gaia.credit, before + 0.50, accuracy: 0.001)
        XCTAssertEqual(store.state.gaia.history.first?.amount ?? 0, 0.50, accuracy: 0.001)
    }

    func testDeductPurchaseGuardsInsufficientCreditAndLogsHistory() {
        let store = AllowanceStore(state: AllowanceStore.seedState(), persistChanges: false)
        XCTAssertFalse(store.deductPurchase(kidID: .luca, itemTitle: "Too Expensive", amount: 99.00))
        XCTAssertTrue(store.deductPurchase(kidID: .luca, itemTitle: "LEGO mini set", amount: 6.50))
        XCTAssertEqual(store.state.luca.credit, 7.50, accuracy: 0.001)
        XCTAssertEqual(store.state.luca.history.first?.amount ?? 0, -6.50, accuracy: 0.001)
    }

    func testStartNewWeekResetsTaskDotsButKeepsBankCredit() {
        let store = AllowanceStore(state: AllowanceStore.seedState(), persistChanges: false)
        let gaiaCredit = store.state.gaia.credit
        let lucaCredit = store.state.luca.credit

        store.startNewWeek()

        XCTAssertEqual(store.state.gaia.credit, gaiaCredit, accuracy: 0.001)
        XCTAssertEqual(store.state.luca.credit, lucaCredit, accuracy: 0.001)
        XCTAssertTrue(store.state.gaia.tasks.allSatisfy { $0.completedCount == 0 })
        XCTAssertTrue(store.state.luca.tasks.allSatisfy { $0.completedCount == 0 })
        XCTAssertTrue(store.state.reviewQueue.isEmpty)
    }

    func testTCGdexDetailParsingAndLightlyPlayedPricing() throws {
        let json = """
        {
          "id": "sv05-104",
          "localId": "104",
          "name": "Gengar ex",
          "image": "https://assets.tcgdex.net/en/sv/sv05/104",
          "set": { "id": "sv05", "name": "Temporal Forces" },
          "pricing": {
            "tcgplayer": {
              "holofoil": {
                "productId": 542848,
                "lowPrice": 3.99,
                "midPrice": 7.34,
                "marketPrice": 6.73
              }
            }
          }
        }
        """.data(using: .utf8)!

        let card = try PokemonCardService.parseCardDetail(from: json)
        XCTAssertEqual(card.name, "Gengar ex")
        XCTAssertEqual(card.setName, "Temporal Forces")
        XCTAssertEqual(card.tcgplayerProductID, 542848)
        XCTAssertEqual(card.prices.nearMint ?? 0, 6.73, accuracy: 0.01)
        XCTAssertLessThan(card.prices.lightlyPlayed ?? 99, card.prices.nearMint ?? 0)
        XCTAssertTrue(card.tcgplayerURL(condition: .lightlyPlayed)?.absoluteString.contains("product/542848") ?? false)
    }

    func testAmazonURLSlugExtraction() {
        let title = AmazonSearchService.extractTitleFromURL("https://www.amazon.com/LEGO-Creator-Space-Rover-Building/dp/B0CWH3X24R")
        XCTAssertEqual(title, "Lego Creator Space Rover Building")
    }
}
