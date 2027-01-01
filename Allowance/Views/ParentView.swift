import SwiftUI

enum ParentTab: String, CaseIterable, Identifiable {
    case review
    case tasksAndGoals
    case bank
    case settings

    var id: String { rawValue }
    var title: String {
        switch self {
        case .review: return "Review"
        case .tasksAndGoals: return "Tasks & goals"
        case .bank: return "Bank"
        case .settings: return "Settings"
        }
    }
}

struct ParentView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @Environment(\.dismiss) private var dismiss

    @State private var unlocked = false
    @State private var enteredCode = ""
    @State private var wrongCode = false
    @State private var tab: ParentTab = .review

    // Review inputs
    @State private var extraAmounts: [String: String] = [:]
    @State private var heardNotes: [String: String] = [:]

    // Add task form
    @State private var newTaskName = ""
    @State private var newTaskPrice = "0.50"
    @State private var newTaskCap = "3"
    @State private var newTaskTarget = "both"

    // Goal price override inputs
    @State private var goalPrices: [KidID: String] = [:]

    // Bank form
    @State private var bankIsDeduct = true
    @State private var bankKid: KidID = .luca
    @State private var bankNote = ""
    @State private var bankAmountText = ""
    @State private var buyingGoalKid: KidID?
    @State private var buyGoalAmountText = ""

    // Server URL input
    @State private var serverURLInput = ""
    private let amazonService = AmazonSearchService()

    var body: some View {
        ZStack {
            palette.canvasDesk.ignoresSafeArea()
            if !unlocked {
                passcodeScreen
            } else {
                parentDashboard
            }
        }
        .onAppear {
            serverURLInput = store.state.settings.homeServerURL
            #if DEBUG
            let args = ProcessInfo.processInfo.arguments
            if args.contains("--parent-unlock") {
                unlocked = true
            }
            if let idx = args.firstIndex(of: "--parent-tab"), idx + 1 < args.count,
               let requested = ParentTab(rawValue: args[idx + 1]) {
                tab = requested
            }
            #endif
        }
        .sheet(item: $buyingGoalKid) { kidID in
            buyGoalSheet(for: kidID)
        }
    }

    // MARK: - Passcode Gate

    private var passcodeScreen: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Label("Back to kids", systemImage: "xmark")
                        .font(AllowanceFont.ui(15, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                        .padding(.horizontal, 16)
                        .frame(height: 44)
                        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(24)

            Spacer()

            VStack(spacing: 18) {
                Image(systemName: "lock")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(palette.inkSoft)
                Text("Parent view")
                    .font(AllowanceFont.display(34, weight: .semibold))
                    .foregroundStyle(palette.inkStrong)
                Text(wrongCode ? "Not quite. Try again (passcode 1234)." : "Enter the family passcode")
                    .font(AllowanceFont.ui(15, weight: .medium))
                    .foregroundStyle(wrongCode ? palette.nudgeInk : palette.inkSoft)

                HStack(spacing: 16) {
                    ForEach(0..<4, id: \.self) { idx in
                        Circle()
                            .fill(idx < enteredCode.count ? palette.inkStrong : Color.clear)
                            .overlay(Circle().stroke(palette.inkSoft, lineWidth: 2))
                            .frame(width: 16, height: 16)
                    }
                }
                .padding(.vertical, 4)

                LazyVGrid(columns: Array(repeating: GridItem(.fixed(76), spacing: 12), count: 3), spacing: 12) {
                    ForEach(["1","2","3","4","5","6","7","8","9","","0","⌫"], id: \.self) { key in
                        if key.isEmpty {
                            Color.clear.frame(width: 76, height: 64)
                        } else {
                            Button {
                                handleKey(key)
                            } label: {
                                Text(key)
                                    .font(AllowanceFont.money(24))
                                    .foregroundStyle(palette.inkStrong)
                                    .frame(width: 76, height: 64)
                                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(SoftPressButtonStyle())
                        }
                    }
                }

                Button {
                    unlocked = true
                } label: {
                    Text("Quick unlock")
                        .font(AllowanceFont.ui(15, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                }
                .buttonStyle(SoftPressButtonStyle())
                .padding(.top, 6)
            }
            .padding(32)
            .frame(maxWidth: 360)
            .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 20))
            .shadow(color: palette.shadowColor, radius: 14, y: 4)

            Spacer()
        }
    }

    private func handleKey(_ key: String) {
        wrongCode = false
        if key == "⌫" {
            if !enteredCode.isEmpty { enteredCode.removeLast() }
            return
        }
        guard enteredCode.count < 4 else { return }
        enteredCode += key
        if enteredCode.count == 4 {
            if enteredCode == store.state.settings.parentPasscode {
                unlocked = true
                enteredCode = ""
            } else {
                wrongCode = true
                enteredCode = ""
            }
        }
    }

    // MARK: - Main Dashboard

    private var parentDashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    Text("Parent view")
                        .font(AllowanceFont.display(38, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Spacer()
                    Button {
                        unlocked = false
                        enteredCode = ""
                        dismiss()
                    } label: {
                        Label("Lock", systemImage: "lock")
                            .font(AllowanceFont.ui(15, weight: .semibold))
                            .foregroundStyle(palette.inkStrong)
                            .padding(.horizontal, 16)
                            .frame(height: 46)
                            .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.canvasLine, lineWidth: 1))
                    }
                    .buttonStyle(SoftPressButtonStyle())

                    Button {
                        dismiss()
                    } label: {
                        Text("Back to kids")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.canvasWhite)
                            .padding(.horizontal, 18)
                            .frame(height: 46)
                            .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }

                HStack(spacing: 10) {
                    ForEach(ParentTab.allCases) { item in
                        let on = tab == item
                        Button {
                            tab = item
                        } label: {
                            HStack(spacing: 8) {
                                Text(item.title)
                                    .font(AllowanceFont.ui(15, weight: .semibold))
                                if item == .review && store.waitingCount > 0 {
                                    Text("\(store.waitingCount)")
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
                            .background(on ? palette.inkStrong : palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(on ? Color.clear : palette.canvasLine, lineWidth: 1))
                        }
                        .buttonStyle(SoftPressButtonStyle())
                    }
                    Spacer()
                }

                switch tab {
                case .review:
                    reviewTab
                case .tasksAndGoals:
                    tasksAndGoalsTab
                case .bank:
                    bankTab
                case .settings:
                    settingsTab
                }
            }
            .padding(28)
            .frame(maxWidth: 1060)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Tab 1: Review

    private var reviewTab: some View {
        VStack(alignment: .leading, spacing: 18) {
            if store.state.reviewQueue.isEmpty {
                panel {
                    Text("All caught up. Nothing waiting.")
                        .font(AllowanceFont.ui(17, weight: .medium))
                        .foregroundStyle(palette.inkSoft)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 28)
                }
            } else {
                panel {
                    Text("Review")
                        .font(AllowanceFont.display(26, weight: .medium))
                        .foregroundStyle(palette.inkStrong)

                    ForEach(KidID.allCases) { kidID in
                        let items = store.state.reviewQueue.filter { $0.kidID == kidID }
                        if !items.isEmpty {
                            HStack(spacing: 10) {
                                KidEmblemView(kidID: kidID, size: 30)
                                Text("\(store.state[kidID].name) logged \(items.count) \(items.count == 1 ? "thing" : "things"). Look them over?")
                                    .font(AllowanceFont.ui(18, weight: .semibold))
                                    .foregroundStyle(palette.inkStrong)
                            }
                            .padding(.top, 8)

                            ForEach(items) { item in
                                reviewRow(item)
                            }
                        }
                    }
                }
            }
        }
    }

    private func reviewRow(_ item: ReviewItem) -> some View {
        let kid = store.state[item.kidID]
        let task = item.kind == .task ? kid.tasks.first(where: { $0.id == item.taskID }) : nil
        let isHeardMode = (task?.isMusic == true) && !store.state.settings.payForMusic
        let extra = item.kind == .extra ? kid.extras.first(where: { $0.id == item.extraID }) : nil
        let amount = store.reviewAmount(for: item)

        return HStack(spacing: 14) {
            Image(systemName: task?.icon.sfSymbol ?? extra?.kind.sfSymbol ?? "checkmark.circle")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(task?.isMusic == true ? palette.musicInk : item.kind == .extra ? palette.extraInk : palette.choresInk)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.label)
                    .font(AllowanceFont.ui(16, weight: .semibold))
                    .foregroundStyle(palette.inkStrong)
                Text(item.whenLabel + (task.map { " · \($0.completedCount + 1) of \($0.weeklyCap) this week" } ?? "") + (isHeardMode ? " · unpaid practice" : ""))
                    .font(AllowanceFont.money(13))
                    .foregroundStyle(palette.inkSoft)
            }

            Spacer()

            if isHeardMode {
                TextField("Optional note: sounds lovely", text: Binding(
                    get: { heardNotes[item.id] ?? "" },
                    set: { heardNotes[item.id] = $0 }
                ))
                .font(AllowanceFont.ui(14, weight: .medium))
                .padding(.horizontal, 12)
                .frame(width: 210, height: 44)
                .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.canvasLine, lineWidth: 1))
            } else if let extra {
                TextField("1.00", text: Binding(
                    get: { extraAmounts[item.id] ?? String(format: "%.2f", extra.amount) },
                    set: { extraAmounts[item.id] = $0 }
                ))
                .font(AllowanceFont.money(15))
                .keyboardType(.decimalPad)
                .padding(.horizontal, 10)
                .frame(width: 86, height: 44)
                .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.canvasLine, lineWidth: 1))
            } else {
                Text("+\(MoneyFormat.dollars(amount))")
                    .font(AllowanceFont.money(16))
                    .foregroundStyle(palette.doneInk)
            }

            Button {
                let parsed = extraAmounts[item.id].flatMap { Double($0.filter { $0.isNumber || $0 == "." }) }
                store.approve(reviewID: item.id, overrideAmount: parsed, heardNote: heardNotes[item.id])
            } label: {
                Label(isHeardMode ? "Heard" : "Approve", systemImage: "checkmark")
                    .font(AllowanceFont.ui(14, weight: .bold))
                    .foregroundStyle(palette.doneInk)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(SoftPressButtonStyle())

            Button {
                store.sendBack(reviewID: item.id)
            } label: {
                Text("Send back")
                    .font(AllowanceFont.ui(14, weight: .semibold))
                    .foregroundStyle(palette.nudgeInk)
                    .padding(.horizontal, 14)
                    .frame(height: 44)
                    .background(palette.nudgeWash, in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(SoftPressButtonStyle())
        }
        .padding(14)
        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Tab 2: Tasks & Goals

    private var tasksAndGoalsTab: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(KidID.allCases) { kidID in
                let kid = store.state[kidID]
                panel {
                    HStack(spacing: 12) {
                        KidEmblemView(kidID: kidID, size: 32)
                        Text(kid.name)
                            .font(AllowanceFont.display(26, weight: .semibold))
                            .foregroundStyle(palette.inkStrong)
                    }

                    ForEach(kid.tasks) { task in
                        HStack(spacing: 12) {
                            Image(systemName: task.icon.sfSymbol)
                                .foregroundStyle(task.isMusic ? palette.musicInk : palette.choresInk)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(task.label)
                                    .font(AllowanceFont.ui(16, weight: .semibold))
                                    .foregroundStyle(palette.inkStrong)
                                Text("\(task.completedCount) of \(task.weeklyCap) this week")
                                    .font(AllowanceFont.money(13))
                                    .foregroundStyle(palette.inkSoft)
                            }
                            Spacer()

                            stepperControl(label: MoneyFormat.short(task.price)) {
                                store.adjustTaskPrice(kidID: kidID, taskID: task.id, delta: -0.25)
                            } onPlus: {
                                store.adjustTaskPrice(kidID: kidID, taskID: task.id, delta: 0.25)
                            }

                            stepperControl(label: "\(task.weeklyCap)/wk") {
                                store.adjustTaskCap(kidID: kidID, taskID: task.id, delta: -1)
                            } onPlus: {
                                store.adjustTaskCap(kidID: kidID, taskID: task.id, delta: 1)
                            }

                            Button {
                                store.removeTask(kidID: kidID, taskID: task.id)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(palette.inkSoft)
                                    .frame(width: 44, height: 44)
                            }
                        }
                        .padding(12)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                    }

                    Text("Active goal")
                        .font(AllowanceFont.ui(17, weight: .bold))
                        .foregroundStyle(palette.inkStrong)
                        .padding(.top, 8)

                    if let goal = kid.activeGoal {
                        let price = goal.effectivePrice(defaultCondition: store.state.settings.defaultCondition)
                        HStack(spacing: 12) {
                            GoalThumbnailView(goal: goal, size: CGSize(width: 44, height: 60))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(goal.title)
                                    .font(AllowanceFont.ui(16, weight: .semibold))
                                Text("\(goal.subtitle(defaultCondition: store.state.settings.defaultCondition))")
                                    .font(AllowanceFont.money(13))
                                    .foregroundStyle(palette.inkSoft)
                            }
                            Spacer()
                            TextField(String(format: "%.2f", price), text: Binding(
                                get: { goalPrices[kidID] ?? String(format: "%.2f", price) },
                                set: { goalPrices[kidID] = $0 }
                            ))
                            .font(AllowanceFont.money(15))
                            .keyboardType(.decimalPad)
                            .padding(.horizontal, 10)
                            .frame(width: 96, height: 44)
                            .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(palette.canvasLine, lineWidth: 1))

                            Button("Save price") {
                                if let val = goalPrices[kidID].flatMap({ Double($0.filter { $0.isNumber || $0 == "." }) }) {
                                    store.setGoalOverridePrice(val, for: kidID)
                                }
                            }
                            .font(AllowanceFont.ui(14, weight: .semibold))
                            .foregroundStyle(palette.inkStrong)
                            .padding(.horizontal, 14)
                            .frame(height: 44)
                            .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))

                            if let url = goal.lookupURL(defaultCondition: store.state.settings.defaultCondition) {
                                Link(destination: url) {
                                    Label("Look up", systemImage: "arrow.up.right.square")
                                        .font(AllowanceFont.ui(14, weight: .semibold))
                                        .foregroundStyle(palette.skyInk)
                                }
                            }
                        }
                        .padding(12)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                    } else {
                        Text("No goal picked yet.")
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                    }
                }
            }

            // Add a task panel
            panel {
                Text("Add a task")
                    .font(AllowanceFont.display(26, weight: .medium))
                    .foregroundStyle(palette.inkStrong)

                HStack(spacing: 12) {
                    TextField("Task name (e.g. Water plants)", text: $newTaskName)
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

                    TextField("0.50", text: $newTaskPrice)
                        .font(AllowanceFont.money(16))
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 12)
                        .frame(width: 90, height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

                    TextField("3", text: $newTaskCap)
                        .font(AllowanceFont.money(16))
                        .keyboardType(.numberPad)
                        .padding(.horizontal, 12)
                        .frame(width: 72, height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

                    Picker("For", selection: $newTaskTarget) {
                        Text("Both").tag("both")
                        Text("Gaia").tag("gaia")
                        Text("Luca").tag("luca")
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 210)

                    Button {
                        let p = Double(newTaskPrice.filter { $0.isNumber || $0 == "." }) ?? 0.50
                        let c = Int(newTaskCap.filter(\.isNumber)) ?? 3
                        let targets: [KidID] = newTaskTarget == "both" ? [.gaia, .luca] : (newTaskTarget == "gaia" ? [.gaia] : [.luca])
                        store.addTask(name: newTaskName, price: p, weeklyCap: c, targetKids: targets)
                        newTaskName = ""
                    } label: {
                        Label("Add", systemImage: "plus")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.canvasWhite)
                            .padding(.horizontal, 18)
                            .frame(height: 48)
                            .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
        }
    }

    private func stepperControl(label: String, onMinus: @escaping () -> Void, onPlus: @escaping () -> Void) -> some View {
        HStack(spacing: 4) {
            Button(action: onMinus) {
                Text("−")
                    .font(AllowanceFont.ui(18, weight: .bold))
                    .frame(width: 38, height: 38)
            }
            Text(label)
                .font(AllowanceFont.money(14))
                .frame(minWidth: 56)
            Button(action: onPlus) {
                Text("+")
                    .font(AllowanceFont.ui(18, weight: .bold))
                    .frame(width: 38, height: 38)
            }
        }
        .foregroundStyle(palette.inkStrong)
        .padding(.horizontal, 4)
        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(palette.canvasLine, lineWidth: 1))
    }

    // MARK: - Tab 3: Bank (Family Bank Credit + Deduct Purchases)

    private var bankTab: some View {
        let parsedAmt = Double(bankAmountText.filter { $0.isNumber || $0 == "." }) ?? 0
        let insufficient = bankIsDeduct && parsedAmt > store.state[bankKid].credit + 0.0001

        return VStack(alignment: .leading, spacing: 18) {
            panel {
                Text("Bank")
                    .font(AllowanceFont.display(26, weight: .medium))
                    .foregroundStyle(palette.inkStrong)

                HStack(spacing: 16) {
                    ForEach(KidID.allCases) { kidID in
                        let kid = store.state[kidID]
                        let goal = kid.activeGoal
                        let gPrice = goal?.effectivePrice(defaultCondition: store.state.settings.defaultCondition) ?? 0
                        let canBuy = goal != nil && kid.credit >= gPrice

                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                KidEmblemView(kidID: kidID, size: 30)
                                Text("\(kid.name)'s credit")
                                    .font(AllowanceFont.ui(16, weight: .bold))
                                    .foregroundStyle(palette.kidInk(kidID))
                            }
                            Text(MoneyFormat.dollars(kid.credit))
                                .font(AllowanceFont.money(38))
                                .foregroundStyle(palette.inkStrong)
                            if let goal {
                                Text("\(goal.title) · \(MoneyFormat.dollars(min(kid.credit, gPrice))) of \(MoneyFormat.dollars(gPrice))")
                                    .font(AllowanceFont.money(13))
                                    .foregroundStyle(palette.inkSoft)
                                HStack(spacing: 10) {
                                    if canBuy {
                                        Button {
                                            buyGoalAmountText = String(format: "%.2f", gPrice)
                                            buyingGoalKid = kidID
                                        } label: {
                                            Label("Buy goal & deduct", systemImage: "bag")
                                                .font(AllowanceFont.ui(14, weight: .bold))
                                                .foregroundStyle(palette.canvasWhite)
                                                .padding(.horizontal, 14)
                                                .frame(height: 44)
                                                .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                                        }
                                        .buttonStyle(SoftPressButtonStyle())
                                    } else {
                                        Button {
                                            bankIsDeduct = true
                                            bankKid = kidID
                                            bankNote = goal.title
                                            bankAmountText = String(format: "%.2f", gPrice)
                                        } label: {
                                            Text("Fill deduct form")
                                                .font(AllowanceFont.ui(14, weight: .semibold))
                                                .foregroundStyle(palette.inkStrong)
                                                .padding(.horizontal, 14)
                                                .frame(height: 44)
                                                .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 12))
                                        }
                                        .buttonStyle(SoftPressButtonStyle())
                                        Text("\(MoneyFormat.dollars(max(0, gPrice - kid.credit))) to go")
                                            .font(AllowanceFont.money(13))
                                            .foregroundStyle(palette.inkSoft)
                                    }
                                }
                            }
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(palette.kidWash(kidID), in: RoundedRectangle(cornerRadius: 16))
                    }
                }
            }

            // Deduct purchase / Add credit
            panel {
                Picker("Mode", selection: $bankIsDeduct) {
                    Text("Deduct purchase").tag(true)
                    Text("Add credit").tag(false)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 320)

                HStack(spacing: 12) {
                    Picker("Kid", selection: $bankKid) {
                        Text("Gaia").tag(KidID.gaia)
                        Text("Luca").tag(KidID.luca)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)

                    TextField(bankIsDeduct ? "What was bought (e.g. LEGO mini set)" : "What for (e.g. Birthday money)", text: $bankNote)
                        .font(AllowanceFont.ui(16, weight: .medium))
                        .padding(.horizontal, 12)
                        .frame(height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

                    TextField("$0.00", text: $bankAmountText)
                        .font(AllowanceFont.money(16))
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 12)
                        .frame(width: 110, height: 48)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))

                    Button {
                        if bankIsDeduct {
                            if store.deductPurchase(kidID: bankKid, itemTitle: bankNote, amount: parsedAmt) {
                                bankNote = ""
                                bankAmountText = ""
                            }
                        } else {
                            store.addCredit(kidID: bankKid, reason: bankNote, amount: parsedAmt)
                            bankNote = ""
                            bankAmountText = ""
                        }
                    } label: {
                        Text(bankIsDeduct ? "Deduct" : "Add credit")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.canvasWhite)
                            .padding(.horizontal, 18)
                            .frame(height: 48)
                            .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                    .disabled(insufficient || parsedAmt <= 0 || bankNote.trimmingCharacters(in: .whitespaces).isEmpty)
                }

                if insufficient {
                    Label("\(store.state[bankKid].name) has \(MoneyFormat.dollars(store.state[bankKid].credit)) in credit right now.", systemImage: "clock")
                        .font(AllowanceFont.ui(14, weight: .semibold))
                        .foregroundStyle(palette.nudgeInk)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(palette.nudgeWash, in: RoundedRectangle(cornerRadius: 10))
                }
            }

            // Combined Bank history
            panel {
                Text("Bank history")
                    .font(AllowanceFont.display(26, weight: .medium))
                    .foregroundStyle(palette.inkStrong)

                let allEntries: [(KidID, BankTransaction)] =
                    store.state.gaia.history.map { (.gaia, $0) } +
                    store.state.luca.history.map { (.luca, $0) }

                ForEach(allEntries, id: \.1.id) { kidID, tx in
                    HStack(spacing: 12) {
                        KidEmblemView(kidID: kidID, size: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(tx.amount < 0 ? "-" : "+")\(MoneyFormat.dollars(abs(tx.amount))) · \(tx.title)")
                                .font(AllowanceFont.money(15))
                                .foregroundStyle(palette.inkStrong)
                            Text("\(store.state[kidID].name) · \(tx.dateLabel)")
                                .font(AllowanceFont.ui(13, weight: .medium))
                                .foregroundStyle(palette.inkSoft)
                        }
                        Spacer()
                        Text(tx.amount < 0 ? "Purchase" : "Credit")
                            .font(AllowanceFont.ui(14, weight: .bold))
                            .foregroundStyle(tx.amount < 0 ? palette.moneyInk : palette.doneInk)
                    }
                    .padding(12)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                }
            }

            // Start new week
            panel {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Start new week")
                            .font(AllowanceFont.ui(19, weight: .bold))
                            .foregroundStyle(palette.inkStrong)
                        Text("Task and music dots start fresh for Monday. Every kid's bank credit stays.")
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .foregroundStyle(palette.inkSoft)
                    }
                    Spacer()
                    Button {
                        store.startNewWeek()
                    } label: {
                        Text("Start new week")
                            .font(AllowanceFont.ui(15, weight: .bold))
                            .foregroundStyle(palette.canvasWhite)
                            .padding(.horizontal, 18)
                            .frame(height: 48)
                            .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }
        }
    }

    private func buyGoalSheet(for kidID: KidID) -> some View {
        let kid = store.state[kidID]
        let goal = kid.activeGoal
        let parsed = Double(buyGoalAmountText.filter { $0.isNumber || $0 == "." }) ?? 0

        return VStack(alignment: .leading, spacing: 18) {
            Text("Buy \(goal?.title ?? "goal")")
                .font(AllowanceFont.display(26, weight: .semibold))
            Text("Confirm the real checkout total, including shipping and tax.")
                .font(AllowanceFont.ui(15, weight: .medium))
                .foregroundStyle(palette.inkSoft)
            TextField("Amount paid", text: $buyGoalAmountText)
                .font(AllowanceFont.money(22))
                .keyboardType(.decimalPad)
                .padding(.horizontal, 14)
                .frame(height: 52)
                .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
            Text("\(kid.name) has \(MoneyFormat.dollars(kid.credit)).")
                .font(AllowanceFont.money(14))
                .foregroundStyle(palette.inkSoft)
            Button {
                if let goal, store.deductPurchase(kidID: kidID, itemTitle: goal.title, amount: parsed, promoteNextGoal: true) {
                    buyingGoalKid = nil
                }
            } label: {
                Text("Deduct from \(kid.name)'s bank")
                    .font(AllowanceFont.ui(16, weight: .bold))
                    .foregroundStyle(palette.canvasWhite)
                    .padding(.horizontal, 20)
                    .frame(height: 52)
                    .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(parsed <= 0 || parsed > kid.credit + 0.0001)
            Spacer()
        }
        .padding(28)
        .background(palette.canvasWhite)
        .presentationDetents([.medium])
    }

    // MARK: - Tab 4: Settings

    private var settingsTab: some View {
        panel {
            Text("Settings")
                .font(AllowanceFont.display(26, weight: .medium))
                .foregroundStyle(palette.inkStrong)

            VStack(spacing: 16) {
                settingRow(title: "Default Pokémon card condition", subtitle: "Card browser and goals use this TCGplayer condition.") {
                    Picker("Condition", selection: Binding(
                        get: { store.state.settings.defaultCondition },
                        set: { val in store.updateSettings { $0.defaultCondition = val } }
                    )) {
                        ForEach(CardCondition.allCases) { c in
                            Text(c.shortLabel).tag(c)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 220)
                }

                Divider().overlay(palette.canvasLine)

                settingRow(
                    title: "Pay for music practice",
                    subtitle: store.state.settings.payForMusic ? "Approved practice adds 50¢ to credit." : "Practice is unpaid and marked Heard."
                ) {
                    Toggle("", isOn: Binding(
                        get: { store.state.settings.payForMusic },
                        set: { val in store.updateSettings { $0.payForMusic = val } }
                    ))
                    .labelsHidden()
                }

                Divider().overlay(palette.canvasLine)

                settingRow(
                    title: "Show credit on Lock Screen",
                    subtitle: store.state.settings.showCreditOnLockScreen ? "Exact balances appear on widgets." : "Balances are hidden as $— on widgets."
                ) {
                    Toggle("", isOn: Binding(
                        get: { store.state.settings.showCreditOnLockScreen },
                        set: { val in store.updateSettings { $0.showCreditOnLockScreen = val } }
                    ))
                    .labelsHidden()
                }

                Divider().overlay(palette.canvasLine)

                settingRow(
                    title: "Home server (live Amazon search)",
                    subtitle: store.amazonLiveConnected
                        ? "Connected via \(store.amazonLiveProvider ?? "server")."
                        : "Run server.py with RAINFOREST_API_KEY, SERPAPI_API_KEY, or CANOPY_API_KEY."
                ) {
                    HStack(spacing: 8) {
                        TextField("http://mac.local:8000", text: $serverURLInput)
                            .font(AllowanceFont.ui(14, weight: .medium))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(.horizontal, 10)
                            .frame(width: 220, height: 42)
                            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 8))
                        Button("Check") {
                            store.updateSettings { $0.homeServerURL = serverURLInput }
                            Task {
                                let cfg = await amazonService.fetchServerConfig(baseURL: serverURLInput)
                                store.amazonLiveConnected = cfg.amazonLive
                                store.amazonLiveProvider = cfg.provider
                            }
                        }
                        .font(AllowanceFont.ui(14, weight: .bold))
                        .padding(.horizontal, 14)
                        .frame(height: 42)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    private func settingRow<Control: View>(title: String, subtitle: String, @ViewBuilder control: () -> Control) -> some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AllowanceFont.ui(16, weight: .bold))
                    .foregroundStyle(palette.inkStrong)
                Text(subtitle)
                    .font(AllowanceFont.ui(14, weight: .medium))
                    .foregroundStyle(palette.inkSoft)
            }
            Spacer()
            control()
        }
    }

    private func panel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            content()
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(palette.canvasWhite, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: palette.shadowColor, radius: 10, y: 3)
    }
}
