import SwiftUI
import JiugongCore

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }
}

/// 簡潔明亮的淺色視覺系統：暖白底、純白圓角卡片、深墨字與高對比語義色。
enum Z {
    /// 頁面暖白底色
    static let bg = Color(hex: 0xF3F2EC)
    /// 卡片純白底
    static let panel = Color(hex: 0xFFFFFF)
    /// 次要區塊底色／輸入框
    static let panel2 = Color(hex: 0xF7F6F1)
    /// 細邊線
    static let line = Color(hex: 0xE4E2D8)
    /// 主文字
    static let text = Color(hex: 0x16171D)
    /// 亮色塊上的深墨字
    static let ink = Color(hex: 0x16171D)
    /// 深色塊上的白字
    static let paper = Color(hex: 0xFFFFFF)
    /// 次要文字
    static let dim = Color(hex: 0x727480)

    /// 螢光黃綠：只做選中色塊／主按鈕底色，不當白底文字色
    static let lime = Color(hex: 0xD4FF2A)
    static let yellow = Color(hex: 0xDF9600)
    static let yellowFill = Color(hex: 0xF6B51D)
    static let orange = Color(hex: 0xF05A1A)
    static let pink = Color(hex: 0xE62462)
    static let red = Color(hex: 0xD92B38)
    static let cyan = Color(hex: 0x0099B5)
    static let blue = Color(hex: 0x2962F6)
    static let violet = Color(hex: 0x7843F2)
    static let mint = Color(hex: 0x0FA573)
    static let green = Color(hex: 0x169A47)
    static let greenFill = Color(hex: 0x23C15D)

    static func typeColor(_ n: Int) -> Color {
        switch Num.r9(n) {
        case 1: return cyan
        case 2: return pink
        case 3: return orange
        case 4: return violet
        case 5: return blue
        case 6: return yellow
        case 7: return green
        case 8: return red
        default: return mint
        }
    }

    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed)
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func heavy(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold)
    }
}

extension Verdict {
    var color: Color {
        switch self {
        case .good: return Z.green
        case .bad: return Z.pink
        case .neutral: return Z.yellow
        }
    }

    var badgeFill: Color {
        switch self {
        case .good: return Z.greenFill
        case .bad: return Z.pink
        case .neutral: return Z.yellowFill
        }
    }

    var badgeText: Color {
        switch self {
        case .good, .neutral: return Z.ink
        case .bad: return Z.paper
        }
    }

    func glyph(_ lang: Lang) -> String { lang == .zh ? rawValue : mark }
}

extension Element {
    var color: Color {
        switch self {
        case .metal: return Color(hex: 0x7E808F)
        case .wood: return Z.mint
        case .water: return Z.blue
        case .fire: return Z.orange
        case .earth: return Color(hex: 0xB88224)
        }
    }
}

extension Lang {
    var locale: Locale {
        switch self {
        case .zh: return Locale(identifier: "zh_Hant_TW")
        case .en: return Locale(identifier: "en_GB")
        case .es: return Locale(identifier: "es_ES")
        case .it: return Locale(identifier: "it_IT")
        }
    }

    var shortLabel: String {
        switch self {
        case .zh: return "中文"
        case .en: return "EN"
        case .es: return "ES"
        case .it: return "IT"
        }
    }
}

// MARK: - 幾何圖形（僅保留詳情頁因→果斜紋所需）

struct Parallelogram: Shape {
    var slant: CGFloat = 8

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX + slant, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - slant, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

struct HazardStripes: View {
    var a: Color = Z.yellow
    var b: Color = Z.ink
    var width: CGFloat = 10
    var phase: CGFloat = 0

    var body: some View {
        Canvas { ctx, size in
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(b))
            var x: CGFloat = -size.height + phase
            while x < size.width + size.height {
                var p = Path()
                p.move(to: CGPoint(x: x, y: size.height))
                p.addLine(to: CGPoint(x: x + size.height, y: 0))
                p.addLine(to: CGPoint(x: x + size.height + width, y: 0))
                p.addLine(to: CGPoint(x: x + width, y: size.height))
                p.closeSubpath()
                ctx.fill(p, with: .color(a))
                x += width * 2
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
    }
}

/// 乾淨柔和的頁面背景：不壓網點或雜線，讓標題與卡片清爽耐看。
struct ZBackground: View {
    var accent: Color = Z.blue

    var body: some View {
        ZStack(alignment: .top) {
            Z.bg
            LinearGradient(colors: [accent.opacity(0.055), .clear],
                           startPoint: .top, endPoint: .bottom)
                .frame(height: 240)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 統一簡潔卡片與動效

struct ZPanel: ViewModifier {
    var radius: CGFloat = 18
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Z.panel)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Z.line.opacity(0.9), lineWidth: 1)
            )
    }
}

struct PopIn: ViewModifier {
    var delay: Double = 0
    @State private var on = false

    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 8)
            .onAppear {
                withAnimation(.easeOut(duration: 0.28).delay(delay)) { on = true }
            }
    }
}

extension View {
    func zPanel(_ accent: Color = Z.lime, radius: CGFloat = 18, padding: CGFloat = 16) -> some View {
        modifier(ZPanel(radius: radius, padding: padding))
    }

    func popIn(_ delay: Double = 0) -> some View {
        modifier(PopIn(delay: delay))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}
