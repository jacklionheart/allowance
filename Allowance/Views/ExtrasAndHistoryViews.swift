import SwiftUI

// MARK: - Extras (Optional, Zero Empty Obligation Slots)

struct ExtrasView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette
    @State private var loggingKind: ExtraKind?
    @State private var noteText = ""

    var body: some View {
        let kid = store.selectedKid
        VStack(alignment: .leading, spacing: 24) {
            HStack(spacing: 16) {
                ForEach(ExtraKind.allCases) { kind in
                    Button {
                        noteText = ""
                        loggingKind = kind
                    } label: {
                        VStack(alignment: .leading, spacing: 18) {
                            Image(systemName: kind.sfSymbol)
                                .font(.system(size: 32, weight: .medium))
                            Text(kind.title)
                                .font(AllowanceFont.ui(20, weight: .bold))
                        }
                        .foregroundStyle(palette.extraInk)
                        .padding(22)
                        .frame(maxWidth: .infinity, minHeight: 148, alignment: .topLeading)
                        .background(palette.extraWash, in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(SoftPressButtonStyle())
                }
            }

            if !kid.extras.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("This week")
                        .font(AllowanceFont.display(24, weight: .medium))
                        .foregroundStyle(palette.inkStrong)

                    ForEach(kid.extras) { entry in
                        HStack(spacing: 14) {
                            Image(systemName: entry.kind.sfSymbol)
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(palette.extraInk)
                            Text(entryTitle(entry))
                                .font(AllowanceFont.ui(17, weight: .semibold))
                                .foregroundStyle(palette.inkStrong)
                            Spacer()
                            if entry.approved {
                                Text(MoneyFormat.dollars(entry.amount))
                                    .font(AllowanceFont.money(16))
                                    .foregroundStyle(palette.doneInk)
                                Label("Done", systemImage: "checkmark")
                                    .font(AllowanceFont.ui(13, weight: .bold))
                                    .foregroundStyle(palette.doneInk)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(palette.doneWash, in: RoundedRectangle(cornerRadius: 8))
                            } else {
                                Label("Waiting", systemImage: "clock")
                                    .font(AllowanceFont.ui(13, weight: .bold))
                                    .foregroundStyle(palette.waitingInk)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(palette.waitingWash, in: RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        .padding(16)
                        .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
        }
        .sheet(item: $loggingKind) { kind in
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text(kind.title)
                        .font(AllowanceFont.display(26, weight: .semibold))
                        .foregroundStyle(palette.inkStrong)
                    Spacer()
                    Button { loggingKind = nil } label: {
                        Image(systemName: "xmark")
                            .frame(width: 44, height: 44)
                            .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                Text(kind.prompt)
                    .font(AllowanceFont.ui(15, weight: .medium))
                    .foregroundStyle(palette.inkSoft)
                TextField(kind == .book ? "Book title" : kind == .feast ? "Chapter 5" : "Helped Grandma", text: $noteText)
                    .font(AllowanceFont.ui(18, weight: .medium))
                    .padding(.horizontal, 14)
                    .frame(height: 52)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 12))
                Button {
                    store.logExtra(kidID: store.selectedKidID, kind: kind, note: noteText)
                    loggingKind = nil
                } label: {
                    Label("Done", systemImage: "checkmark")
                        .font(AllowanceFont.ui(16, weight: .bold))
                        .foregroundStyle(palette.canvasWhite)
                        .padding(.horizontal, 22)
                        .frame(height: 52)
                        .background(palette.inkStrong, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(SoftPressButtonStyle())
                Spacer()
            }
            .padding(28)
            .background(palette.canvasWhite)
            .presentationDetents([.medium])
        }
    }

    private func entryTitle(_ entry: ExtraEntry) -> String {
        if entry.kind == .book && !entry.note.isEmpty {
            return "Read “\(entry.note)”"
        }
        return entry.note.isEmpty ? entry.kind.title : "\(entry.kind.title) · \(entry.note)"
    }
}

// MARK: - Bank History

struct HistoryView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.palette) private var palette

    var body: some View {
        let history = store.selectedKid.history
        if history.isEmpty {
            Text("No bank entries yet.")
                .font(AllowanceFont.ui(16, weight: .medium))
                .foregroundStyle(palette.inkSoft)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.vertical, 40)
        } else {
            VStack(spacing: 10) {
                ForEach(history) { tx in
                    let isPurchase = tx.amount < 0
                    HStack(spacing: 14) {
                        Image(systemName: isPurchase ? "bag" : "dollarsign.circle")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(isPurchase ? palette.moneyInk : palette.doneInk)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tx.title)
                                .font(AllowanceFont.ui(16, weight: .semibold))
                                .foregroundStyle(palette.inkStrong)
                            Text(tx.dateLabel)
                                .font(AllowanceFont.ui(13, weight: .medium))
                                .foregroundStyle(palette.inkSoft)
                        }
                        Spacer()
                        Text("\(isPurchase ? "-" : "+")\(MoneyFormat.dollars(abs(tx.amount)))")
                            .font(AllowanceFont.money(17))
                            .foregroundStyle(isPurchase ? palette.moneyInk : palette.doneInk)
                    }
                    .padding(14)
                    .background(palette.canvasDesk, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }
}
