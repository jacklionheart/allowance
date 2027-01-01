import Foundation
import Observation

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let canUndo: Bool
}

@Observable
final class AllowanceStore {
    var state: HouseholdState
    var selectedKidID: KidID = .gaia
    var activeToast: ToastMessage?
    var amazonLiveConnected: Bool = false
    var amazonLiveProvider: String?

    private var undoAction: (() -> Void)?
    private var toastTask: Task<Void, Never>?
    private let persistChanges: Bool

    init(state: HouseholdState? = nil, persistChanges: Bool = true) {
        self.persistChanges = persistChanges
        if let state {
            self.state = state
        } else if let loaded = SnapshotStore.loadState() {
            self.state = loaded
        } else {
            self.state = Self.seedState()
            if persistChanges {
                SnapshotStore.saveState(self.state)
            }
        }
    }

    // MARK: - Computed Helpers

    var selectedKid: KidProfile { state[selectedKidID] }
    var waitingCount: Int { state.reviewQueue.count }

    func pendingCount(kidID: KidID, taskID: String) -> Int {
        state.reviewQueue.filter { $0.kidID == kidID && $0.taskID == taskID }.count
    }

    func effectiveTaskPrice(_ task: AllowanceTask) -> Double {
        if task.isMusic && !state.settings.payForMusic { return 0 }
        return task.price
    }

    func reviewAmount(for item: ReviewItem) -> Double {
        let kid = state[item.kidID]
        switch item.kind {
        case .task:
            guard let task = kid.tasks.first(where: { $0.id == item.taskID }) else { return 0 }
            return effectiveTaskPrice(task)
        case .extra:
            return kid.extras.first(where: { $0.id == item.extraID })?.amount ?? 0
        }
    }

    // MARK: - Kid Actions

    @discardableResult
    func logTask(kidID: KidID, taskID: String) -> Bool {
        let kid = state[kidID]
        guard let task = kid.tasks.first(where: { $0.id == taskID }) else { return false }
        let used = task.completedCount + pendingCount(kidID: kidID, taskID: taskID)
        if used >= task.weeklyCap {
            showToast("\(task.label): all done this week")
            return false
        }
        let item = ReviewItem(
            id: "q-\(UUID().uuidString.prefix(8))",
            kidID: kidID,
            kind: .task,
            taskID: taskID,
            extraID: nil,
            label: task.label,
            whenLabel: "Just now"
        )
        state.reviewQueue.append(item)
        save()
        showToast("Checked!", undo: { [weak self] in
            self?.state.reviewQueue.removeAll { $0.id == item.id }
            self?.save()
        })
        return true
    }

    func logExtra(kidID: KidID, kind: ExtraKind, note: String) {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = ExtraEntry(
            id: "x-\(UUID().uuidString.prefix(8))",
            kind: kind,
            note: trimmed,
            amount: kind.defaultAmount,
            approved: false
        )
        state[kidID].extras.insert(entry, at: 0)
        let label = trimmed.isEmpty ? kind.title : "\(kind.title) · \(trimmed)"
        let review = ReviewItem(
            id: "q-\(UUID().uuidString.prefix(8))",
            kidID: kidID,
            kind: .extra,
            taskID: nil,
            extraID: entry.id,
            label: label,
            whenLabel: "Just now"
        )
        state.reviewQueue.append(review)
        save()
        showToast("Checked!", undo: { [weak self] in
            self?.state[kidID].extras.removeAll { $0.id == entry.id }
            self?.state.reviewQueue.removeAll { $0.id == review.id }
            self?.save()
        })
    }

    func setGoal(_ goal: Goal, for kidID: KidID, makeActive: Bool) {
        var kid = state[kidID]
        if makeActive {
            if let previous = kid.activeGoal, previous.title != goal.title {
                kid.upNext.insert(previous, at: 0)
            }
            kid.upNext.removeAll { $0.title == goal.title }
            if kid.upNext.count > 4 { kid.upNext = Array(kid.upNext.prefix(4)) }
            kid.activeGoal = goal
            state[kidID] = kid
            save()
            showToast("\(goal.title) is your goal")
        } else {
            kid.upNext.removeAll { $0.title == goal.title }
            kid.upNext.append(goal)
            if kid.upNext.count > 4 { kid.upNext = Array(kid.upNext.suffix(4)) }
            state[kidID] = kid
            save()
            showToast("Saved for later")
        }
    }

    func promoteUpNext(at index: Int, for kidID: KidID) {
        var kid = state[kidID]
        guard kid.upNext.indices.contains(index) else { return }
        let chosen = kid.upNext.remove(at: index)
        if let prev = kid.activeGoal {
            kid.upNext.insert(prev, at: 0)
        }
        kid.activeGoal = chosen
        state[kidID] = kid
        save()
        showToast("\(chosen.title) is your goal")
    }

    func removeUpNext(at index: Int, for kidID: KidID) {
        var kid = state[kidID]
        guard kid.upNext.indices.contains(index) else { return }
        let removed = kid.upNext.remove(at: index)
        state[kidID] = kid
        save()
        showToast("Removed", undo: { [weak self] in
            self?.state[kidID].upNext.insert(removed, at: min(index, self?.state[kidID].upNext.count ?? 0))
            self?.save()
        })
    }

    // MARK: - Parent Actions

    func approve(reviewID: String, overrideAmount: Double? = nil, heardNote: String? = nil) {
        guard let idx = state.reviewQueue.firstIndex(where: { $0.id == reviewID }) else { return }
        let item = state.reviewQueue.remove(at: idx)
        var kid = state[item.kidID]
        var amount = 0.0
        var historyTitle = item.label

        switch item.kind {
        case .task:
            if let tIdx = kid.tasks.firstIndex(where: { $0.id == item.taskID }) {
                kid.tasks[tIdx].completedCount = min(kid.tasks[tIdx].weeklyCap, kid.tasks[tIdx].completedCount + 1)
                let task = kid.tasks[tIdx]
                if task.isMusic && !state.settings.payForMusic {
                    amount = 0
                    let note = heardNote?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                    historyTitle = note.isEmpty ? "Music heard" : "Music heard: “\(note)”"
                } else {
                    amount = task.price
                }
            }
        case .extra:
            if let eIdx = kid.extras.firstIndex(where: { $0.id == item.extraID }) {
                if let overrideAmount, overrideAmount >= 0 {
                    kid.extras[eIdx].amount = roundCents(overrideAmount)
                }
                kid.extras[eIdx].approved = true
                amount = kid.extras[eIdx].amount
                let entry = kid.extras[eIdx]
                if entry.kind == .book && !entry.note.isEmpty {
                    historyTitle = "Read “\(entry.note)”"
                }
            }
        }

        if amount > 0 {
            kid.credit = roundCents(kid.credit + amount)
            kid.history.insert(BankTransaction(id: "h-\(UUID().uuidString.prefix(8))", dateLabel: Self.todayLabel(), title: historyTitle, amount: amount), at: 0)
        }
        state[item.kidID] = kid
        save()
        if amount > 0 {
            showToast("\(kid.name): +\(MoneyFormat.dollars(amount)) added to the bank")
        } else {
            showToast("Marked heard for \(kid.name)")
        }
    }

    func sendBack(reviewID: String) {
        guard let idx = state.reviewQueue.firstIndex(where: { $0.id == reviewID }) else { return }
        let item = state.reviewQueue.remove(at: idx)
        if item.kind == .extra, let extraID = item.extraID {
            state[item.kidID].extras.removeAll { $0.id == extraID }
        }
        save()
        showToast("Sent back to \(state[item.kidID].name)")
    }

    func adjustTaskPrice(kidID: KidID, taskID: String, delta: Double) {
        guard let idx = state[kidID].tasks.firstIndex(where: { $0.id == taskID }) else { return }
        state[kidID].tasks[idx].price = max(0.25, roundCents(state[kidID].tasks[idx].price + delta))
        save()
    }

    func adjustTaskCap(kidID: KidID, taskID: String, delta: Int) {
        guard let idx = state[kidID].tasks.firstIndex(where: { $0.id == taskID }) else { return }
        state[kidID].tasks[idx].weeklyCap = max(1, min(14, state[kidID].tasks[idx].weeklyCap + delta))
        save()
    }

    func removeTask(kidID: KidID, taskID: String) {
        guard let idx = state[kidID].tasks.firstIndex(where: { $0.id == taskID }) else { return }
        let removed = state[kidID].tasks.remove(at: idx)
        state.reviewQueue.removeAll { $0.kidID == kidID && $0.taskID == taskID }
        save()
        showToast("\(removed.label) removed")
    }

    func addTask(name: String, price: Double, weeklyCap: Int, targetKids: [KidID]) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, price > 0, weeklyCap > 0 else { return }
        let icon = TaskIconKind.infer(from: trimmed)
        for kidID in targetKids {
            let newTask = AllowanceTask(
                id: "t-\(UUID().uuidString.prefix(8))",
                label: trimmed,
                icon: icon,
                price: roundCents(price),
                weeklyCap: min(14, weeklyCap),
                completedCount: 0,
                isMusic: false
            )
            if let musicIdx = state[kidID].tasks.firstIndex(where: { $0.isMusic }) {
                state[kidID].tasks.insert(newTask, at: musicIdx)
            } else {
                state[kidID].tasks.append(newTask)
            }
        }
        save()
        showToast("\(trimmed) added")
    }

    func setGoalOverridePrice(_ price: Double, for kidID: KidID) {
        guard price > 0 else { return }
        state[kidID].activeGoal?.overridePrice = roundCents(price)
        save()
        showToast("Goal price saved")
    }

    @discardableResult
    func deductPurchase(kidID: KidID, itemTitle: String, amount: Double, promoteNextGoal: Bool = false) -> Bool {
        let trimmed = itemTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let rounded = roundCents(amount)
        guard !trimmed.isEmpty, rounded > 0 else { return false }
        guard rounded <= state[kidID].credit + 0.0001 else { return false }

        var kid = state[kidID]
        kid.credit = max(0, roundCents(kid.credit - rounded))
        kid.history.insert(BankTransaction(id: "h-\(UUID().uuidString.prefix(8))", dateLabel: Self.todayLabel(), title: trimmed, amount: -rounded), at: 0)
        if promoteNextGoal {
            kid.activeGoal = kid.upNext.isEmpty ? nil : kid.upNext.removeFirst()
        }
        state[kidID] = kid
        save()
        showToast("\(trimmed) bought · -\(MoneyFormat.dollars(rounded))")
        return true
    }

    func addCredit(kidID: KidID, reason: String, amount: Double) {
        let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        let rounded = roundCents(amount)
        guard !trimmed.isEmpty, rounded > 0 else { return }
        var kid = state[kidID]
        kid.credit = roundCents(kid.credit + rounded)
        kid.history.insert(BankTransaction(id: "h-\(UUID().uuidString.prefix(8))", dateLabel: Self.todayLabel(), title: trimmed, amount: rounded), at: 0)
        state[kidID] = kid
        save()
        showToast("+\(MoneyFormat.dollars(rounded)) added to \(kid.name)'s bank")
    }

    func startNewWeek() {
        for kidID in KidID.allCases {
            for idx in state[kidID].tasks.indices {
                state[kidID].tasks[idx].completedCount = 0
            }
            state[kidID].extras.removeAll()
        }
        state.reviewQueue.removeAll()
        save()
        showToast("New week! Tasks are fresh. Every bank stays.")
    }

    func updateSettings(_ mutate: (inout HouseholdSettings) -> Void) {
        mutate(&state.settings)
        save()
    }

    func triggerUndo() {
        undoAction?()
        undoAction = nil
        activeToast = nil
    }

    // MARK: - Persistence & Toast

    private func save() {
        guard persistChanges else { return }
        SnapshotStore.saveState(state)
    }

    private func roundCents(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    private static func todayLabel() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: Date())
    }

    private func showToast(_ text: String, undo: (() -> Void)? = nil) {
        toastTask?.cancel()
        undoAction = undo
        activeToast = ToastMessage(text: text, canUndo: undo != nil)
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            if !Task.isCancelled {
                activeToast = nil
                undoAction = nil
            }
        }
    }

    // MARK: - Seed Data

    static func seedState() -> HouseholdState {
        let pikachu = StarterPokemonCards.all[0]
        let charizard = StarterPokemonCards.all[1]
        let mew = StarterPokemonCards.all[2]
        let watercolor = StarterAmazonItems.all[1]
        let markers = StarterAmazonItems.all[7]
        let rover = StarterAmazonItems.all[0]

        let gaia = KidProfile(
            id: .gaia,
            name: "Gaia",
            credit: 18.50,
            tasks: [
                AllowanceTask(id: "g1", label: "Dishes", icon: .dishes, price: 0.50, weeklyCap: 5, completedCount: 3),
                AllowanceTask(id: "g2", label: "Make bed", icon: .bed, price: 0.25, weeklyCap: 7, completedCount: 4),
                AllowanceTask(id: "g3", label: "Fold towels", icon: .towel, price: 0.50, weeklyCap: 3, completedCount: 3),
                AllowanceTask(id: "g4", label: "Music", icon: .music, price: 0.50, weeklyCap: 7, completedCount: 3, isMusic: true)
            ],
            activeGoal: Goal.from(amazonItem: watercolor),
            upNext: [Goal.from(amazonItem: markers), Goal.from(card: mew, condition: .lightlyPlayed)],
            extras: [
                ExtraEntry(id: "x1", kind: .book, note: "Charlotte's Web", amount: 1.0, approved: true)
            ],
            history: [
                BankTransaction(id: "h1", dateLabel: "Dec 30", title: "Read “Charlotte's Web”", amount: 1.00),
                BankTransaction(id: "h2", dateLabel: "Dec 30", title: "Dishes", amount: 0.50),
                BankTransaction(id: "h3", dateLabel: "Dec 29", title: "Fold towels", amount: 0.50),
                BankTransaction(id: "h4", dateLabel: "Dec 28", title: "Sketchbook", amount: -6.50),
                BankTransaction(id: "h5", dateLabel: "Dec 26", title: "Birthday money from Grandma", amount: 10.00)
            ]
        )

        let luca = KidProfile(
            id: .luca,
            name: "Luca",
            credit: 14.00,
            tasks: [
                AllowanceTask(id: "l1", label: "Dishes", icon: .dishes, price: 0.50, weeklyCap: 5, completedCount: 2),
                AllowanceTask(id: "l2", label: "Toys", icon: .toys, price: 0.25, weeklyCap: 7, completedCount: 4),
                AllowanceTask(id: "l3", label: "Set table", icon: .table, price: 0.50, weeklyCap: 5, completedCount: 1),
                AllowanceTask(id: "l4", label: "Feed cat", icon: .cat, price: 0.25, weeklyCap: 7, completedCount: 7),
                AllowanceTask(id: "l5", label: "Music", icon: .music, price: 0.50, weeklyCap: 7, completedCount: 2, isMusic: true)
            ],
            activeGoal: Goal.from(card: pikachu, condition: .lightlyPlayed),
            upNext: [Goal.from(card: charizard, condition: .lightlyPlayed), Goal.from(amazonItem: rover)],
            extras: [
                ExtraEntry(id: "x2", kind: .feast, note: "Chapter 4", amount: 1.0, approved: false)
            ],
            history: [
                BankTransaction(id: "h6", dateLabel: "Dec 30", title: "Feed cat", amount: 0.25),
                BankTransaction(id: "h7", dateLabel: "Dec 29", title: "Set table", amount: 0.50),
                BankTransaction(id: "h8", dateLabel: "Dec 27", title: "Comic book", amount: -4.50),
                BankTransaction(id: "h9", dateLabel: "Dec 26", title: "Birthday money from Grandma", amount: 10.00)
            ]
        )

        let queue = [
            ReviewItem(id: "q1", kidID: .gaia, kind: .task, taskID: "g1", extraID: nil, label: "Dishes", whenLabel: "Today, 8:05"),
            ReviewItem(id: "q2", kidID: .gaia, kind: .task, taskID: "g4", extraID: nil, label: "Music", whenLabel: "Today, 4:30"),
            ReviewItem(id: "q3", kidID: .luca, kind: .task, taskID: "l2", extraID: nil, label: "Toys", whenLabel: "Today, 9:12"),
            ReviewItem(id: "q4", kidID: .luca, kind: .extra, taskID: nil, extraID: "x2", label: "Feast Academy · Chapter 4", whenLabel: "Yesterday")
        ]

        return HouseholdState(gaia: gaia, luca: luca, reviewQueue: queue, settings: HouseholdSettings())
    }
}
