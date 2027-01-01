import SwiftUI

// MARK: - Color Hex Helper

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Palette (DESIGN.md §4)

struct AllowancePalette: Equatable {
    let canvasWhite: Color
    let canvasDesk: Color
    let canvasLine: Color
    let inkStrong: Color
    let inkSoft: Color
    let onFill: Color

    let coralFill: Color
    let coralWash: Color
    let coralInk: Color

    let skyFill: Color
    let skyWash: Color
    let skyInk: Color

    let choresFill: Color
    let choresWash: Color
    let choresInk: Color

    let musicFill: Color
    let musicWash: Color
    let musicInk: Color

    let extraFill: Color
    let extraWash: Color
    let extraInk: Color

    let moneyFill: Color
    let moneyWash: Color
    let moneyInk: Color

    let doneWash: Color
    let doneInk: Color
    let waitingWash: Color
    let waitingInk: Color
    let fullWash: Color
    let fullInk: Color
    let nudgeWash: Color
    let nudgeInk: Color

    let shadowColor: Color

    func kidFill(_ id: KidID) -> Color { id == .gaia ? coralFill : skyFill }
    func kidWash(_ id: KidID) -> Color { id == .gaia ? coralWash : skyWash }
    func kidInk(_ id: KidID) -> Color { id == .gaia ? coralInk : skyInk }

    func wash(named name: String) -> Color {
        switch name {
        case "coral": return coralWash
        case "sky": return skyWash
        case "sun": return choresWash
        case "lilac": return musicWash
        case "mint": return extraWash
        case "berry": return moneyWash
        case "done": return doneWash
        case "nudge": return nudgeWash
        default: return canvasDesk
        }
    }

    func ink(named name: String) -> Color {
        switch name {
        case "coral": return coralInk
        case "sky": return skyInk
        case "sun": return choresInk
        case "lilac": return musicInk
        case "mint": return extraInk
        case "berry": return moneyInk
        case "done": return doneInk
        case "nudge": return nudgeInk
        default: return inkStrong
        }
    }

    static let sunnyDay = AllowancePalette(
        canvasWhite: Color(hex: 0xFFFFFF),
        canvasDesk: Color(hex: 0xFAF9F6),
        canvasLine: Color(hex: 0xECE8E2),
        inkStrong: Color(hex: 0x252329),
        inkSoft: Color(hex: 0x5F5B66),
        onFill: Color(hex: 0x252329),
        coralFill: Color(hex: 0xFF7850),
        coralWash: Color(hex: 0xFFE8E0),
        coralInk: Color(hex: 0xA02810),
        skyFill: Color(hex: 0x48A8F0),
        skyWash: Color(hex: 0xE0F0FF),
        skyInk: Color(hex: 0x1050A0),
        choresFill: Color(hex: 0xFFE048),
        choresWash: Color(hex: 0xFFF8D0),
        choresInk: Color(hex: 0x706000),
        musicFill: Color(hex: 0xB098F0),
        musicWash: Color(hex: 0xF0E8FF),
        musicInk: Color(hex: 0x6038B0),
        extraFill: Color(hex: 0x40C8B0),
        extraWash: Color(hex: 0xD8F8F0),
        extraInk: Color(hex: 0x106860),
        moneyFill: Color(hex: 0xF070B0),
        moneyWash: Color(hex: 0xFFE0F0),
        moneyInk: Color(hex: 0xA01860),
        doneWash: Color(hex: 0xE0F8E8),
        doneInk: Color(hex: 0x186830),
        waitingWash: Color(hex: 0xFFF0C8),
        waitingInk: Color(hex: 0x805000),
        fullWash: Color(hex: 0xF0F0F0),
        fullInk: Color(hex: 0x5F5B66),
        nudgeWash: Color(hex: 0xFFE0D8),
        nudgeInk: Color(hex: 0xA02810),
        shadowColor: Color(hex: 0x3C2814, alpha: 0.08)
    )

    static let cozyEvening = AllowancePalette(
        canvasWhite: Color(hex: 0x302820),
        canvasDesk: Color(hex: 0x201810),
        canvasLine: Color(hex: 0x44382C),
        inkStrong: Color(hex: 0xF8F0E0),
        inkSoft: Color(hex: 0xC8B8A8),
        onFill: Color(hex: 0x252329),
        coralFill: Color(hex: 0xFF9878),
        coralWash: Color(hex: 0x3F2B23),
        coralInk: Color(hex: 0xFF9878),
        skyFill: Color(hex: 0x88C8F8),
        skyWash: Color(hex: 0x233544),
        skyInk: Color(hex: 0x88C8F8),
        choresFill: Color(hex: 0xF2D460),
        choresWash: Color(hex: 0x3E3620),
        choresInk: Color(hex: 0xF2D460),
        musicFill: Color(hex: 0xC8B8F8),
        musicWash: Color(hex: 0x352D46),
        musicInk: Color(hex: 0xC8B8F8),
        extraFill: Color(hex: 0x70D8C4),
        extraWash: Color(hex: 0x203A35),
        extraInk: Color(hex: 0x70D8C4),
        moneyFill: Color(hex: 0xF498C4),
        moneyWash: Color(hex: 0x422836),
        moneyInk: Color(hex: 0xF498C4),
        doneWash: Color(hex: 0x22382A),
        doneInk: Color(hex: 0x90E0A8),
        waitingWash: Color(hex: 0x3C321E),
        waitingInk: Color(hex: 0xF0D078),
        fullWash: Color(hex: 0x3A322A),
        fullInk: Color(hex: 0xC8B8A8),
        nudgeWash: Color(hex: 0x462B24),
        nudgeInk: Color(hex: 0xFF9878),
        shadowColor: Color.black.opacity(0.32)
    )
}

// MARK: - Typography (DESIGN.md §3 & §5)

enum AllowanceFont {
    static func display(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        Font.custom("Outfit", size: size).weight(weight)
    }

    static func ui(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        Font.custom("Plus Jakarta Sans", size: size).weight(weight)
    }

    static func money(_ size: CGFloat) -> Font {
        Font.custom("Plus Jakarta Sans", size: size).weight(.bold).monospacedDigit()
    }
}

// MARK: - Environment

private struct PaletteKey: EnvironmentKey {
    static let defaultValue: AllowancePalette = .sunnyDay
}

extension EnvironmentValues {
    var palette: AllowancePalette {
        get { self[PaletteKey.self] }
        set { self[PaletteKey.self] = newValue }
    }
}

// MARK: - Subtle Tap Press Style

struct SoftPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Kid Emblems (1.75pt editorial geometric marks)

struct KidEmblemView: View {
    let kidID: KidID
    var size: CGFloat = 52
    var monochrome: Bool = false
    @Environment(\.palette) private var palette

    var body: some View {
        ZStack {
            if !monochrome {
                Circle()
                    .fill(palette.kidFill(kidID))
            }
            if kidID == .gaia {
                sunburst
                    .foregroundStyle(.white)
            } else {
                crescentWave
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var sunburst: some View {
        GeometryReader { geo in
            let s = geo.size.width
            let c = CGPoint(x: s / 2, y: s / 2)
            ZStack {
                Circle()
                    .fill(.white)
                    .frame(width: s * 0.30, height: s * 0.30)
                Path { path in
                    for idx in 0..<8 {
                        let angle = Double(idx) * (.pi / 4.0)
                        let inner = s * 0.24
                        let outer = s * 0.38
                        path.move(to: CGPoint(x: c.x + cos(angle) * inner, y: c.y + sin(angle) * inner))
                        path.addLine(to: CGPoint(x: c.x + cos(angle) * outer, y: c.y + sin(angle) * outer))
                    }
                }
                .stroke(.white, style: StrokeStyle(lineWidth: max(1.5, s * 0.04), lineCap: .round))
            }
            .frame(width: s, height: s)
        }
    }

    private var crescentWave: some View {
        GeometryReader { geo in
            let s = geo.size.width
            ZStack {
                Image(systemName: "moon.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: s * 0.42, height: s * 0.42)
                    .offset(x: -s * 0.02, y: -s * 0.07)
                Path { path in
                    let y = s * 0.72
                    path.move(to: CGPoint(x: s * 0.22, y: y))
                    path.addQuadCurve(to: CGPoint(x: s * 0.40, y: y), control: CGPoint(x: s * 0.31, y: y - s * 0.09))
                    path.addQuadCurve(to: CGPoint(x: s * 0.58, y: y), control: CGPoint(x: s * 0.49, y: y + s * 0.09))
                    path.addQuadCurve(to: CGPoint(x: s * 0.78, y: y), control: CGPoint(x: s * 0.68, y: y - s * 0.09))
                }
                .stroke(.white, style: StrokeStyle(lineWidth: max(1.5, s * 0.042), lineCap: .round))
            }
            .frame(width: s, height: s)
        }
    }
}
