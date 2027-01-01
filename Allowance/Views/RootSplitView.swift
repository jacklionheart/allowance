import SwiftUI

enum BookTab: String, CaseIterable, Identifiable {
    case jobs
    case goals
    case extras
    case history

    var id: String { rawValue }

    var title: String {
        switch self {
        case .jobs: return "Jobs"
        case .goals: return "Goals"
        case .extras: return "Extras"
        case .history: return "History"
        }
    }

    func dotColor(_ p: AllowancePalette) -> Color {
        switch self {
        case .jobs: return p.choresFill
        case .goals: return p.moneyFill
        case .extras: return p.extraFill
        case .history: return p.skyFill
        }
    }
}

struct RootSplitView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selectedTab: BookTab = .jobs
    @State private var showParentView = false
    @State private var showLockPreview = false
    @State private var inspectActiveGoal: Goal?

    var body: some View {
        ZStack(alignment: .bottom) {
            palette.canvasDesk.ignoresSafeArea()

            Group {
                if horizontalSizeClass == .regular {
                    HStack(spacing: 20) {
                        leftRail
                            .frame(width: 264)
                        rightStage
                    }
                    .padding(20)
                } else {
                    VStack(spacing: 14) {
                        compactTopBar
                        rightStage
                    }
                    .padding(14)
                }
            }

            if let toast = store.activeToast {
                toastBar(toast)
                    .padding(.bottom, 24)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.2), value: store.activeToast)
        .fullScreenCover(isPresented: $showParentView) {
            ParentView()
                .environment(\.palette, palette)
        }
        .fullScreenCover(isPresented: $showLockPreview) {
            LockScreenPreviewView()
                .environment(\.palette, palette)
        }
        .sheet(item: $inspectActiveGoal) { goal in
            ActiveGoalDetailSheet(goal: goal) {
                inspectActiveGoal = nil
                selectedTab = .goals
            }
            .environment(\.palette, palette)
        }
        .onAppear {
            #if DEBUG
            let args = ProcessInfo.processInfo.arguments
            if let idx = args.firstIndex(of: "--kid"), idx + 1 < args.count,
               let kid = KidID(rawValue: args[idx + 1]) {
                store.selectedKidID = kid
            }
            if let idx = args.firstIndex(of: "--tab"), idx + 1 < args.count,
               let tab = BookTab(rawValue: args[idx + 1]) {
                selectedTab = tab
            }
            if args.contains("--parent") {
                showParentView = true
            }
            if args.contains("--lockscreen") {
                showLockPreview = true
            }
            #endif
        }
    }

    // MARK: - Left Rail (iPad Landscape / Regular)

    private var leftRail: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(palette.moneyWash)
                        .frame(width: 34, height: 34)
                    Image(systemName: "dollarsign.circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(palette.moneyInk)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("Allowance")
                        .font(AllowanceFont.display(18, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Text("Heart Family")
                        .font(AllowanceFont.ui(13, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 4)

            VStack(spacing: 12) {
                kidCoverButton(.gaia)
                kidCoverButton(.luca)
            }

            Spacer(minLength: 16)

            VStack(spacing: 8) {
                Button {
                    showParentView = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "person.2")
                            .font(.system(size: 15, weight: .medium))
                        Text("Parent view")
                            .font(AllowanceFont.ui(14, weight: .semibold))
                        Spacer()
                        if store.waitingCount > 0 {
                            Text("\(store.waitingCount)")
                                .font(AllowanceFont.money(13))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(palette.waitingWash, in: Capsule())
                                .foregroundStyle(palette.waitingInk)
                        }
                    }
                    .foregroundStyle(palette.inkStrong)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                }
                .buttonStyle(SoftPressButtonStyle())

                HStack(spacing: 8) {
                    Button {
                        showLockPreview = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "ipad")
                                .font(.system(size: 14, weight: .medium))
                            Text("Lock Screen")
                                .font(AllowanceFont.ui(13, weight: .semibold))
                        }
                        .foregroundStyle(palette.inkSoft)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(palette.canvasWhite.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())

                    Button {
                        store.updateSettings { $0.isEveningMode.toggle() }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: store.state.settings.isEveningMode ? "sun.max" : "moon")
                                .font(.system(size: 14, weight: .medium))
                            Text(store.state.settings.isEveningMode ? "Day" : "Evening")
                                .font(AllowanceFont.ui(13, weight: .semibold))
                        }
                        .foregroundStyle(palette.inkSoft)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(palette.canvasWhite.opacity(0.75), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
        }
    }

    private func kidCoverButton(_ kidID: KidID) -> some View {
        let kid = store.state[kidID]
        let isSelected = store.selectedKidID == kidID
        return Button {
            store.selectedKidID = kidID
            selectedTab = .jobs
        } label: {
            HStack(spacing: 14) {
                KidEmblemView(kidID: kidID, size: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text(kid.name)
                        .font(AllowanceFont.display(26, weight: .semibold))
                        .foregroundStyle(palette.kidInk(kidID))
                    Text(MoneyFormat.dollars(kid.credit))
                        .font(AllowanceFont.money(22))
                        .foregroundStyle(palette.inkStrong)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(isSelected ? palette.canvasWhite : palette.kidWash(kidID))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? palette.kidFill(kidID) : Color.clear, lineWidth: 2)
            )
            .shadow(color: isSelected ? palette.shadowColor : .clear, radius: 10, y: 4)
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private var compactTopBar: some View {
        HStack(spacing: 10) {
            ForEach(KidID.allCases) { kidID in
                let kid = store.state[kidID]
                let selected = store.selectedKidID == kidID
                Button {
                    store.selectedKidID = kidID
                    selectedTab = .jobs
                } label: {
                    HStack(spacing: 8) {
                        KidEmblemView(kidID: kidID, size: 32)
                        Text(kid.name)
                            .font(AllowanceFont.display(20, weight: .semibold))
                    }
                    .foregroundStyle(selected ? palette.kidInk(kidID) : palette.inkSoft)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(selected ? palette.kidWash(kidID) : palette.canvasWhite, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(SoftPressButtonStyle())
            }
            Spacer()
            Button { showLockPreview = true } label: {
                Image(systemName: "ipad")
                    .frame(width: 44, height: 44)
                    .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
            }
            Button { showParentView = true } label: {
                Image(systemName: "person.2")
                    .frame(width: 44, height: 44)
                    .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    // MARK: - Right Stage (Open Allowance Book)

    private var rightStage: some View {
        VStack(spacing: 0) {
            kidGoalHeader
            tabStrip
            Divider().overlay(palette.canvasLine)

            ScrollView {
                Group {
                    switch selectedTab {
                    case .jobs:
                        JobsView()
                    case .goals:
                        GoalsView()
                    case .extras:
                        ExtrasView()
                    case .history:
                        HistoryView()
                    }
                }
                .padding(24)
            }
        }
        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(palette.canvasLine, lineWidth: 1))
        .shadow(color: palette.shadowColor, radius: 14, y: 4)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var kidGoalHeader: some View {
        let kid = store.selectedKid
        return HStack(alignment: .center, spacing: 20) {
            HStack(spacing: 16) {
                KidEmblemView(kidID: kid.id, size: 68)
                VStack(alignment: .leading, spacing: 4) {
                    Text(kid.name)
                        .font(AllowanceFont.display(42, weight: .semibold))
                        .foregroundStyle(palette.kidInk(kid.id))
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(palette.choresFill)
                                .frame(width: 28, height: 28)
                            Image(systemName: "dollarsign")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(palette.onFill)
                        }
                        Text(MoneyFormat.dollars(kid.credit))
                            .font(AllowanceFont.money(46))
                            .foregroundStyle(palette.inkStrong)
                    }
                }
            }

            Spacer(minLength: 12)

            activeGoalCard(for: kid)
                .frame(maxWidth: 390)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 22)
        .background(palette.kidWash(kid.id))
    }

    @ViewBuilder
    private func activeGoalCard(for kid: KidProfile) -> some View {
        if let goal = kid.activeGoal {
            let price = goal.effectivePrice(defaultCondition: store.state.settings.defaultCondition)
            let ratio = price > 0 ? min(1.0, max(0.0, kid.credit / price)) : 0
            let filledSegments = Int((ratio * 10).rounded())

            Button {
                inspectActiveGoal = goal
            } label: {
                HStack(spacing: 14) {
                    GoalThumbnailView(goal: goal, size: CGSize(width: 62, height: 86))

                    VStack(alignment: .leading, spacing: 6) {
                        Text(goal.title)
                            .font(AllowanceFont.display(20, weight: .semibold))
                            .foregroundStyle(palette.inkStrong)
                            .lineLimit(1)

                        Text(goal.subtitle(defaultCondition: store.state.settings.defaultCondition))
                            .font(AllowanceFont.ui(13, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                            .lineLimit(1)

                        Text("\(MoneyFormat.dollars(min(kid.credit, price))) of \(MoneyFormat.dollars(price))")
                            .font(AllowanceFont.money(14))
                            .foregroundStyle(palette.inkStrong)

                        HStack(spacing: 3) {
                            ForEach(0..<10, id: \.self) { idx in
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(idx < filledSegments ? palette.kidFill(kid.id) : palette.canvasLine)
                                    .frame(height: 10)
                            }
                        }

                        HStack {
                            if kid.credit >= price {
                                Label("Ready to buy", systemImage: "checkmark.circle.fill")
                                    .font(AllowanceFont.ui(12, weight: .bold))
                                    .foregroundStyle(palette.doneInk)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(palette.doneWash, in: Capsule())
                            } else {
                                Text("\(Int(ratio * 100))%")
                                    .font(AllowanceFont.money(13))
                                    .foregroundStyle(palette.inkSoft)
                            }
                            Spacer()
                            Button {
                                selectedTab = .goals
                            } label: {
                                Text("Pick goal")
                                    .font(AllowanceFont.ui(13, weight: .semibold))
                                    .foregroundStyle(palette.inkStrong)
                                    .padding(.horizontal, 12)
                                    .frame(height: 32)
                                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))
                            }
                            .buttonStyle(SoftPressButtonStyle())
                        }
                    }
                }
                .padding(14)
                .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: palette.shadowColor, radius: 10, y: 3)
            }
            .buttonStyle(.plain)
        } else {
            Button {
                selectedTab = .goals
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(palette.canvasDesk)
                            .frame(width: 56, height: 56)
                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(palette.inkSoft)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pick a goal")
                            .font(AllowanceFont.display(20, weight: .semibold))
                            .foregroundStyle(palette.inkStrong)
                        Text("Pokémon cards, Amazon, or your own")
                            .font(AllowanceFont.ui(13, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                    }
                    Spacer()
                }
                .padding(16)
                .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 16))
                .shadow(color: palette.shadowColor, radius: 10, y: 3)
            }
            .buttonStyle(SoftPressButtonStyle())
        }
    }

    private var tabStrip: some View {
        HStack(spacing: 8) {
            ForEach(BookTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    selectedTab = tab
                } label: {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(tab.dotColor(palette))
                            .frame(width: 8, height: 8)
                        Text(tab.title)
                            .font(AllowanceFont.ui(15, weight: isSelected ? .bold : .semibold))
                            .foregroundStyle(isSelected ? palette.inkStrong : palette.inkSoft)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isSelected ? palette.canvasDesk : Color.clear)
                    )
                }
                .buttonStyle(SoftPressButtonStyle())
            }
            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
    }

    private func toastBar(_ toast: ToastMessage) -> some View {
        HStack(spacing: 14) {
            Text(toast.text)
                .font(AllowanceFont.ui(16, weight: .semibold))
                .foregroundStyle(palette.canvasWhite)
            if toast.canUndo {
                Button("Undo") {
                    store.triggerUndo()
                }
                .font(AllowanceFont.ui(15, weight: .bold))
                .foregroundStyle(palette.canvasWhite)
                .padding(.horizontal, 14)
                .frame(height: 38)
                .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, toast.canUndo ? 10 : 20)
        .padding(.vertical, 10)
        .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.18), radius: 14, y: 6)
    }
}

// MARK: - Shared Goal Thumbnail

struct GoalThumbnailView: View {
    let goal: Goal
    let size: CGSize
    @Environment(\.palette) private var palette

    var body: some View {
        Group {
            if let imageURL = goal.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img):
                        img
                            .resizable()
                            .aspectRatio(contentMode: goal.kind == .pokemonCard ? .fill : .fit)
                            .frame(width: size.width, height: size.height)
                            .background(Color.white)
                    default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))
    }

    private var placeholder: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(goal.kind == .pokemonCard ? palette.choresWash : palette.moneyWash)
            Image(systemName: goal.sfSymbol ?? (goal.kind == .pokemonCard ? "sparkles.rectangle.stack" : "gift"))
                .font(.system(size: min(size.width, size.height) * 0.42, weight: .medium))
                .foregroundStyle(goal.kind == .pokemonCard ? palette.choresInk : palette.moneyInk)
        }
    }
}

// MARK: - Active Goal Detail Sheet

private struct ActiveGoalDetailSheet: View {
    let goal: Goal
    let onPickDifferent: () -> Void
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let kid = store.selectedKid
        let price = goal.effectivePrice(defaultCondition: store.state.settings.defaultCondition)
        let remaining = max(0, price - kid.credit)

        VStack(alignment: .leading, spacing: 20) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(AllowanceFont.display(28, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Text(goal.subtitle(defaultCondition: store.state.settings.defaultCondition))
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
                GoalThumbnailView(goal: goal, size: CGSize(width: 170, height: 236))

                VStack(alignment: .leading, spacing: 14) {
                    Text(MoneyFormat.dollars(price))
                        .font(AllowanceFont.money(48))
                        .foregroundStyle(palette.inkStrong)

                    if remaining <= 0.001 {
                        Label("You have enough!", systemImage: "checkmark.circle.fill")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.doneInk)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 10))
                    } else {
                        Text("\(MoneyFormat.dollars(remaining)) to go")
                            .font(AllowanceFont.money(16))
                            .foregroundStyle(palette.moneyInk)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(palette.moneyWash, in: RoundedRectangle(cornerRadius: 10))
                    }

                    if let url = goal.lookupURL(defaultCondition: store.state.settings.defaultCondition) {
                        Link(destination: url) {
                            Label(goal.kind == .pokemonCard ? "Look on TCGplayer" : "Look on Amazon", systemImage: "arrow.up.right.square")
                                .font(AllowanceFont.ui(15, weight: .semibold))
                                .foregroundStyle(palette.skyInk)
                        }
                    }

                    Spacer(minLength: 8)

                    Button {
                        onPickDifferent()
                    } label: {
                        Text("Pick a different goal")
                            .font(AllowanceFont.ui(16, weight: .bold))
                            .foregroundStyle(palette.canvasWhite)
                            .padding(.horizontal, 20)
                            .frame(height: 52)
                            .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
        }
        .padding(28)
        .background(palette.canvasWhite)
    }
}
