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

/// 絕區零（ZZZ）新艾利都明亮機能風：暖灰街頭底、純白切角硬影卡片、碳黑墨框、螢光電綠與霓虹信號色塊。
enum Z {
    /// 新艾利都淺暖灰底色
    static let bg = Color(hex: 0xECEBE4)
    /// 純白主卡片
    static let panel = Color(hex: 0xFFFFFF)
    /// 卡片內次要凹槽底
    static let panel2 = Color(hex: 0xF3F2EC)
    /// 結構框線
    static let line = Color(hex: 0xD6D5CC)
    /// 碳黑主文字
    static let text = Color(hex: 0x16171C)
    /// 色塊與深色導航碳黑
    static let ink = Color(hex: 0x16171C)
    /// 深底白字
    static let paper = Color(hex: 0xFFFFFF)
    /// 機能灰字
    static let dim = Color(hex: 0x6E707C)

    /// 絕區零標誌螢光電綠（只作實心色塊底，絕不作白底文字色）
    static let lime = Color(hex: 0xD4FF2A)
    static let yellow = Color(hex: 0xE69900)
    static let yellowFill = Color(hex: 0xF7B518)
    static let orange = Color(hex: 0xFF5A1A)
    static let pink = Color(hex: 0xF0266F)
    static let red = Color(hex: 0xE02D3C)
    static let cyan = Color(hex: 0x00A3BF)
    static let blue = Color(hex: 0x2962F6)
    static let violet = Color(hex: 0x7C3AED)
    static let mint = Color(hex: 0x10A878)
    static let green = Color(hex: 0x189E4A)
    static let greenFill = Color(hex: 0x24C45E)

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

    /// 絕區零壓縮粗斜體大數字（支援等寬數字對齊）
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed).italic()
    }

    /// 等寬壓縮斜體數字（讓十二宮列表右側數字垂直對齊不參差）
    static func displayMono(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black).width(.compressed).italic().monospacedDigit()
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func heavy(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black)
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
        case .metal: return Color(hex: 0x7C7E8C)
        case .wood: return Z.mint
        case .water: return Z.blue
        case .fire: return Z.orange
        case .earth: return Color(hex: 0xBA8424)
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

// MARK: - 絕區零幾何切角與平行四邊形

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

// MARK: - 機能網點與警示斜紋

struct HalftoneField: View {
    var color: Color = Z.ink.opacity(0.048)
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
    var accent: Color = Z.lime

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .topLeading) {
                Z.bg
                Parallelogram(slant: g.size.height * 0.26)
                    .fill(LinearGradient(colors: [accent.opacity(0.11), accent.opacity(0.0)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: g.size.width * 0.56)
                    .offset(x: g.size.width * 0.52)
                HalftoneField(color: Z.ink.opacity(0.042), spacing: 12)
                    .frame(width: g.size.width, height: g.size.height * 0.28)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - 絕區零硬邊切角卡片（俐落雙段頂標 ＋ 漫畫式硬偏移陰影）

struct ZPanel: ViewModifier {
    var accent: Color = Z.lime
    var cut: CGFloat = 16
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                ZStack {
                    CutCornerShape.zzz(cut)
                        .fill(Color.black.opacity(0.075))
                        .offset(x: 2.5, y: 3)
                    CutCornerShape.zzz(cut)
                        .fill(Z.panel)
                }
            )
            .overlay(CutCornerShape.zzz(cut).stroke(Z.ink.opacity(0.16), lineWidth: 1.25))
            .overlay(alignment: .topLeading) {
                HStack(spacing: 3) {
                    Rectangle().fill(accent).frame(width: 30, height: 4)
                    Rectangle().fill(Z.ink).frame(width: 7, height: 4)
                }
            }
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
                withAnimation(.spring(response: 0.40, dampingFraction: 0.78).delay(delay)) { on = true }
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

    func skew(_ k: CGFloat = -0.15) -> some View {
        transformEffect(CGAffineTransform(a: 1, b: 0, c: k, d: 1, tx: 0, ty: 0))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .offset(x: configuration.isPressed ? 1.5 : 0, y: configuration.isPressed ? 2 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: configuration.isPressed)
    }
}
