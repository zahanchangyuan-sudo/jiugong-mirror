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

/// 畫廊白 × 連續超橢圓 × 微光質感：借鏡 Cult UI、Aceternity UI、Motion Primitives 與 Animate UI 的極簡現代美學。
enum Z {
    /// 澄淨瓷白畫布底色
    static let bg = Color(hex: 0xF6F7FA)
    /// 分段軌道與輕凹槽底色
    static let track = Color(hex: 0xECEEF3)
    /// 純白浮面卡片
    static let panel = Color(hex: 0xFFFFFF)
    /// 卡片內柔和凹槽／輸入底
    static let panel2 = Color(hex: 0xF4F5F8)
    /// 極細建築髮絲線
    static let line = Color(hex: 0xE7E9F0)
    /// 絲絨曜墨主字
    static let text = Color(hex: 0x0F1117)
    /// 焦點曜墨實心底
    static let ink = Color(hex: 0x131620)
    /// 深底白字
    static let paper = Color(hex: 0xFFFFFF)
    /// 冷岩次要灰字
    static let dim = Color(hex: 0x6B7280)
    /// 靜謐輔助灰字
    static let dim2 = Color(hex: 0x9CA3AF)

    /// 品牌微點綴色（僅用於 13 號徽記呼應）
    static let lime = Color(hex: 0xC8F526)

    /// 精準克制的現代信號色系
    static let yellow = Color(hex: 0xC97A00)
    static let yellowFill = Color(hex: 0xF59E0B)
    static let yellowSoft = Color(hex: 0xFFFBEB)

    static let orange = Color(hex: 0xEA580C)
    static let pink = Color(hex: 0xE11D48)
    static let pinkSoft = Color(hex: 0xFFF1F2)

    static let red = Color(hex: 0xDC2626)
    static let cyan = Color(hex: 0x0284C7)
    static let blue = Color(hex: 0x3B5BDB)
    static let violet = Color(hex: 0x6366F1)
    static let mint = Color(hex: 0x0D9488)

    static let green = Color(hex: 0x0D9468)
    static let greenFill = Color(hex: 0x10B981)
    static let greenSoft = Color(hex: 0xECFDF5)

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

    /// 雕塑感圓體等寬數字（乾淨平衡、絕不傾斜擁擠）
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }

    static func condensed(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .rounded).monospacedDigit()
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced).monospacedDigit()
    }

    static func heavy(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold)
    }
}

extension Verdict {
    /// 主色調（高對比、克制不刺眼）
    var color: Color {
        switch self {
        case .good: return Z.green
        case .bad: return Z.pink
        case .neutral: return Z.yellow
        }
    }

    /// 柔光膠囊背景（Cult UI Halo Tint）
    var softFill: Color {
        switch self {
        case .good: return Z.greenSoft
        case .bad: return Z.pinkSoft
        case .neutral: return Z.yellowSoft
        }
    }

    /// 徽章實心色塊底色
    var badgeFill: Color {
        switch self {
        case .good: return Z.green
        case .bad: return Z.pink
        case .neutral: return Z.yellowFill
        }
    }

    var badgeText: Color {
        Z.paper
    }

    func glyph(_ lang: Lang) -> String { lang == .zh ? rawValue : mark }
}

extension Element {
    var color: Color {
        switch self {
        case .metal: return Color(hex: 0x64748B)
        case .wood: return Z.mint
        case .water: return Z.blue
        case .fire: return Z.orange
        case .earth: return Color(hex: 0xB47A1E)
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

// MARK: - 輕量柔光極光背景（Aceternity Aurora / React Bits Ambient Glow）

struct ZBackground: View {
    var accent: Color = Z.blue

    var body: some View {
        GeometryReader { g in
            ZStack {
                Z.bg

                // 右上柔光暈
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.085), accent.opacity(0.0)],
                            center: .center,
                            startRadius: 10,
                            endRadius: g.size.width * 0.62
                        )
                    )
                    .frame(width: g.size.width * 1.24, height: g.size.width * 1.24)
                    .position(x: g.size.width * 0.88, y: g.size.height * 0.06)

                // 左上冷珠光暈
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Z.violet.opacity(0.055), Z.violet.opacity(0.0)],
                            center: .center,
                            startRadius: 8,
                            endRadius: g.size.width * 0.52
                        )
                    )
                    .frame(width: g.size.width * 1.04, height: g.size.width * 1.04)
                    .position(x: g.size.width * 0.12, y: g.size.height * 0.14)
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - 畫廊級連續超橢圓卡片（Cult UI Clean Surface）與 Motion Primitives 物理動效

struct ZPanel: ViewModifier {
    var accent: Color = Z.ink
    var radius: CGFloat = 22
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                shape
                    .fill(Z.panel)
                    .shadow(color: Color.black.opacity(0.042), radius: 18, x: 0, y: 8)
                    .shadow(color: Color.black.opacity(0.022), radius: 3, x: 0, y: 1)
            )
            .overlay(
                shape
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.black.opacity(0.055)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.9
                    )
                    .allowsHitTesting(false)
            )
            .overlay(
                shape
                    .stroke(Color.black.opacity(0.045), lineWidth: 0.75)
                    .allowsHitTesting(false)
            )
    }
}

struct PopIn: ViewModifier {
    var delay: Double = 0
    @State private var on = false

    func body(content: Content) -> some View {
        content
            .opacity(on ? 1 : 0)
            .offset(y: on ? 0 : 10)
            .onAppear {
                withAnimation(.spring(response: 0.40, dampingFraction: 0.88).delay(delay)) { on = true }
            }
    }
}

extension View {
    func zPanel(_ accent: Color = Z.ink, cut: CGFloat = 22, padding: CGFloat = 16) -> some View {
        modifier(ZPanel(accent: accent, radius: cut, padding: padding))
    }

    func popIn(_ delay: Double = 0) -> some View {
        modifier(PopIn(delay: delay))
    }

    func skew(_ k: CGFloat = 0) -> some View {
        self
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.976 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.78), value: configuration.isPressed)
    }
}
