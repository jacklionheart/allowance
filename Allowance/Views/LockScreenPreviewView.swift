import SwiftUI

struct LockScreenPreviewView: View {
    @Environment(AllowanceStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let snapshot = SnapshotStore.makeSnapshot(from: store.state)
        let now = Date()
        let timeStr = now.formatted(.dateTime.hour().minute())
        let dateStr = now.formatted(.dateTime.weekday(.wide).month(.wide).day())

        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x353742), Color(hex: 0x1A1B20)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Text("Close preview")
                            .font(AllowanceFont.ui(14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 44)
                            .background(Color.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 28)
                .padding(.top, 20)

                Spacer()

                Label("\(snapshot.waitingCount) \(snapshot.waitingCount == 1 ? "thing" : "things") waiting for review", systemImage: "clock")
                    .font(AllowanceFont.ui(16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.88))

                Text(timeStr)
                    .font(.system(size: 96, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)

                Text(dateStr)
                    .font(AllowanceFont.ui(20, weight: .medium))
                    .foregroundStyle(.white.opacity(0.84))

                HStack(spacing: 16) {
                    monoRing(snapshot.gaia)
                    monoRect(snapshot.gaia, showCredit: snapshot.showCreditOnLockScreen)
                    monoRect(snapshot.luca, showCredit: snapshot.showCreditOnLockScreen)
                    monoRing(snapshot.luca)
                }
                .padding(.top, 16)

                Spacer()

                Text("Monochrome vibrancy, the way iPadOS renders Lock Screen widgets. Kid colors don't show here, so the sun and crescent-wave marks and initials carry identity. Amounts hide as $— unless enabled in Settings.")
                    .font(AllowanceFont.ui(14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 560)
                    .padding(.bottom, 32)
            }
        }
    }

    private func monoRing(_ kid: KidWidgetSummary) -> some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.14))
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 5)
                .padding(7)
            Circle()
                .trim(from: 0, to: kid.goalProgress)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(7)
            Text(kid.id.initial)
                .font(AllowanceFont.display(26, weight: .semibold))
                .foregroundStyle(.white)
        }
        .frame(width: 82, height: 82)
    }

    private func monoRect(_ kid: KidWidgetSummary, showCredit: Bool) -> some View {
        HStack(spacing: 12) {
            KidEmblemView(kidID: kid.id, size: 32, monochrome: true)
            VStack(alignment: .leading, spacing: 3) {
                Text("\(kid.name) · \(showCredit ? MoneyFormat.dollars(kid.credit) : "$—")")
                    .font(AllowanceFont.money(16))
                    .foregroundStyle(.white)
                Text(kid.goalTitle.map { "\($0) · \(Int(kid.goalProgress * 100))%" } ?? "No goal yet")
                    .font(AllowanceFont.ui(13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.86))
                    .lineLimit(1)
                Text(kid.musicPending ? "Music ✓ · waiting" : "Music \(kid.musicDone) of \(kid.musicCap) this week")
                    .font(AllowanceFont.ui(12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .frame(width: 248, height: 82)
        .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
    }
}
