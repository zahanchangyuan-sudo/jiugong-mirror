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

/// 宣紙丹青 · 東方現代誌：溫潤宣紙白底、濃墨宋體／襯線字、朱砂印章、青玉與鎏金語義色。
enum Z {
    /// 宣紙暖白底色
    static let bg = Color(hex: 0xFAF7F2)
    /// 卡片純淨象牙白
    static let panel = Color(hex: 0xFFFFFF)
    /// 卡片內次要溫潤米色凹槽
    static let panel2 = Color(hex: 0xF3EFE7)
    /// 典雅細框線
    static let line = Color(hex: 0xE6DFD3)
    /// 濃墨主字色
    static let text = Color(hex: 0x1F1D1A)
    /// 印章深墨
    static let ink = Color(hex: 0x1F1D1A)
    /// 印章／深底上的白字
    static let paper = Color(hex: 0xFFFFFF)
    /// 檀灰次要文字
    static let dim = Color(hex: 0x7A7267)

    /// 主視覺強調色：朱砂紅（用於選中導航、主印章、重點按鈕）
    static let vermilion = Color(hex: 0xC83E2B)
    /// 鎏金琥珀（正／白天）
    static let ochre = Color(hex: 0xB87414)
    static let ochreSoft = Color(hex: 0xFDF5E6)
    /// 青玉翠綠（好）
    static let jade = Color(hex: 0x1B7F56)
    static let jadeSoft = Color(hex: 0xEAF5EF)
    /// 胭脂朱紅（壞）
    static let crimson = Color(hex: 0xC63737)
    static let crimsonSoft = Color(hex: 0xFCEEEE)
    /// 暮夜靛青（夜晚／輔助）
    static let indigo = Color(hex: 0x455494)
    static let indigoSoft = Color(hex: 0xF3F4FA)
    /// 青瓷藍
    static let celadon = Color(hex: 0x25788E)
    /// 檀褐
    static let sienna = Color(hex: 0x9E5A2A)
    /// 紫檀
    static let plum = Color(hex: 0x73468C)

    /// 九型人格專屬東方雅色（白底高對比、沉穩不刺眼）
    static func typeColor(_ n: Int) -> Color {
        switch Num.r9(n) {
        case 1: return celadon
        case 2: return Color(hex: 0xC24664)
        case 3: return ochre
        case 4: return plum
        case 5: return indigo
        case 6: return Color(hex: 0x3A6B7C)
        case 7: return jade
        case 8: return vermilion
        default: return Color(hex: 0x4E7D63)
        }
    }

    /// 典雅襯線標題與大數字（具書卷與命書質感，並對齊數字寬度）
    static func serif(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// 等寬表格數字字型，確保十二列數字垂直對齊
    static func numeral(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif).monospacedDigit()
    }

    static func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static func sans(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight)
    }
}

extension Verdict {
    var color: Color {
        switch self {
        case .good: return Z.jade
        case .neutral: return Z.ochre
        case .bad: return Z.crimson
        }
    }

    var softWash: Color {
        switch self {
        case .good: return Z.jadeSoft
        case .neutral: return Z.ochreSoft
        case .bad: return Z.crimsonSoft
        }
    }

    func glyph(_ lang: Lang) -> String { lang == .zh ? rawValue : mark }
}

extension Element {
    var color: Color {
        switch self {
        case .metal: return Color(hex: 0x7A7872)
        case .wood: return Z.jade
        case .water: return Z.indigo
        case .fire: return Z.vermilion
        case .earth: return Z.ochre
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

// MARK: - 宣紙微光背景

struct ZBackground: View {
    var accent: Color = Z.vermilion

    var body: some View {
        ZStack(alignment: .top) {
            Z.bg
            RadialGradient(
                colors: [accent.opacity(0.06), .clear],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 360
            )
        }
        .ignoresSafeArea()
    }
}

// MARK: - 書頁感卡片與柔和動效

struct EditorialCard: ViewModifier {
    var radius: CGFloat = 18
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(Z.panel)
                    .shadow(color: Color(hex: 0x3A2E20, alpha: 0.045), radius: 12, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Z.line, lineWidth: 1)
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
                withAnimation(.easeOut(duration: 0.30).delay(delay)) { on = true }
            }
    }
}

extension View {
    func zPanel(_ accent: Color = Z.vermilion, radius: CGFloat = 18, padding: CGFloat = 16) -> some View {
        modifier(EditorialCard(radius: radius, padding: padding))
    }

    func popIn(_ delay: Double = 0) -> some View {
        modifier(PopIn(delay: delay))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.982 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.easeOut(duration: 0.16), value: configuration.isPressed)
    }
}

/// 典雅細虛線／分隔線
struct HairlineDivider: View {
    var body: some View {
        Rectangle()
            .fill(Z.line.opacity(0.85))
            .frame(height: 0.8)
    }
}
