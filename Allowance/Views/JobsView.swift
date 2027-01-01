import SwiftUI

struct JobsView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        let kid = store.selectedKid
        LazyVGrid(columns: columns, spacing: 16) {
            ForEach(kid.tasks) { task in
                jobCard(task, kid: kid)
            }
        }
    }

    private func jobCard(_ task: AllowanceTask, kid: KidProfile) -> some View {
        let pending = store.pendingCount(kidID: kid.id, taskID: task.id)
        let isFull = task.completedCount + pending >= task.weeklyCap
        let price = store.effectiveTaskPrice(task)

        return Button {
            store.logTask(kidID: kid.id, taskID: task.id)
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(isFull ? palette.canvasWhite : (task.isMusic ? palette.musicWash : palette.choresWash))
                        .frame(width: 56, height: 56)
                    Image(systemName: task.icon.sfSymbol)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundStyle(isFull ? palette.fullInk : (task.isMusic ? palette.musicInk : palette.choresInk))
                }

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(task.label)
                            .font(AllowanceFont.ui(21, weight: .bold))
                            .foregroundStyle(isFull ? palette.fullInk : palette.inkStrong)
                        if price > 0 {
                            Text(MoneyFormat.short(price))
                                .font(AllowanceFont.money(16))
                                .foregroundStyle(palette.inkSoft)
                        }
                    }

                    if isFull {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(palette.doneInk)
                            Text("All done")
                                .font(AllowanceFont.ui(15, weight: .bold))
                                .foregroundStyle(palette.doneInk)
                        }
                    } else {
                        countableDots(
                            completed: task.completedCount,
                            pending: pending,
                            cap: task.weeklyCap,
                            fillColor: palette.kidFill(kid.id)
                        )
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(isFull ? palette.fullWash : palette.canvasDesk)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isFull ? Color.clear : palette.canvasLine, lineWidth: 1)
            )
        }
        .buttonStyle(SoftPressButtonStyle())
    }

    private func countableDots(completed: Int, pending: Int, cap: Int, fillColor: Color) -> some View {
        HStack(spacing: 7) {
            ForEach(0..<cap, id: \.self) { idx in
                if idx < completed {
                    Circle()
                        .fill(fillColor)
                        .frame(width: 17, height: 17)
                } else if idx < completed + pending {
                    ZStack {
                        Circle()
                            .stroke(fillColor, lineWidth: 2)
                            .frame(width: 17, height: 17)
                        Circle()
                            .fill(fillColor)
                            .frame(width: 17, height: 17)
                            .mask(
                                Rectangle()
                                    .frame(width: 8.5, height: 17)
                                    .offset(x: -4.25)
                            )
                    }
                } else {
                    Circle()
                        .stroke(fillColor.opacity(0.65), lineWidth: 1.75)
                        .frame(width: 17, height: 17)
                }
            }
        }
        .accessibilityLabel("\(completed + pending) of \(cap)")
    }
}
