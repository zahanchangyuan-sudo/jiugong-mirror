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

/// 街頭高對比動漫視覺系統：絕區零螢光黃綠 × 曜墨黑 × 純白漫畫描邊 × 硬核錯位陰影。
enum Z {
    /// 絕區零標誌性螢光黃綠
    static let lime = Color(hex: 0xD4FF2A)
    static let limeDeep = Color(hex: 0xA8D600)
    static let limeBright = Color(hex: 0xE3FF66)
    /// 白底高對比深橄欖黃綠文字色（WCAG AA+ 清晰易讀）
    static let limeText = Color(hex: 0x3F6600)

    /// 畫布與卡片
    static let bg = Color(hex: 0xD4FF2A)
    static let panel = Color(hex: 0xFFFFFF)
    static let panel2 = Color(hex: 0xF3F3EC)
    static let line = Color(hex: 0xD7D7CC)
    static let track = Color(hex: 0x15161B)

    /// 絕對高對比黑白字色
    static let text = Color(hex: 0x0B0B0E)
    static let ink = Color(hex: 0x0B0B0E)
    static let ink2 = Color(hex: 0x16171E)
    static let paper = Color(hex: 0xFFFFFF)
    static let dim = Color(hex: 0x52545E)
    static let dim2 = Color(hex: 0x8A8D99)

    /// 語意與九型高亮色（無大紅色，負面語意採絕區零標誌性玫粉）
    static let yellow = Color(hex: 0xC47E00)
    static let yellowFill = Color(hex: 0xFFD600)
    static let orange = Color(hex: 0xF2540F)
    static let pink = Color(hex: 0xE62262)
    static let red = Color(hex: 0xD92B5A)
    static let cyan = Color(hex: 0x009BB8)
    static let blue = Color(hex: 0x1A5BFF)
    static let violet = Color(hex: 0x6F38F5)
    static let mint = Color(hex: 0x00A170)
    static let green = Color(hex: 0x008F3E)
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

    /// 動感壓縮斜體大數字（等寬防抖）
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
        case .bad: return Z.pink
        case .neutral: return Z.yellow
        }
    }

    /// 漫畫判定印章實心底色
    var badgeFill: Color {
        switch self {
        case .good: return Z.greenFill
        case .bad: return Z.pink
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

// MARK: - 不對稱銳利多邊形與斜切色帶（零五角形）

/// 不對稱手切漫畫四邊形（微幅張力收角，既具動勢又絕不遮擋內文）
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

// MARK: - 絕區零螢光黃綠動態斜切背景（純幾何斜帶與漫畫網點，無五角星）

struct ZBackground: View {
    var accent: Color = Z.lime

    var body: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            ZStack {
                // 絕區零螢光黃綠主底
                LinearGradient(
                    colors: [Z.lime, Z.limeDeep],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Canvas { ctx, sz in
                    // 右側中上斜切曜墨幾何塊（避開狀態列確保時鐘與電量清晰）
                    var topSlash = Path()
                    topSlash.move(to: CGPoint(x: sz.width * 0.72, y: sz.height * 0.08))
                    topSlash.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.14))
                    topSlash.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.28))
                    topSlash.addLine(to: CGPoint(x: sz.width * 0.56, y: sz.height * 0.17))
                    topSlash.closeSubpath()
                    ctx.fill(topSlash, with: .color(Z.ink))

                    // 貼合斜切塊的純白動感速度線
                    var streak = Path()
                    streak.move(to: CGPoint(x: sz.width * 0.68, y: sz.height * 0.095))
                    streak.addLine(to: CGPoint(x: sz.width * 0.70, y: sz.height * 0.098))
                    streak.addLine(to: CGPoint(x: sz.width * 0.535, y: sz.height * 0.18))
                    streak.addLine(to: CGPoint(x: sz.width * 0.515, y: sz.height * 0.174))
                    streak.closeSubpath()
                    ctx.fill(streak, with: .color(Z.paper.opacity(0.65)))

                    // 中段柔和對角切帶
                    var midBand = Path()
                    midBand.move(to: CGPoint(x: 0, y: sz.height * 0.36))
                    midBand.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.24))
                    midBand.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.45))
                    midBand.addLine(to: CGPoint(x: 0, y: sz.height * 0.57))
                    midBand.closeSubpath()
                    ctx.fill(midBand, with: .color(Color.black.opacity(0.06)))

                    // 底部斜切曜墨塊（托起導航底欄）
                    var botSlash = Path()
                    botSlash.move(to: CGPoint(x: 0, y: sz.height * 0.85))
                    botSlash.addLine(to: CGPoint(x: sz.width, y: sz.height * 0.78))
                    botSlash.addLine(to: CGPoint(x: sz.width, y: sz.height))
                    botSlash.addLine(to: CGPoint(x: 0, y: sz.height))
                    botSlash.closeSubpath()
                    ctx.fill(botSlash, with: .color(Z.ink.opacity(0.95)))

                    // 街頭漫畫網點（左上角漸隱）
                    let sp: CGFloat = 14
                    let cols = Int(sz.width / sp) + 1
                    let rows = Int(sz.height * 0.34 / sp) + 1
                    for r in 0..<rows {
                        for c in 0..<cols {
                            let x = CGFloat(c) * sp + (r % 2 == 0 ? 0 : sp * 0.5)
                            let y = CGFloat(r) * sp
                            let t = max(0, (1 - x / sz.width) * 0.7 + (1 - y / (sz.height * 0.34)) * 0.5 - 0.35)
                            let rad = sp * 0.20 * t * t
                            if rad < 0.7 { continue }
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x - rad, y: y - rad, width: rad * 2, height: rad * 2)),
                                with: .color(Color.black.opacity(0.11))
                            )
                        }
                    }
                }
                .drawingGroup()
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }
}

// MARK: - 雙重描邊漫畫卡片（硬核黑影 ＋ 等寬白外框 ＋ 曜墨框 ＋ 銳白內頁）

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
    func zPanel(_ accent: Color = Z.lime, cut: CGFloat = 0, padding: CGFloat = 15) -> some View {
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
