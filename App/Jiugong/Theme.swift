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

/// 晨紙 × 墨印 × 信號色塊：明亮護眼的淺色幾何視覺系統。
enum Z {
    /// 清透畫廊暖白底（去除暗黃感，襯托純白卡片）
    static let bg = Color(hex: 0xF4F3EE)
    /// 純白主卡片
    static let panel = Color(hex: 0xFFFFFF)
    /// 卡片內次要凹槽／輸入底
    static let panel2 = Color(hex: 0xF7F6F1)
    /// 結構細邊線
    static let line = Color(hex: 0xE2E0D7)
    /// 深曜墨主文字
    static let text = Color(hex: 0x14161D)
    /// 亮色塊上的深墨字
    static let ink = Color(hex: 0x14161D)
    /// 深色塊上的白字
    static let paper = Color(hex: 0xFFFFFF)
    /// 次要灰字
    static let dim = Color(hex: 0x686C7A)

    /// 螢光電綠：僅用作實心色塊（選中分頁、主按鈕、日運頂欄），絕不當白底文字色
    static let lime = Color(hex: 0xD6FF33)
    static let yellow = Color(hex: 0xD98A00)
    static let yellowFill = Color(hex: 0xFFC024)
    static let orange = Color(hex: 0xF0561D)
    static let pink = Color(hex: 0xE82464)
    static let red = Color(hex: 0xD92938)
    static let cyan = Color(hex: 0x0095B6)
    static let blue = Color(hex: 0x2B5BF5)
    static let violet = Color(hex: 0x5B47E0)
    static let mint = Color(hex: 0x0D9B6E)
    static let green = Color(hex: 0x12964A)
    static let greenFill = Color(hex: 0x15A854)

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

    /// 壓縮粗斜體數字與標號
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed).italic()
    }

    static func condensed(_ size: CGFloat, _ weight: Font.Weight = .heavy) -> Font {
        .system(size: size, weight: weight).width(.condensed)
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func heavy(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black)
    }
}

extension Verdict {
    /// 白底上清晰高對比的文字與線條色
    var color: Color {
        switch self {
        case .good: return Z.green
        case .bad: return Z.pink
        case .neutral: return Z.yellow
        }
    }

    /// 徽章實心色塊底色
    var badgeFill: Color {
        switch self {
        case .good: return Z.greenFill
        case .bad: return Z.pink
        case .neutral: return Z.yellowFill
        }
    }

    var badgeText: Color {
        switch self {
        case .good, .bad: return Z.paper
        case .neutral: return Z.ink
        }
    }

    func glyph(_ lang: Lang) -> String { lang == .zh ? rawValue : mark }
}

extension Element {
    var color: Color {
        switch self {
        case .metal: return Color(hex: 0x767988)
        case .wood: return Z.mint
        case .water: return Z.blue
        case .fire: return Z.orange
        case .earth: return Color(hex: 0xB07D22)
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

// MARK: - 幾何造型

struct CutCornerShape: Shape {
    var tl: CGFloat = 0
    var tr: CGFloat = 0
    var br: CGFloat = 0
    var bl: CGFloat = 0

    static func zzz(_ c: CGFloat = 16) -> CutCornerShape { CutCornerShape(tl: 0, tr: c, br: 0, bl: c) }

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX + tl, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - tr, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + tr))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - br))
        p.addLine(to: CGPoint(x: r.maxX - br, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + bl, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - bl))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + tl))
        p.closeSubpath()
        return p
    }
}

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

// MARK: - 底紋與背景

struct HalftoneField: View {
    var color: Color = Z.ink.opacity(0.045)
    var spacing: CGFloat = 12
    var flip = false

    var body: some View {
        Canvas { ctx, size in
            guard size.width > 0, size.height > 0 else { return }
            let cols = Int(size.width / spacing) + 2
            let rows = Int(size.height / spacing) + 2
            for r in 0..<rows {
                for c in 0..<cols {
                    let x = CGFloat(c) * spacing + (r % 2 == 0 ? 0 : spacing / 2)
                    let y = CGFloat(r) * spacing
                    var t = (x / size.width) * 0.65 + (1 - y / size.height) * 0.35
                    if flip { t = 1 - t }
                    let rad = spacing * 0.44 * t * t
                    if rad < 0.35 { continue }
                    ctx.fill(Path(ellipseIn: CGRect(x: x - rad, y: y - rad, width: rad * 2, height: rad * 2)),
                             with: .color(color))
                }
            }
        }
        .drawingGroup()
        .allowsHitTesting(false)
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

struct ZBackground: View {
    var accent: Color = Z.blue

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .topLeading) {
                Z.bg
                Parallelogram(slant: g.size.height * 0.26)
                    .fill(LinearGradient(colors: [accent.opacity(0.09), accent.opacity(0.0)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: g.size.width * 0.58)
                    .offset(x: g.size.width * 0.50)
                HalftoneField(color: Z.ink.opacity(0.04), spacing: 13)
                    .frame(width: g.size.width, height: g.size.height * 0.30)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - 卡片與動效

struct ZPanel: ViewModifier {
    var accent: Color = Z.lime
    var cut: CGFloat = 16
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                CutCornerShape.zzz(cut)
                    .fill(Z.panel)
                    .shadow(color: Color.black.opacity(0.048), radius: 14, x: 0, y: 5)
            )
            .overlay {
                ZStack(alignment: .topLeading) {
                    Color.clear
                    Parallelogram(slant: 3)
                        .fill(accent)
                        .frame(width: 44, height: 3.5)
                        .offset(x: -3)
                }
                .clipShape(CutCornerShape.zzz(cut))
                .allowsHitTesting(false)
            }
            .overlay(CutCornerShape.zzz(cut).stroke(Z.ink.opacity(0.095), lineWidth: 1).allowsHitTesting(false))
    }
}

struct PopIn: ViewModifier {
    var delay: Double = 0
    @State private var on = false

    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 12)
            .scaleEffect(on ? 1 : 0.97)
            .onAppear {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.80).delay(delay)) { on = true }
            }
    }
}

extension View {
    func zPanel(_ accent: Color = Z.lime, cut: CGFloat = 16, padding: CGFloat = 16) -> some View {
        modifier(ZPanel(accent: accent, cut: cut, padding: padding))
    }

    func popIn(_ delay: Double = 0) -> some View {
        modifier(PopIn(delay: delay))
    }

    func skew(_ k: CGFloat = -0.14) -> some View {
        transformEffect(CGAffineTransform(a: 1, b: 0, c: k, d: 1, tx: 0, ty: 0))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .offset(y: configuration.isPressed ? 1.5 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.68), value: configuration.isPressed)
    }
}
