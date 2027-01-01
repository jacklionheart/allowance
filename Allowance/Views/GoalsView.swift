import SwiftUI

enum GoalsSubTab: String, CaseIterable, Identifiable {
    case pokemon
    case amazon
    case upNext

    var id: String { rawValue }
}

struct GoalsView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette

    @State private var subTab: GoalsSubTab = .pokemon

    // Pokémon search (live TCGdex)
    @State private var pokemonQuery = ""
    @State private var pokemonResults: [PokemonCard] = StarterPokemonCards.all
    @State private var pokemonTotal = StarterPokemonCards.all.count
    @State private var pokemonHasMore = false
    @State private var pokemonLoading = false
    @State private var pokemonOffline = false
    @State private var pokemonSearchTask: Task<Void, Never>?

    // Amazon search (live via server.py or local shelf)
    @State private var amazonQuery = ""
    @State private var amazonResults: [AmazonItem] = StarterAmazonItems.all
    @State private var amazonLoading = false
    @State private var amazonLiveResults = false
    @State private var amazonSearchTask: Task<Void, Never>?

    // Sheets
    @State private var selectedCard: PokemonCard?
    @State private var selectedAmazonItem: AmazonItem?
    @State private var showCustomCardSheet = false
    @State private var showAmazonLinkSheet = false

    // Write-my-own form
    @State private var ownTitle = ""
    @State private var ownPriceText = ""

    private let pokemonService = PokemonCardService()
    private let amazonService = AmazonSearchService()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            subTabBar

            switch subTab {
            case .pokemon:
                pokemonSection
            case .amazon:
                amazonSection
            case .upNext:
                upNextSection
            }
        }
        .sheet(item: $selectedCard) { card in
            PokemonCardDetailSheet(card: card)
                .environment(\.palette, palette)
        }
        .sheet(item: $selectedAmazonItem) { item in
            AmazonItemDetailSheet(item: item)
                .environment(\.palette, palette)
        }
        .sheet(isPresented: $showCustomCardSheet) {
            CustomLinkGoalSheet(sourceLabel: "TCGplayer", placeholder: "tcgplayer.com/product/… or card name")
                .environment(\.palette, palette)
        }
        .sheet(isPresented: $showAmazonLinkSheet) {
            CustomLinkGoalSheet(sourceLabel: "Amazon", placeholder: "amazon.com/dp/… or toy name")
                .environment(\.palette, palette)
        }
        .task {
            let cfg = await amazonService.fetchServerConfig(baseURL: store.state.settings.homeServerURL)
            store.amazonLiveConnected = cfg.amazonLive
            store.amazonLiveProvider = cfg.provider
            #if DEBUG
            let args = ProcessInfo.processInfo.arguments
            if let idx = args.firstIndex(of: "--pokemon-query"), idx + 1 < args.count {
                pokemonQuery = args[idx + 1]
                schedulePokemonSearch(pokemonQuery, immediate: true)
            }
            #endif
        }
    }

    // MARK: - Sub-Tab Bar

    private var subTabBar: some View {
        let upCount = store.selectedKid.upNext.count
        return HStack(spacing: 10) {
            subTabPill(.pokemon, title: "Pokémon cards", icon: "star")
            subTabPill(.amazon, title: "Amazon", icon: "bag")
            subTabPill(.upNext, title: "Up next", icon: "clock", badge: upCount > 0 ? upCount : nil)
            Spacer()
        }
    }

    private func subTabPill(_ tab: GoalsSubTab, title: String, icon: String, badge: Int? = nil) -> some View {
        let on = subTab == tab
        return Button {
            subTab = tab
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                Text(title)
                    .font(AllowanceFont.ui(15, weight: .semibold))
                if let badge {
                    Text("\(badge)")
                        .font(AllowanceFont.money(13))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(on ? Color.white.opacity(0.2) : palette.moneyWash, in: Capsule())
                        .foregroundStyle(on ? palette.canvasWhite : palette.moneyInk)
                }
            }
            .foregroundStyle(on ? palette.canvasWhite : palette.inkStrong)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(on ? palette.inkStrong : palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(on ? Color.clear : palette.canvasLine, lineWidth: 1))
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    // MARK: - Pokémon Cards (Complete Live TCGdex Search — No Type Filters)

    private var pokemonSection: some View {
        let cond = store.state.settings.defaultCondition
        return VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(palette.inkSoft)
                    TextField("Search any Pokémon card (e.g. Gengar EX)", text: $pokemonQuery)
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .onChange(of: pokemonQuery) { _, newValue in
                            schedulePokemonSearch(newValue)
                        }
                        .onSubmit {
                            schedulePokemonSearch(pokemonQuery, immediate: true)
                        }
                    if !pokemonQuery.isEmpty {
                        Button {
                            pokemonQuery = ""
                            pokemonResults = StarterPokemonCards.all
                            pokemonTotal = StarterPokemonCards.all.count
                            pokemonHasMore = false
                            pokemonOffline = false
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(palette.inkSoft)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))

                Button {
                    showCustomCardSheet = true
                } label: {
                    Label("Custom link", systemImage: "link")
                        .font(AllowanceFont.ui(14, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                }
                .buttonStyle(SoftPressButtonStyle())
            }

            // Condition selector (LP default)
            HStack(spacing: 8) {
                ForEach(CardCondition.allCases) { condition in
                    let isOn = cond == condition
                    Button {
                        store.updateSettings { $0.defaultCondition = condition }
                    } label: {
                        Text(condition.shortLabel)
                            .font(AllowanceFont.ui(14, weight: .bold))
                            .foregroundStyle(isOn ? palette.onFill : palette.inkStrong)
                            .padding(.horizontal, 14)
                            .frame(height: 36)
                            .background(isOn ? palette.choresFill : palette.canvasDesk, in: Capsule())
                            .overlay(Capsule().stroke(isOn ? Color.clear : palette.canvasLine, lineWidth: 1))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
                Text("TCGplayer · \(cond.displayName)")
                    .font(AllowanceFont.ui(14, weight: .medium))
                    .foregroundStyle(palette.inkSoft)
                Spacer()
                if !pokemonQuery.trimmingCharacters(in: .whitespaces).isEmpty && !pokemonLoading && !pokemonOffline {
                    Text("\(pokemonTotal) \(pokemonTotal == 1 ? "card" : "cards")")
                        .font(AllowanceFont.money(13))
                        .foregroundStyle(palette.inkSoft)
                }
            }

            if pokemonLoading && pokemonResults.isEmpty {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Searching all Pokémon cards for “\(pokemonQuery)”…")
                        .font(AllowanceFont.ui(15, weight: .semibold))
                        .foregroundStyle(palette.inkSoft)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
            } else {
                if pokemonOffline {
                    HStack {
                        Text("Couldn't reach TCGdex right now. Showing saved cards.")
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                        Spacer()
                        Button("Retry") {
                            schedulePokemonSearch(pokemonQuery, immediate: true)
                        }
                        .font(AllowanceFont.ui(14, weight: .bold))
                        .foregroundStyle(palette.skyInk)
                    }
                    .padding(14)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                }

                if pokemonResults.isEmpty {
                    Text("No Pokémon cards matched “\(pokemonQuery)”. Try a shorter name or paste a TCGplayer link.")
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 36)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 144, maximum: 185), spacing: 14)], spacing: 14) {
                        ForEach(pokemonResults) { card in
                            pokemonCardTile(card, condition: cond)
                        }
                    }

                    if pokemonHasMore {
                        HStack {
                            Spacer()
                            Button {
                                loadMorePokemon()
                            } label: {
                                HStack(spacing: 8) {
                                    if pokemonLoading { ProgressView().controlSize(.small) }
                                    Text("Load more (\(max(0, pokemonTotal - pokemonResults.count)) more)")
                                        .font(AllowanceFont.ui(15, weight: .semibold))
                                }
                                .foregroundStyle(palette.inkStrong)
                                .padding(.horizontal, 20)
                                .frame(height: 46)
                                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                            }
                            .buttonStyle(SoftPressButtonStyle())
                            Spacer()
                        }
                        .padding(.top, 6)
                    }
                }
            }
        }
    }

    private func pokemonCardTile(_ card: PokemonCard, condition: CardCondition) -> some View {
        let isActive = store.selectedKid.activeGoal?.title == card.name && store.selectedKid.activeGoal?.kind == .pokemonCard
        return Button {
            selectedCard = card
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                AsyncImage(url: URL(string: card.imageURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    default:
                        ZStack {
                            palette.choresWash
                            Image(systemName: "sparkles.rectangle.stack")
                                .font(.system(size: 28))
                                .foregroundStyle(palette.choresInk)
                        }
                    }
                }
                .aspectRatio(63 / 88, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(card.name)
                    .font(AllowanceFont.ui(15, weight: .bold))
                    .foregroundStyle(palette.inkStrong)
                    .lineLimit(1)

                if !card.setName.isEmpty {
                    Text("\(card.setName)\(card.cardNumber.isEmpty ? "" : " · #\(card.cardNumber)")")
                        .font(AllowanceFont.ui(12, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                        .lineLimit(1)
                }

                if let price = card.prices.price(for: condition) {
                    Text(MoneyFormat.dollars(price))
                        .font(AllowanceFont.money(18))
                        .foregroundStyle(palette.inkStrong)
                } else {
                    Text("See TCGplayer")
                        .font(AllowanceFont.ui(13, weight: .semibold))
                        .foregroundStyle(palette.inkSoft)
                }
            }
            .padding(10)
            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isActive ? palette.kidFill(store.selectedKidID) : palette.canvasLine, lineWidth: isActive ? 2 : 1)
            )
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private func schedulePokemonSearch(_ query: String, immediate: Bool = false) {
        pokemonSearchTask?.cancel()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            pokemonResults = StarterPokemonCards.all
            pokemonTotal = StarterPokemonCards.all.count
            pokemonHasMore = false
            pokemonLoading = false
            pokemonOffline = false
            return
        }
        pokemonSearchTask = Task {
            if !immediate {
                try? await Task.sleep(for: .milliseconds(300))
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                pokemonLoading = true
                pokemonOffline = false
                pokemonResults = []
            }
            do {
                let page = try await pokemonService.search(query: trimmed, limit: 16, offset: 0)
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    pokemonResults = page.cards
                    pokemonTotal = page.totalMatches
                    pokemonHasMore = page.hasMore
                    pokemonLoading = false
                }
            } catch {
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    pokemonOffline = true
                    pokemonLoading = false
                    pokemonResults = StarterPokemonCards.all.filter { $0.name.localizedCaseInsensitiveContains(trimmed) }
                    pokemonHasMore = false
                }
            }
        }
    }

    private func loadMorePokemon() {
        let trimmed = pokemonQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !pokemonLoading else { return }
        pokemonLoading = true
        Task {
            if let page = try? await pokemonService.search(query: trimmed, limit: 16, offset: pokemonResults.count) {
                await MainActor.run {
                    pokemonResults.append(contentsOf: page.cards)
                    pokemonTotal = page.totalMatches
                    pokemonHasMore = page.hasMore
                    pokemonLoading = false
                }
            } else {
                await MainActor.run { pokemonLoading = false }
            }
        }
    }

    // MARK: - Amazon Search

    private var amazonSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(palette.inkSoft)
                    TextField("Search Amazon (e.g. LEGO, art set, board game)…", text: $amazonQuery)
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .autocorrectionDisabled()
                        .onChange(of: amazonQuery) { _, newValue in
                            scheduleAmazonSearch(newValue)
                        }
                        .onSubmit {
                            scheduleAmazonSearch(amazonQuery, immediate: true)
                        }
                    if !amazonQuery.isEmpty {
                        Button {
                            amazonQuery = ""
                            amazonResults = StarterAmazonItems.all
                            amazonLiveResults = false
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(palette.inkSoft)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))

                Button {
                    showAmazonLinkSheet = true
                } label: {
                    Label("Paste link", systemImage: "link")
                        .font(AllowanceFont.ui(14, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                }
                .buttonStyle(SoftPressButtonStyle())
            }

            if amazonLoading {
                HStack(spacing: 12) {
                    ProgressView()
                    Text("Searching Amazon for “\(amazonQuery)”…")
                        .font(AllowanceFont.ui(15, weight: .semibold))
                        .foregroundStyle(palette.inkSoft)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
            } else {
                if amazonLiveResults {
                    Text("Live Amazon.com results for “\(amazonQuery)”")
                        .font(AllowanceFont.ui(13, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                }

                if amazonResults.isEmpty {
                    Text("No matches in the quick shelf for “\(amazonQuery)”.")
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 28)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 168, maximum: 220), spacing: 14)], spacing: 14) {
                        ForEach(amazonResults) { item in
                            amazonTile(item)
                        }
                    }
                }

                if !store.amazonLiveConnected && (!amazonQuery.isEmpty || amazonResults.isEmpty) {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(amazonQuery.isEmpty ? "Connect live Amazon.com search" : "Search Amazon.com for “\(amazonQuery)”")
                                .font(AllowanceFont.ui(15, weight: .bold))
                                .foregroundStyle(palette.inkStrong)
                            Text("Set your home server URL in Parent view → Settings, or open Amazon and paste any product link.")
                                .font(AllowanceFont.ui(13, weight: .medium))
                                .foregroundStyle(palette.inkSoft)
                        }
                        Spacer()
                        if let url = URL(string: "https://www.amazon.com/s?k=\(amazonQuery.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "toys")") {
                            Link(destination: url) {
                                Label("Open Amazon", systemImage: "arrow.up.right.square")
                                    .font(AllowanceFont.ui(14, weight: .bold))
                                    .foregroundStyle(palette.canvasWhite)
                                    .padding(.horizontal, 14)
                                    .frame(height: 44)
                                    .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(16)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private func amazonTile(_ item: AmazonItem) -> some View {
        let isActive = store.selectedKid.activeGoal?.title == item.name
        return Button {
            selectedAmazonItem = item
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(item.imageURL != nil ? Color.white : palette.wash(named: item.accentName))
                    if let urlString = item.imageURL, let url = URL(string: urlString) {
                        AsyncImage(url: url) { phase in
                            if case .success(let img) = phase {
                                img.resizable().scaledToFit().padding(8)
                            } else {
                                Image(systemName: item.sfSymbol)
                                    .font(.system(size: 32, weight: .medium))
                                    .foregroundStyle(palette.ink(named: item.accentName))
                            }
                        }
                    } else {
                        Image(systemName: item.sfSymbol)
                            .font(.system(size: 34, weight: .medium))
                            .foregroundStyle(palette.ink(named: item.accentName))
                    }
                }
                .aspectRatio(4 / 3, contentMode: .fit)

                Text(item.name)
                    .font(AllowanceFont.ui(15, weight: .bold))
                    .foregroundStyle(palette.inkStrong)
                    .lineLimit(2)

                if let rating = item.rating {
                    Text(String(format: "%.1f ★%@", rating, item.isPrime ? " · Prime" : ""))
                        .font(AllowanceFont.money(12))
                        .foregroundStyle(palette.inkSoft)
                }

                Text(MoneyFormat.dollars(item.price))
                    .font(AllowanceFont.money(18))
                    .foregroundStyle(palette.inkStrong)
            }
            .padding(12)
            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isActive ? palette.kidFill(store.selectedKidID) : palette.canvasLine, lineWidth: isActive ? 2 : 1)
            )
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private func scheduleAmazonSearch(_ query: String, immediate: Bool = false) {
        amazonSearchTask?.cancel()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            amazonResults = StarterAmazonItems.all
            amazonLiveResults = false
            amazonLoading = false
            return
        }
        if !store.amazonLiveConnected {
            amazonResults = AmazonSearchService.filterLocalShelf(query: trimmed)
            amazonLiveResults = false
            return
        }
        amazonSearchTask = Task {
            if !immediate {
                try? await Task.sleep(for: .milliseconds(350))
            }
            guard !Task.isCancelled else { return }
            await MainActor.run { amazonLoading = true }
            if let (live, items) = try? await amazonService.search(query: trimmed, baseURL: store.state.settings.homeServerURL) {
                guard !Task.isCancelled else { return }
                await MainActor.run {
                    amazonLiveResults = live
                    amazonResults = items
                    amazonLoading = false
                }
            } else {
                await MainActor.run {
                    amazonLiveResults = false
                    amazonResults = AmazonSearchService.filterLocalShelf(query: trimmed)
                    amazonLoading = false
                }
            }
        }
    }

    // MARK: - Up Next Wishlist & Write My Own

    private var upNextSection: some View {
        let kid = store.selectedKid
        return VStack(alignment: .leading, spacing: 16) {
            if kid.upNext.isEmpty {
                Text("Nothing saved yet.")
                    .font(AllowanceFont.ui(16, weight: .medium))
                    .foregroundStyle(palette.inkSoft)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 24)
            } else {
                VStack(spacing: 10) {
                    ForEach(Array(kid.upNext.enumerated()), id: \.element.id) { idx, goal in
                        HStack(spacing: 14) {
                            GoalThumbnailView(goal: goal, size: CGSize(width: 44, height: 60))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(goal.title)
                                    .font(AllowanceFont.ui(16, weight: .bold))
                                    .foregroundStyle(palette.inkStrong)
                                Text(goal.subtitle(defaultCondition: store.state.settings.defaultCondition))
                                    .font(AllowanceFont.money(13))
                                    .foregroundStyle(palette.inkSoft)
                            }
                            Spacer()
                            Button {
                                store.promoteUpNext(at: idx, for: kid.id)
                            } label: {
                                Label("Make active", systemImage: "checkmark")
                                    .font(AllowanceFont.ui(14, weight: .bold))
                                    .foregroundStyle(palette.doneInk)
                                    .padding(.horizontal, 14)
                                    .frame(height: 44)
                                    .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(SoftPressButtonStyle())

                            Button {
                                store.removeUpNext(at: idx, for: kid.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(palette.inkSoft)
                                    .frame(width: 44, height: 44)
                            }
                        }
                        .padding(14)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }

            // Write my own
            VStack(alignment: .leading, spacing: 12) {
                Text("Write my own")
                    .font(AllowanceFont.display(22, weight: .medium))
                    .foregroundStyle(palette.inkStrong)

                HStack(spacing: 12) {
                    TextField("What is it? (e.g. Ice cream)", text: $ownTitle)
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))

                    TextField("$6.00", text: $ownPriceText)
                        .font(AllowanceFont.money(16))
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 14)
                        .frame(width: 110, height: 48)
                        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))

                    Button("Make my goal") { addOwnGoal(active: true) }
                        .font(AllowanceFont.ui(15, weight: .bold))
                        .foregroundStyle(palette.canvasWhite)
                        .padding(.horizontal, 16)
                        .frame(height: 48)
                        .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                        .buttonStyle(SoftPressButtonStyle())

                    Button("Save") { addOwnGoal(active: false) }
                        .font(AllowanceFont.ui(15, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                        .padding(.horizontal, 16)
                        .frame(height: 48)
                        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                        .buttonStyle(SoftPressButtonStyle())
                }
            }
            .padding(20)
            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 16))
        }
    }

    private func addOwnGoal(active: Bool) {
        let title = ownTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let price = Double(ownPriceText.filter { $0.isNumber || $0 == "." }) ?? 0
        guard !title.isEmpty, price > 0 else { return }
        let goal = Goal(
            id: "own-\(UUID().uuidString.prefix(8))",
            kind: .custom,
            title: title,
            price: price,
            overridePrice: nil,
            sourceLabel: "My own",
            imageURL: nil,
            sfSymbol: "star",
            setName: nil,
            cardNumber: nil,
            cardCondition: nil,
            cardPrices: nil,
            tcgplayerProductID: nil,
            externalURL: nil
        )
        store.setGoal(goal, for: store.selectedKidID, makeActive: active)
        ownTitle = ""
        ownPriceText = ""
    }
}

// MARK: - Pokémon Card Detail Sheet

private struct PokemonCardDetailSheet: View {
    let card: PokemonCard
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    @State private var condition: CardCondition = .lightlyPlayed
    @State private var manualPriceText = ""

    var body: some View {
        let kid = store.selectedKid
        let resolvedPrice = card.prices.price(for: condition) ?? Double(manualPriceText.filter { $0.isNumber || $0 == "." })

        VStack(alignment: .leading, spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name)
                        .font(AllowanceFont.display(28, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Text("\(card.setName)\(card.cardNumber.isEmpty ? "" : " · #\(card.cardNumber)")")
                        .font(AllowanceFont.ui(14, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(palette.inkSoft)
                        .frame(width: 44, height: 44)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            HStack(alignment: .top, spacing: 24) {
                AsyncImage(url: URL(string: card.highResImageURL.isEmpty ? card.imageURL : card.highResImageURL)) { phase in
                    if case .success(let img) = phase {
                        img.resizable().aspectRatio(contentMode: .fill)
                    } else {
                        ZStack {
                            palette.choresWash
                            ProgressView()
                        }
                    }
                }
                .frame(width: 190, height: 264)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        ForEach(CardCondition.allCases) { c in
                            let on = condition == c
                            Button {
                                condition = c
                            } label: {
                                Text(c.shortLabel)
                                    .font(AllowanceFont.ui(14, weight: .bold))
                                    .foregroundStyle(on ? palette.onFill : palette.inkStrong)
                                    .padding(.horizontal, 14)
                                    .frame(height: 36)
                                    .background(on ? palette.choresFill : palette.canvasDesk, in: Capsule())
                            }
                            .buttonStyle(SoftPressButtonStyle())
                        }
                        Text(condition.displayName)
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                    }

                    if let price = resolvedPrice, price > 0 {
                        Text(MoneyFormat.dollars(price))
                            .font(AllowanceFont.money(48))
                            .foregroundStyle(palette.inkStrong)

                        if kid.credit >= price {
                            Label("You have enough!", systemImage: "checkmark.circle.fill")
                                .font(AllowanceFont.ui(15, weight: .bold))
                                .foregroundStyle(palette.doneInk)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 10))
                        } else {
                            Text("\(MoneyFormat.dollars(price - kid.credit)) to go")
                                .font(AllowanceFont.money(16))
                                .foregroundStyle(palette.moneyInk)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(palette.moneyWash, in: RoundedRectangle(cornerRadius: 10))
                        }
                    } else {
                        Text("Price not listed yet. Enter a price:")
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                        TextField("$5.00", text: $manualPriceText)
                            .font(AllowanceFont.money(18))
                            .keyboardType(.decimalPad)
                            .padding(.horizontal, 12)
                            .frame(width: 140, height: 48)
                            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))
                    }

                    if let url = card.tcgplayerURL(condition: condition) {
                        Link(destination: url) {
                            Label("Look on TCGplayer", systemImage: "arrow.up.right.square")
                                .font(AllowanceFont.ui(15, weight: .semibold))
                                .foregroundStyle(palette.skyInk)
                        }
                    }

                    Spacer(minLength: 4)

                    HStack(spacing: 12) {
                        Button {
                            let g = Goal.from(card: card, condition: condition, fallbackPrice: resolvedPrice)
                            store.setGoal(g, for: kid.id, makeActive: true)
                            dismiss()
                        } label: {
                            Label("Make my goal", systemImage: "star")
                                .font(AllowanceFont.ui(15, weight: .bold))
                                .foregroundStyle(palette.canvasWhite)
                                .padding(.horizontal, 18)
                                .frame(height: 50)
                                .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(SoftPressButtonStyle())
                        .disabled((resolvedPrice ?? 0) <= 0)

                        Button {
                            let g = Goal.from(card: card, condition: condition, fallbackPrice: resolvedPrice)
                            store.setGoal(g, for: kid.id, makeActive: false)
                            dismiss()
                        } label: {
                            Label("Save for later", systemImage: "plus")
                                .font(AllowanceFont.ui(15, weight: .semibold))
                                .foregroundStyle(palette.inkStrong)
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                        }
                        .buttonStyle(SoftPressButtonStyle())
                        .disabled((resolvedPrice ?? 0) <= 0)
                    }
                }
            }
        }
        .padding(28)
        .background(palette.canvasWhite)
        .onAppear {
            condition = store.state.settings.defaultCondition
        }
    }
}

// MARK: - Amazon Item Detail Sheet

private struct AmazonItemDetailSheet: View {
    let item: AmazonItem
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let kid = store.selectedKid
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.name)
                        .font(AllowanceFont.display(26, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Text("Amazon\(item.rating.map { String(format: " · %.1f ★", $0) } ?? "")")
                        .font(AllowanceFont.ui(14, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                }
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .frame(width: 44, height: 44)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            HStack(alignment: .top, spacing: 24) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(item.imageURL != nil ? Color.white : palette.wash(named: item.accentName))
                    if let urlString = item.imageURL, let url = URL(string: urlString) {
                        AsyncImage(url: url) { phase in
                            if case .success(let img) = phase {
                                img.resizable().scaledToFit().padding(12)
                            } else {
                                ProgressView()
                            }
                        }
                    } else {
                        Image(systemName: item.sfSymbol)
                            .font(.system(size: 56, weight: .medium))
                            .foregroundStyle(palette.ink(named: item.accentName))
                    }
                }
                .frame(width: 190, height: 190)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.canvasLine, lineWidth: 1))

                VStack(alignment: .leading, spacing: 14) {
                    Text(MoneyFormat.dollars(item.price))
                        .font(AllowanceFont.money(48))
                        .foregroundStyle(palette.inkStrong)

                    if kid.credit >= item.price {
                        Label("You have enough!", systemImage: "checkmark.circle.fill")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.doneInk)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 10))
                    } else {
                        Text("\(MoneyFormat.dollars(item.price - kid.credit)) to go")
                            .font(AllowanceFont.money(16))
                            .foregroundStyle(palette.moneyInk)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(palette.moneyWash, in: RoundedRectangle(cornerRadius: 10))
                    }

                    if let url = item.resolvedURL {
                        Link(destination: url) {
                            Label("Look on Amazon", systemImage: "arrow.up.right.square")
                                .font(AllowanceFont.ui(15, weight: .semibold))
                                .foregroundStyle(palette.skyInk)
                        }
                    }

                    HStack(spacing: 12) {
                        Button {
                            store.setGoal(Goal.from(amazonItem: item), for: kid.id, makeActive: true)
                            dismiss()
                        } label: {
                            Label("Make my goal", systemImage: "star")
                                .font(AllowanceFont.ui(15, weight: .bold))
                                .foregroundStyle(palette.canvasWhite)
                                .padding(.horizontal, 18)
                                .frame(height: 50)
                                .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(SoftPressButtonStyle())

                        Button {
                            store.setGoal(Goal.from(amazonItem: item), for: kid.id, makeActive: false)
                            dismiss()
                        } label: {
                            Label("Save for later", systemImage: "plus")
                                .font(AllowanceFont.ui(15, weight: .semibold))
                                .foregroundStyle(palette.inkStrong)
                                .padding(.horizontal, 16)
                                .frame(height: 50)
                                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                        }
                        .buttonStyle(SoftPressButtonStyle())
                    }
                }
            }
        }
        .padding(28)
        .background(palette.canvasWhite)
    }
}

// MARK: - Custom Link Sheet (TCGplayer or Amazon)

private struct CustomLinkGoalSheet: View {
    let sourceLabel: String
    let placeholder: String
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    @State private var inputText = ""
    @State private var priceText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Add from \(sourceLabel)")
                    .font(AllowanceFont.display(26, weight: .semibold))
                    .foregroundStyle(palette.inkStrong)
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .frame(width: 44, height: 44)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            Text("Paste a link or type the name and price.")
                .font(AllowanceFont.ui(15, weight: .medium))
                .foregroundStyle(palette.inkSoft)

            TextField(placeholder, text: $inputText)
                .font(AllowanceFont.ui(16, weight: .medium))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

            TextField("Price (e.g. 14.99)", text: $priceText)
                .font(AllowanceFont.money(18))
                .keyboardType(.decimalPad)
                .padding(.horizontal, 14)
                .frame(height: 50)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

            HStack(spacing: 12) {
                Button("Make my goal") { save(active: true) }
                    .font(AllowanceFont.ui(15, weight: .bold))
                    .foregroundStyle(palette.canvasWhite)
                    .padding(.horizontal, 18)
                    .frame(height: 50)
                    .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))

                Button("Save for later") { save(active: false) }
                    .font(AllowanceFont.ui(15, weight: .semibold))
                    .foregroundStyle(palette.inkStrong)
                    .padding(.horizontal, 16)
                    .frame(height: 50)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
            }
            Spacer()
        }
        .padding(28)
        .background(palette.canvasWhite)
    }

    private func save(active: Bool) {
        let raw = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        let price = Double(priceText.filter { $0.isNumber || $0 == "." }) ?? 0
        guard !raw.isEmpty, price > 0 else { return }
        let isLink = raw.contains(".com") || raw.contains(".net") || raw.hasPrefix("http")
        let title = isLink ? (AmazonSearchService.extractTitleFromURL(raw) ?? "\(sourceLabel) item") : raw
        let goal = Goal(
            id: "link-\(UUID().uuidString.prefix(8))",
            kind: .custom,
            title: title,
            price: price,
            overridePrice: nil,
            sourceLabel: sourceLabel,
            imageURL: nil,
            sfSymbol: sourceLabel == "Amazon" ? "bag" : "sparkles.rectangle.stack",
            setName: nil,
            cardNumber: nil,
            cardCondition: nil,
            cardPrices: nil,
            tcgplayerProductID: nil,
            externalURL: isLink ? (raw.hasPrefix("http") ? raw : "https://\(raw)") : nil
        )
        store.setGoal(goal, for: store.selectedKidID, makeActive: active)
        dismiss()
    }
}
