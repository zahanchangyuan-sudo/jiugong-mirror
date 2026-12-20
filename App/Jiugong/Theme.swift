import Foundation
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

/// 《女神異聞錄5》（Persona 5）視覺系統：怪盜緋紅 × 曜墨黑 × 純白漫畫描邊 × 硬核錯位陰影。
enum Z {
    /// P5 標誌性怪盜緋紅
    static let crimson = Color(hex: 0xDF0012)
    static let crimsonDeep = Color(hex: 0xA8000E)
    static let crimsonBright = Color(hex: 0xFF1F30)

    /// 畫布與卡片
    static let bg = Color(hex: 0xD60515)
    static let panel = Color(hex: 0xFFFFFF)
    static let panel2 = Color(hex: 0xF3F1EC)
    static let line = Color(hex: 0xD8D4CC)
    static let track = Color(hex: 0x16161A)

    /// 絕對高對比黑白字色
    static let text = Color(hex: 0x0B0B0E)
    static let ink = Color(hex: 0x0B0B0E)
    static let ink2 = Color(hex: 0x17171D)
    static let paper = Color(hex: 0xFFFFFF)
    static let dim = Color(hex: 0x52545E)
    static let dim2 = Color(hex: 0x8A8D99)

    /// 語意與九型高亮色（在純白與曜墨上皆銳利鮮明）
    static let yellow = Color(hex: 0xD48800)
    static let yellowFill = Color(hex: 0xFFD600)
    static let orange = Color(hex: 0xF2540F)
    static let pink = Color(hex: 0xE6002E)
    static let red = Color(hex: 0xDF0012)
    static let cyan = Color(hex: 0x009BB8)
    static let blue = Color(hex: 0x1A5BFF)
    static let violet = Color(hex: 0x6F38F5)
    static let mint = Color(hex: 0x00A170)
    static let green = Color(hex: 0x009E46)
    static let greenFill = Color(hex: 0x00B853)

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

    /// P5 動感壓縮斜體大數字（等寬防抖）
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed).italic().monospacedDigit()
    }

    static func condensed(_ size: CGFloat, _ weight: Font.Weight = .black) -> Font {
        .system(size: size, weight: weight).width(.condensed).monospacedDigit()
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced).monospacedDigit()
    }

    static func heavy(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black)
    }
}

extension Verdict {
    /// 白底高對比文字色
    var color: Color {
        switch self {
        case .good: return Z.green
        case .bad: return Z.crimson
        case .neutral: return Z.yellow
        }
    }

    /// P5 印章實心底色
    var badgeFill: Color {
        switch self {
        case .good: return Z.greenFill
        case .bad: return Z.crimson
        case .neutral: return Z.yellowFill
        }
    }

    var badgeText: Color {
        switch self {
        case .neutral: return Z.ink
        case .good, .bad: return Z.paper
        }
    }

    func glyph(_ lang: Lang) -> String { lang == .zh ? rawValue : mark }
}

extension Element {
    var color: Color {
        switch self {
        case .metal: return Color(hex: 0x5B6270)
        case .wood: return Z.mint
        case .water: return Z.blue
        case .fire: return Z.orange
        case .earth: return Color(hex: 0xB87A14)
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

// MARK: - Persona 5 經典幾何造型（不對稱銳利多邊形、斜切色帶、五角星）

/// P5 不對稱手切漫畫四邊形（微幅張力收角，既具怪盜視覺動勢又絕不遮擋內文）
struct P5Quad: Shape {
    var tlX: CGFloat = 0
    var tlY: CGFloat = 2.5
    var trX: CGFloat = 0
    var trY: CGFloat = 0
    var brX: CGFloat = 4
    var brY: CGFloat = 0
    var blX: CGFloat = 2
    var blY: CGFloat = 2.5

    static let card = P5Quad(tlX: 0, tlY: 2.5, trX: 0, trY: 0, brX: 4, brY: 0, blX: 1.5, blY: 2.5)
    static let alt = P5Quad(tlX: 2.5, tlY: 0, trX: 0, trY: 2.5, brX: 2, brY: 2, blX: 0, blY: 0)
    static let banner = P5Quad(tlX: 6, tlY: 2, trX: 0, trY: 0, brX: 7, brY: 1, blX: 0, blY: 3)
    static let badge = P5Quad(tlX: 5, tlY: 0, trX: 0, trY: 1, brX: 5, brY: 0, blX: 0, blY: 1)

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX + tlX, y: r.minY + tlY))
        p.addLine(to: CGPoint(x: r.maxX - trX, y: r.minY + trY))
        p.addLine(to: CGPoint(x: r.maxX - brX, y: r.maxY - brY))
        p.addLine(to: CGPoint(x: r.minX + blX, y: r.maxY - blY))
        p.closeSubpath()
        return p
    }
}

struct P5Slant: Shape {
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

/// P5 銳利五角星（怪盜團經典視覺圖騰）
struct P5Star: Shape {
    var innerRatio: CGFloat = 0.40

    func path(in r: CGRect) -> Path {
        let c = CGPoint(x: r.midX, y: r.midY)
        let outer = min(r.width, r.height) * 0.5
        let inner = outer * innerRatio
        var p = Path()
        for i in 0..<10 {
            let a = -Double.pi / 2 + Double(i) * (.pi / 5)
            let rad = (i % 2 == 0) ? outer : inner
            let pt = CGPoint(x: c.x + CGFloat(cos(a)) * rad, y: c.y + CGFloat(sin(a)) * rad)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

// MARK: - Persona 5 怪盜緋紅動態漫畫背景

struct ZBackground: View {
    var accent: Color = Z.crimson

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            ZStack {
                // 怪盜緋紅主底
                LinearGradient(
                    colors: [Z.crimson, Z.crimsonDeep],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // P5 經典斜切曜墨幾何光束與暗紅速度切塊
                Canvas { ctx, sz in
                    // 上方斜切曜墨角塊
                    var topSlash = Path()
                    topSlash.move(to: CGPoint(x: sz.width * 0.48, y: 0))
                    topSlash.addLine(to: CGPoint(x: sz.width, y: 0))
                    topSlash.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.24))
                    topSlash.addLine(to: CGPoint(x: sz.width * 0.64, y: sz.height * 0.14))
                    topSlash.closeSubpath()
                    ctx.fill(topSlash, with: .color(Z.ink))

                    // 細白速度線（貼著曜墨切塊邊緣）
                    var streak = Path()
                    streak.move(to: CGPoint(x: sz.width * 0.44, y: 0))
                    streak.addLine(to: CGPoint(x: sz.width * 0.47, y: 0))
                    streak.addLine(to: CGPoint(x: sz.width * 0.63, y: sz.height * 0.155))
                    streak.addLine(to: CGPoint(x: sz.width * 0.61, y: sz.height * 0.165))
                    streak.closeSubpath()
                    ctx.fill(streak, with: .color(Z.paper.opacity(0.22)))

                    // 中段暗紅對角切帶
                    var midBand = Path()
                    midBand.move(to: CGPoint(x: 0, y: sz.height * 0.34))
                    midBand.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.22))
                    midBand.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.44))
                    midBand.addLine(to: CGPoint(x: 0, y: sz.height * 0.56))
                    midBand.closeSubpath()
                    ctx.fill(midBand, with: .color(Color.black.opacity(0.11)))

                    // 底部斜切曜墨塊（托起底欄）
                    var botSlash = Path()
                    botSlash.move(to: CGPoint(x: 0, y: sz.height * 0.84))
                    botSlash.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.77))
                    botSlash.addLine(to: CGPoint(x: sz.width, y: sz.height))
                    botSlash.addLine(to: CGPoint(x: 0, y: sz.height))
                    botSlash.closeSubpath()
                    ctx.fill(botSlash, with: .color(Z.ink.opacity(0.92)))

                    // 漫畫網點（右上與左下角落漸隱）
                    let sp: CGFloat = 14
                    let cols = Int(sz.width / sp) + 1
                    let rows = Int(sz.height * 0.34 / sp) + 1
                    for r in 0..<rows {
                        for c in 0..<cols {
                            let x = CGFloat(c) * sp + (r % 2 == 0 ? 0 : sp * 0.5)
                            let y = CGFloat(r) * sp
                            let t = max(0, (1 - x / sz.width) * 0.7 + (1 - y / (sz.height * 0.34)) * 0.5 - 0.35)
                            let rad = sp * 0.22 * t * t
                            if rad < 0.7 { continue }
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x - rad, y: y - rad, width: rad * 2, height: rad * 2)),
                                with: .color(Color.black.opacity(0.14))
                            )
                        }
                    }
                }
                .drawingGroup()

                // 右上兩顆標誌性 P5 怪盜星
                P5Star()
                    .fill(Z.crimsonBright.opacity(0.92))
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(14))
                    .position(x: w - 34, y: 66)

                P5Star()
                    .stroke(Z.paper.opacity(0.32), lineWidth: 1.5)
                    .frame(width: 24, height: 24)
                    .rotationEffect(.degrees(-18))
                    .position(x: w - 74, y: 100)
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Persona 5 雙重描邊漫畫卡片（硬核黑影 ＋ 白外框 ＋ 曜墨框 ＋ 銳白內頁）

struct P5Panel: ViewModifier {
    var dark: Bool = false
    var shape: P5Quad = .card
    var padding: CGFloat = 15

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    // 硬核漫畫錯位黑影
                    shape
                        .fill(Z.ink)
                        .offset(x: 5, y: 5)
                    // 等寬白色漫畫外輪廓（高卡片與矮卡片四邊厚度完全一致）
                    shape
                        .stroke(Z.paper, style: StrokeStyle(lineWidth: 6.5, lineJoin: .miter))
                    // 主體紙面
                    shape
                        .fill(dark ? Z.ink : Z.panel)
                    // 內部曜墨漫畫粗框
                    shape
                        .stroke(dark ? Z.paper : Z.ink, style: StrokeStyle(lineWidth: 2.4, lineJoin: .miter))
                }
                .allowsHitTesting(false)
            }
    }
}

struct PopIn: ViewModifier {
    var delay: Double = 0
    @State private var on = false

    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .offset(x: on ? 0 : -10, y: on ? 0 : 8)
            .scaleEffect(on ? 1 : 0.965)
            .onAppear {
                withAnimation(.spring(response: 0.34, dampingFraction: 0.78).delay(delay)) { on = true }
            }
    }
}

extension View {
    func zPanel(_ accent: Color = Z.crimson, cut: CGFloat = 0, padding: CGFloat = 15) -> some View {
        modifier(P5Panel(dark: false, shape: .card, padding: padding))
    }

    func p5DarkPanel(shape: P5Quad = .card, padding: CGFloat = 15) -> some View {
        modifier(P5Panel(dark: true, shape: shape, padding: padding))
    }

    func popIn(_ delay: Double = 0) -> some View {
        modifier(PopIn(delay: delay))
    }

    func skew(_ k: CGFloat = -0.10) -> some View {
        transformEffect(CGAffineTransform(a: 1, b: 0, c: k, d: 1, tx: 0, ty: 0))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .offset(x: configuration.isPressed ? 2.5 : 0, y: configuration.isPressed ? 2.5 : 0)
            .animation(.spring(response: 0.18, dampingFraction: 0.72), value: configuration.isPressed)
    }
}
