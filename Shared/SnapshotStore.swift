import Foundation
import WidgetKit

enum SnapshotStore {
    static let appGroupID = "group.studio.loopflow.allowance"
    private static let stateFileName = "household_state.json"
    private static let snapshotFileName = "widget_snapshot.json"

    private static var containerURL: URL {
        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID) {
            return groupURL
        }
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static func loadState() -> HouseholdState? {
        let url = containerURL.appendingPathComponent(stateFileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(HouseholdState.self, from: data)
    }

    static func saveState(_ state: HouseholdState) {
        let url = containerURL.appendingPathComponent(stateFileName)
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
        saveSnapshot(makeSnapshot(from: state))
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func loadSnapshot() -> HouseholdSnapshot {
        let url = containerURL.appendingPathComponent(snapshotFileName)
        if let data = try? Data(contentsOf: url),
           let snapshot = try? JSONDecoder().decode(HouseholdSnapshot.self, from: data) {
            return snapshot
        }
        return .placeholder
    }

    static func saveSnapshot(_ snapshot: HouseholdSnapshot) {
        let url = containerURL.appendingPathComponent(snapshotFileName)
        if let data = try? JSONEncoder().encode(snapshot) {
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        }
    }

    static func makeSnapshot(from state: HouseholdState) -> HouseholdSnapshot {
        func summary(for kid: KidProfile) -> KidWidgetSummary {
            let goalPrice = kid.activeGoal?.effectivePrice(defaultCondition: state.settings.defaultCondition) ?? 0
            let progress = goalPrice > 0 ? min(1.0, max(0.0, kid.credit / goalPrice)) : 0
            let music = kid.tasks.first(where: { $0.isMusic })
            let musicPending = music.map { m in
                state.reviewQueue.contains { $0.kidID == kid.id && $0.taskID == m.id }
            } ?? false
            return KidWidgetSummary(
                id: kid.id,
                name: kid.name,
                credit: kid.credit,
                goalTitle: kid.activeGoal?.title,
                goalProgress: progress,
                musicDone: music?.completedCount ?? 0,
                musicCap: music?.weeklyCap ?? 7,
                musicPending: musicPending
            )
        }
        return HouseholdSnapshot(
            updatedAt: Date(),
            waitingCount: state.reviewQueue.count,
            showCreditOnLockScreen: state.settings.showCreditOnLockScreen,
            gaia: summary(for: state.gaia),
            luca: summary(for: state.luca)
        )
    }
}
