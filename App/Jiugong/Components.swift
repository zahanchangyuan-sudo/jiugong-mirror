import Foundation
import SwiftUI
import JiugongCore

// MARK: - 標題與斜切標籤（無五角星，絕區零螢光黃綠 × 曜墨 × 純白）

struct SkewTag: View {
    let text: String
    var bg: Color = Z.ink
    var fg: Color? = nil
    var size: CGFloat = 11

    var body: some View {
        let autoFG: Color = {
            if let fg = fg { return fg }
            if bg == Z.paper || bg == Z.panel2 || bg == Z.yellowFill || bg == Z.lime || bg == Z.limeBright { return Z.ink }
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

/// 高對比斜切漫畫標籤（供卡片分類與九型標籤使用）
struct HaloBadge: View {
    let text: String
    var color: Color = Z.lime
    var size: CGFloat = 11

    var body: some View {
        let isLight = (color == Z.yellowFill || color == Z.lime || color == Z.limeBright)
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
    var accent: Color = Z.lime
    var onRedBackground: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            P5Slant(slant: 3)
                .fill(onRedBackground ? Z.ink : (accent == Z.lime ? Z.lime : accent))
                .frame(width: 9, height: 15)
                .overlay(P5Slant(slant: 3).stroke(onRedBackground ? Z.paper : Z.ink, lineWidth: onRedBackground ? 1.2 : 1.4))
            Text(title)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(onRedBackground ? Z.ink : Z.text)
                .shadow(color: onRedBackground ? Z.paper.opacity(0.65) : .clear, radius: 0, x: 1.5, y: 1.5)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let badge = badge, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(onRedBackground ? Z.ink.opacity(0.78) : Z.dim)
            }
        }
    }
}

/// 漫畫預告信風格主標題銘牌（微傾曜墨底＋螢光黃綠首字標＋粗白漫畫框）
struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var accent: Color = Z.lime

    var body: some View {
        let first = title.prefix(1)
        let rest = title.dropFirst()
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                HStack(spacing: 4) {
                    Text(String(first))
                        .font(.system(size: 30, weight: .black))
                        .foregroundColor(Z.ink)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 1)
                        .background(P5Slant(slant: 4).fill(Z.lime))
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

// MARK: - 表單與按鈕

struct ZButton: View {
    let title: String
    var color: Color = Z.ink
    var icon: String = "chevron.right.2"
    let action: () -> Void

    var body: some View {
        let isLight = (color == Z.lime || color == Z.limeBright || color == Z.yellowFill)
        let fg: Color = isLight ? Z.ink : Z.paper
        let strokeColor: Color = isLight ? Z.ink : Z.paper
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 12) {
                P5Slant(slant: 3.5)
                    .fill(isLight ? Z.ink : Z.lime)
                    .frame(width: 8, height: 18)
                Text(title)
                    .font(.system(size: 18, weight: .black))
                    .tracking(0.6)
                    .skew(-0.08)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .black))
            }
            .foregroundColor(fg)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background {
                ZStack {
                    P5Quad.banner.fill(Z.ink).offset(x: 5, y: 5)
                    P5Quad.banner.fill(Z.paper).offset(x: 2, y: 2)
                    P5Quad.banner.fill(color)
                    P5Quad.banner.stroke(strokeColor, lineWidth: 2.4)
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
    var accent: Color = Z.ink

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(Z.limeText)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.75)))
                .font(.system(size: 15.5, weight: .bold))
                .foregroundColor(Z.text)
                .tint(Z.ink)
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

// MARK: - 自適應關鍵詞標籤流（斜切漫畫標籤，防長外語溢出）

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
    var color: Color = Z.lime

    var body: some View {
        let isLightFill = (color == Z.yellowFill || color == Z.lime || color == Z.limeBright)
        FlowLayout(spacing: 7) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let primary = i < 3
                Text(w)
                    .font(.system(size: 12.5, weight: primary ? .black : .bold))
                    .foregroundColor(primary ? (isLightFill ? Z.ink : Z.paper) : Z.text)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5.5)
                    .background(
                        P5Slant(slant: 4.5).fill(primary ? color : Z.panel2)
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

// MARK: - 底欄專屬銳利向量圖標（統一粗筆畫，運程無左右兩點）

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
                // 今日：太陽星芒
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

// MARK: - 註冊頁空洞星芒白晝盤徽記（與 13 號 App 圖標完全呼應，無五角星）

struct DialCrest: View {
    var size: CGFloat = 100

    private func star4(center c: CGPoint, outer: CGFloat, inner: CGFloat) -> Path {
        var p = Path()
        for i in 0..<8 {
            let a = -Double.pi / 2 + Double(i) * (.pi / 4)
            let r = (i % 2 == 0) ? outer : inner
            let pt = CGPoint(x: c.x + CGFloat(cos(a)) * r, y: c.y + CGFloat(sin(a)) * r)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }

    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2 - 1.5, y: sz.height / 2 - 1.5)
            let r = min(sz.width, sz.height) / 2 - 5

            // 曜墨錯位硬影
            let shRect = CGRect(x: c.x - r + 4.5, y: c.y - r + 4.5, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: shRect), with: .color(Z.ink))

            // 純白錶盤與曜墨粗框
            let outerRect = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: outerRect), with: .color(Z.panel))
            ctx.stroke(Path(ellipseIn: outerRect), with: .color(Z.ink), lineWidth: r * 0.075)

            // 內精密細環
            let ringR = r * 0.80
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - ringR, y: c.y - ringR, width: ringR * 2, height: ringR * 2)),
                       with: .color(Z.line), lineWidth: 1.0)

            // 十二宮方位刻度
            for k in 0..<12 {
                let a = -Double.pi / 2 + Double(k) * (.pi / 6)
                let cardinal = (k % 3 == 0)
                let r0 = r * (cardinal ? 0.75 : 0.81)
                let r1 = r * 0.90
                var tick = Path()
                tick.move(to: CGPoint(x: c.x + CGFloat(cos(a)) * r0, y: c.y + CGFloat(sin(a)) * r0))
                tick.addLine(to: CGPoint(x: c.x + CGFloat(cos(a)) * r1, y: c.y + CGFloat(sin(a)) * r1))
                ctx.stroke(tick, with: .color(Z.ink),
                           style: StrokeStyle(lineWidth: cardinal ? r * 0.056 : r * 0.034, lineCap: .round))
            }

            // 絕區零空洞四角星芒（玫粉故障錯位＋曜墨外星＋螢光黃綠內星＋軸心點）
            let sOut = r * 0.63
            let sIn = r * 0.19
            ctx.fill(star4(center: CGPoint(x: c.x + r * 0.055, y: c.y + r * 0.055), outer: sOut, inner: sIn),
                     with: .color(Z.pink))
            ctx.fill(star4(center: c, outer: sOut, inner: sIn), with: .color(Z.ink))
            ctx.fill(star4(center: c, outer: r * 0.35, inner: r * 0.108), with: .color(Z.lime))
            let pr = r * 0.045
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - pr, y: c.y - pr, width: pr * 2, height: pr * 2)),
                     with: .color(Z.ink))
        }
        .frame(width: size, height: size)
    }
}
