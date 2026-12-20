import Foundation
import SwiftUI
import JiugongCore

// MARK: - Persona 5 標題與斜切標籤

struct SkewTag: View {
    let text: String
    var bg: Color = Z.ink
    var fg: Color? = nil
    var size: CGFloat = 11

    var body: some View {
        let autoFG: Color = {
            if let fg = fg { return fg }
            if bg == Z.paper || bg == Z.panel2 || bg == Z.yellowFill { return Z.ink }
            return Z.paper
        }()
        Text(text)
            .font(.system(size: size, weight: .black))
            .foregroundColor(autoFG)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 10)
            .padding(.vertical, 3.5)
            .background(P5Slant(slant: 5).fill(bg))
            .overlay(P5Slant(slant: 5).stroke(bg == Z.ink ? Z.paper : Z.ink, lineWidth: 1.2))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// P5 高對比漫畫標籤（供卡片分類與九型標籤使用）
struct HaloBadge: View {
    let text: String
    var color: Color = Z.crimson
    var size: CGFloat = 11

    var body: some View {
        let isLight = (color == Z.yellowFill)
        Text(text)
            .font(.system(size: size, weight: .black))
            .foregroundColor(isLight ? Z.ink : Z.paper)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 10)
            .padding(.vertical, 3.5)
            .background(
                ZStack {
                    P5Slant(slant: 5).fill(Z.ink).offset(x: 2, y: 2)
                    P5Slant(slant: 5).fill(color)
                    P5Slant(slant: 5).stroke(Z.ink, lineWidth: 1.3)
                }
            )
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.crimson
    var onRedBackground: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            P5Star()
                .fill(onRedBackground ? Z.paper : accent)
                .frame(width: 14, height: 14)
                .rotationEffect(.degrees(-12))
            Text(title)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(onRedBackground ? Z.paper : Z.text)
                .shadow(color: onRedBackground ? Z.ink : .clear, radius: 0, x: 2, y: 2)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let badge = badge, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(onRedBackground ? Z.paper.opacity(0.88) : Z.dim)
            }
        }
    }
}

/// Persona 5 怪盜預告信風格主標題銘牌（微傾曜墨底＋粗白漫畫框＋硬核底影）
struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var accent: Color = Z.crimson

    var body: some View {
        let first = title.prefix(1)
        let rest = title.dropFirst()
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                HStack(spacing: 2) {
                    Text(String(first))
                        .font(.system(size: 31, weight: .black))
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 1)
                        .background(P5Slant(slant: 4).fill(Z.crimson))
                        .rotationEffect(.degrees(-5))
                    Text(String(rest))
                        .font(.system(size: 28, weight: .black))
                        .tracking(0.5)
                        .foregroundColor(Z.paper)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background {
                    ZStack {
                        P5Quad.banner.fill(Z.ink).offset(x: 4, y: 4)
                        P5Quad.banner.fill(Z.paper).offset(x: 2, y: 2)
                        P5Quad.banner.fill(Z.ink)
                        P5Quad.banner.stroke(Z.paper, lineWidth: 2.2)
                    }
                }
                .rotationEffect(.degrees(-1.6))

                Spacer(minLength: 0)
            }

            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 11.5, weight: .black))
                    .foregroundColor(Z.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(
                        ZStack {
                            P5Slant(slant: 5).fill(Z.ink).offset(x: 2.5, y: 2.5)
                            P5Slant(slant: 5).fill(Z.paper)
                            P5Slant(slant: 5).stroke(Z.ink, lineWidth: 1.6)
                        }
                    )
                    .padding(.leading, 4)
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 2)
    }
}

// MARK: - 表單與按鈕（Persona 5 預告信按鈕與銳利輸入框）

struct ZButton: View {
    let title: String
    var color: Color = Z.ink
    var icon: String = "chevron.right.2"
    let action: () -> Void

    var body: some View {
        let isCrimson = (color == Z.crimson || color == Z.red || color == Z.pink)
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 12) {
                P5Star()
                    .fill(isCrimson ? Z.paper : Z.crimsonBright)
                    .frame(width: 16, height: 16)
                    .rotationEffect(.degrees(-12))
                Text(title)
                    .font(.system(size: 18, weight: .black))
                    .tracking(0.6)
                    .skew(-0.08)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .black))
            }
            .foregroundColor(Z.paper)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background {
                ZStack {
                    P5Quad.banner.fill(Z.ink).offset(x: 5, y: 5)
                    P5Quad.banner.fill(Z.paper).offset(x: 2, y: 2)
                    P5Quad.banner.fill(color)
                    P5Quad.banner.stroke(Z.paper, lineWidth: 2.4)
                }
            }
            .rotationEffect(.degrees(-0.8))
        }
        .buttonStyle(PressStyle())
    }
}

struct ZTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "person.crop.square.fill"
    var accent: Color = Z.crimson

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(Z.crimson)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.75)))
                .font(.system(size: 15.5, weight: .bold))
                .foregroundColor(Z.text)
                .tint(Z.crimson)
                .submitLabel(.done)
                .onSubmit { dismissKeyboard() }
            if !text.isEmpty {
                Button {
                    Haptics.tap()
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Z.ink.opacity(0.65))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(P5Quad.card.fill(Z.panel2))
        .overlay(P5Quad.card.stroke(Z.ink, lineWidth: 2))
        .colorScheme(.light)
    }
}

struct BirthWheel: View {
    @Binding var date: Date
    var lang: Lang = .zh

    private var range: ClosedRange<Date> {
        let cal = Calendar(identifier: .gregorian)
        let a = cal.date(from: DateComponents(year: 1900, month: 1, day: 1)) ?? Date.distantPast
        let b = cal.date(from: DateComponents(year: 2100, month: 12, day: 31)) ?? Date.distantFuture
        return a...b
    }

    var body: some View {
        DatePicker("", selection: $date, in: range, displayedComponents: .date)
            .datePickerStyle(.wheel)
            .labelsHidden()
            .environment(\.locale, lang.locale)
            .environment(\.calendar, Calendar(identifier: .gregorian))
            .colorScheme(.light)
            .frame(maxWidth: .infinity)
            .background(P5Quad.card.fill(Z.panel2))
            .overlay(P5Quad.card.stroke(Z.ink, lineWidth: 2))
    }
}

struct CloseButton: View {
    var icon = "xmark"
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 38, height: 38)
                .background {
                    ZStack {
                        P5Slant(slant: 5).fill(Z.ink).offset(x: 3, y: 3)
                        P5Slant(slant: 5).fill(Z.ink)
                        P5Slant(slant: 5).stroke(Z.paper, lineWidth: 2.2)
                    }
                }
                .rotationEffect(.degrees(-3))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 自適應關鍵詞標籤流（P5 漫畫斜切標籤，防長外語溢出）

struct FlowLayout: Layout {
    var spacing: CGFloat = 7

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, width: CGFloat = 0
        for s in subviews {
            let raw = s.sizeThatFits(.unspecified)
            let sz = raw.width > maxW ? s.sizeThatFits(ProposedViewSize(width: maxW, height: nil)) : raw
            if x > 0 && x + sz.width > maxW {
                x = 0
                y += rowH + spacing
                rowH = 0
            }
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
            width = max(width, x - spacing)
        }
        return CGSize(width: proposal.width ?? width, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for s in subviews {
            let raw = s.sizeThatFits(.unspecified)
            let sz = raw.width > bounds.width ? s.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil)) : raw
            if x > bounds.minX && x + sz.width > bounds.maxX {
                x = bounds.minX
                y += rowH + spacing
                rowH = 0
            }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(sz))
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
    }
}

struct KeywordChips: View {
    let words: [String]
    var color: Color = Z.crimson

    var body: some View {
        let primaryFill = (color == Z.yellowFill) ? Z.ink : color
        FlowLayout(spacing: 7) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let primary = i < 3
                Text(w)
                    .font(.system(size: 12.5, weight: primary ? .black : .bold))
                    .foregroundColor(primary ? Z.paper : Z.text)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5.5)
                    .background(
                        P5Slant(slant: 4.5).fill(primary ? primaryFill : Z.panel2)
                    )
                    .overlay(
                        P5Slant(slant: 4.5).stroke(Z.ink, lineWidth: primary ? 1.5 : 1.2)
                    )
            }
        }
    }
}

// MARK: - 頁面容器

struct ScreenScaffold<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 118)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 底欄專屬 P5 銳利向量圖標（統一粗筆畫，運程無左右兩點）

struct ZTabGlyph: View {
    let index: Int
    let color: Color
    var active: Bool = false

    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width
            let h = sz.height
            let cx = w * 0.5
            let cy = h * 0.5
            let lw: CGFloat = active ? 2.1 : 1.85
            let strokeStyle = StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round)

            switch index {
            case 0:
                // 今日：怪盜太陽星芒
                let rCore: CGFloat = 3.6
                ctx.fill(Path(ellipseIn: CGRect(x: cx - rCore, y: cy - rCore, width: rCore * 2, height: rCore * 2)),
                         with: .color(color))
                for k in 0..<8 {
                    let a = Double(k) * (.pi / 4)
                    let r0: CGFloat = 5.9
                    let r1: CGFloat = 8.4
                    var ray = Path()
                    ray.move(to: CGPoint(x: cx + CGFloat(cos(a)) * r0, y: cy + CGFloat(sin(a)) * r0))
                    ray.addLine(to: CGPoint(x: cx + CGFloat(cos(a)) * r1, y: cy + CGFloat(sin(a)) * r1))
                    ctx.stroke(ray, with: .color(color), style: strokeStyle)
                }

            case 1:
                // 命盤：三層銳利疊盤
                var top = Path()
                top.move(to: CGPoint(x: cx, y: 2.0))
                top.addLine(to: CGPoint(x: w - 2.0, y: 6.4))
                top.addLine(to: CGPoint(x: cx, y: 10.8))
                top.addLine(to: CGPoint(x: 2.0, y: 6.4))
                top.closeSubpath()
                ctx.fill(top, with: .color(color))

                for dy in [CGFloat(3.3), CGFloat(6.5)] {
                    var layer = Path()
                    layer.move(to: CGPoint(x: 2.4, y: 6.4 + dy))
                    layer.addLine(to: CGPoint(x: cx, y: 10.6 + dy))
                    layer.addLine(to: CGPoint(x: w - 2.4, y: 6.4 + dy))
                    ctx.stroke(layer, with: .color(color), style: strokeStyle)
                }

            case 2:
                // 運程：純淨雙豎軌＋中央區間塊（完全無左右兩點）
                var leftRail = Path()
                leftRail.move(to: CGPoint(x: 3.3, y: 2.6))
                leftRail.addLine(to: CGPoint(x: 3.3, y: h - 2.6))
                ctx.stroke(leftRail, with: .color(color), style: strokeStyle)

                var rightRail = Path()
                rightRail.move(to: CGPoint(x: w - 3.3, y: 2.6))
                rightRail.addLine(to: CGPoint(x: w - 3.3, y: h - 2.6))
                ctx.stroke(rightRail, with: .color(color), style: strokeStyle)

                let pillRect = CGRect(x: 6.0, y: cy - 2.7, width: w - 12.0, height: 5.4)
                ctx.fill(Path(roundedRect: pillRect, cornerRadius: 1.6), with: .color(color))

            case 3:
                // 合盤：交契雙環
                let r: CGFloat = 5.0
                let leftCircle = CGRect(x: cx - 3.0 - r, y: cy - r, width: r * 2, height: r * 2)
                let rightCircle = CGRect(x: cx + 3.0 - r, y: cy - r, width: r * 2, height: r * 2)
                ctx.stroke(Path(ellipseIn: leftCircle), with: .color(color), style: strokeStyle)
                ctx.stroke(Path(ellipseIn: rightCircle), with: .color(color), style: strokeStyle)

            default:
                // 設定：三軌戰術推桿
                let ys: [CGFloat] = [4.3, 9.5, 14.7]
                let knobs: [CGFloat] = [6.6, 12.8, 8.0]
                for i in 0..<3 {
                    let y = ys[i]
                    let kx = knobs[i]
                    var l1 = Path()
                    l1.move(to: CGPoint(x: 2.2, y: y))
                    l1.addLine(to: CGPoint(x: kx - 2.4, y: y))
                    ctx.stroke(l1, with: .color(color), style: strokeStyle)

                    var l2 = Path()
                    l2.move(to: CGPoint(x: kx + 2.4, y: y))
                    l2.addLine(to: CGPoint(x: w - 2.2, y: y))
                    ctx.stroke(l2, with: .color(color), style: strokeStyle)

                    let kr = CGRect(x: kx - 1.8, y: y - 2.2, width: 3.6, height: 4.4)
                    ctx.fill(Path(roundedRect: kr, cornerRadius: 0.9), with: .color(color))
                }
            }
        }
        .frame(width: 19, height: 19)
    }
}

// MARK: - 註冊頁怪盜星盤徽記（P5 緋紅 × 曜墨 × 純白）

struct DialCrest: View {
    var size: CGFloat = 100

    var body: some View {
        ZStack {
            P5Star()
                .fill(Z.ink)
                .frame(width: size * 1.04, height: size * 1.04)
                .rotationEffect(.degrees(-8))
                .offset(x: 5, y: 5)

            P5Star()
                .fill(Z.paper)
                .frame(width: size * 1.02, height: size * 1.02)
                .rotationEffect(.degrees(-8))

            P5Star()
                .fill(Z.ink)
                .frame(width: size * 0.88, height: size * 0.88)
                .rotationEffect(.degrees(-8))

            P5Star()
                .fill(Z.crimson)
                .frame(width: size * 0.56, height: size * 0.56)
                .rotationEffect(.degrees(12))

            Text("M")
                .font(Z.display(size * 0.38))
                .foregroundColor(Z.paper)
                .shadow(color: Z.ink, radius: 0, x: 2.5, y: 2.5)
        }
        .frame(width: size, height: size)
    }
}
