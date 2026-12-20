import Foundation
import SwiftUI
import JiugongCore

// MARK: - 標籤與標題（Cult UI Halo Badge × 極簡編輯部排版）

struct SkewTag: View {
    let text: String
    var bg: Color = Z.lime
    var fg: Color? = nil
    var size: CGFloat = 11

    var body: some View {
        let autoFG: Color = {
            if let fg = fg { return fg }
            if bg == Z.ink || bg == Z.pink || bg == Z.violet || bg == Z.blue || bg == Z.red || bg == Z.green || bg == Z.greenFill || bg == Z.cyan || bg == Z.mint || bg == Z.orange {
                return Z.paper
            }
            return Z.ink
        }()
        let shape = Parallelogram(slant: 4.5)
        Text(text)
            .font(.system(size: size, weight: .black))
            .tracking(0.2)
            .foregroundColor(autoFG)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 10)
            .padding(.vertical, 3.5)
            .background(shape.fill(bg))
            .overlay(shape.stroke(Z.ink.opacity(autoFG == Z.ink ? 0.12 : 0), lineWidth: 0.8))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// 輕量光暈標籤（Cult UI Halo Badge：低飽和柔光底＋同色細邊＋高對比字，避免色塊轟炸）
struct HaloBadge: View {
    let text: String
    var color: Color = Z.ink
    var size: CGFloat = 11

    var body: some View {
        let isLime = (color == Z.lime)
        let shape = Parallelogram(slant: 4)
        Text(text)
            .font(.system(size: size, weight: .heavy))
            .foregroundColor(isLime ? Z.ink : color)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 9.5)
            .padding(.vertical, 3.5)
            .background(shape.fill(isLime ? Z.lime : color.opacity(0.10)))
            .overlay(shape.stroke(isLime ? Z.ink.opacity(0.14) : color.opacity(0.24), lineWidth: 0.9))
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.lime

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Circle()
                .fill(accent == Z.lime ? Z.ink : accent)
                .frame(width: 6, height: 6)
            Text(title)
                .font(.system(size: 15.5, weight: .black))
                .tracking(-0.2)
                .foregroundColor(Z.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let badge = badge, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Z.dim)
            }
        }
    }
}

/// 頁面頂部主標題：純粹字體排印張力，無多餘裝飾塊。
struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var accent: Color = Z.lime

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title)
                    .font(.system(size: 30, weight: .black))
                    .tracking(-0.5)
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            }
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 2)
    }
}

// MARK: - 表單與按鈕元件（Cult UI Texture Button & Halo Input）

struct ZButton: View {
    let title: String
    var color: Color = Z.lime
    var icon: String = "arrow.right"
    let action: () -> Void

    var body: some View {
        let darkText = (color == Z.lime || color == Z.yellow || color == Z.yellowFill)
        let outer = CutCornerShape.zzz(15)
        let inner = CutCornerShape.zzz(12.5)
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 17.5, weight: .black))
                    .tracking(-0.2)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .black))
                    .frame(width: 28, height: 28)
                    .background(
                        CutCornerShape.zzz(7)
                            .fill(darkText ? Z.ink.opacity(0.08) : Color.white.opacity(0.16))
                    )
            }
            .foregroundColor(darkText ? Z.ink : Z.paper)
            .padding(.horizontal, 18)
            .padding(.vertical, 12.5)
            .background(
                inner
                    .fill(color)
                    .overlay(
                        inner.fill(
                            LinearGradient(colors: [Color.white.opacity(darkText ? 0.38 : 0.18), .clear],
                                           startPoint: .top, endPoint: .center)
                        )
                    )
                    .overlay(inner.stroke(Z.ink.opacity(darkText ? 0.14 : 0.08), lineWidth: 0.9))
            )
            .padding(2.5)
            .background(
                outer
                    .fill(Z.bezel.opacity(0.85))
                    .shadow(color: Color.black.opacity(0.08), radius: 14, y: 5)
                    .shadow(color: Color.black.opacity(0.03), radius: 2, y: 1)
            )
            .overlay(outer.stroke(Z.ink.opacity(0.09), lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

struct ZTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "person.crop.square.fill"
    var accent: Color = Z.green

    var body: some View {
        let shape = CutCornerShape.zzz(10)
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Z.dim)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.75)))
                .font(.system(size: 15.5, weight: .semibold))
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
                        .font(.system(size: 15.5))
                        .foregroundColor(Z.dim.opacity(0.65))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11.5)
        .background(shape.fill(Z.panel2))
        .overlay(shape.stroke(Z.ink.opacity(0.08), lineWidth: 1))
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
        let shape = CutCornerShape.zzz(12)
        DatePicker("", selection: $date, in: range, displayedComponents: .date)
            .datePickerStyle(.wheel)
            .labelsHidden()
            .environment(\.locale, lang.locale)
            .environment(\.calendar, Calendar(identifier: .gregorian))
            .colorScheme(.light)
            .frame(maxWidth: .infinity)
            .background(shape.fill(Z.panel2))
            .overlay(shape.stroke(Z.ink.opacity(0.08), lineWidth: 1))
    }
}

struct CloseButton: View {
    var icon = "xmark"
    let action: () -> Void

    var body: some View {
        let shape = CutCornerShape(tl: 0, tr: 10, br: 0, bl: 10)
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 36, height: 36)
                .background(shape.fill(Z.panel))
                .overlay(shape.stroke(Z.ink.opacity(0.10), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 自適應關鍵詞標籤流（Cult UI Halo Chips，防長外語溢出）

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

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
        let tone = (color == Z.lime || color == Z.yellowFill || color == Z.panel2) ? Z.ink : color
        FlowLayout(spacing: 6) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let primary = i < 3
                let shape = CutCornerShape(tl: 0, tr: 7, br: 0, bl: 7)
                Text(w)
                    .font(.system(size: 12.5, weight: primary ? .heavy : .medium))
                    .foregroundColor(primary ? tone : Z.text.opacity(0.86))
                    .padding(.horizontal, 10.5)
                    .padding(.vertical, 5.5)
                    .background(
                        shape.fill(primary ? tone.opacity(0.09) : Z.panel2)
                    )
                    .overlay(
                        shape.stroke(primary ? tone.opacity(0.24) : Z.ink.opacity(0.065), lineWidth: 0.9)
                    )
            }
        }
    }
}

// MARK: - 頁面容器（支援點擊或滑動即收起鍵盤）

struct ScreenScaffold<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 118)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 底欄專屬幾何向量圖標（統一線重、去除運程左右雜點）

struct ZTabGlyph: View {
    let index: Int
    let color: Color

    var body: some View {
        Canvas { ctx, sz in
            let w = sz.width
            let h = sz.height
            let cx = w * 0.5
            let cy = h * 0.5

            switch index {
            case 0:
                // 今日：精工太陽星盤（實心圓核＋8道對稱短芒）
                let rCore: CGFloat = 3.5
                ctx.fill(Path(ellipseIn: CGRect(x: cx - rCore, y: cy - rCore, width: rCore * 2, height: rCore * 2)),
                         with: .color(color))
                for k in 0..<8 {
                    let a = Double(k) * (.pi / 4)
                    let r0: CGFloat = 5.6
                    let r1: CGFloat = 8.1
                    var ray = Path()
                    ray.move(to: CGPoint(x: cx + CGFloat(cos(a)) * r0, y: cy + CGFloat(sin(a)) * r0))
                    ray.addLine(to: CGPoint(x: cx + CGFloat(cos(a)) * r1, y: cy + CGFloat(sin(a)) * r1))
                    ctx.stroke(ray, with: .color(color), style: StrokeStyle(lineWidth: 1.85, lineCap: .round))
                }

            case 1:
                // 命盤：三層立體菱形疊盤
                var top = Path()
                top.move(to: CGPoint(x: cx, y: 2.0))
                top.addLine(to: CGPoint(x: w - 2.0, y: 6.4))
                top.addLine(to: CGPoint(x: cx, y: 10.8))
                top.addLine(to: CGPoint(x: 2.0, y: 6.4))
                top.closeSubpath()
                ctx.fill(top, with: .color(color))

                for dy in [CGFloat(3.1), CGFloat(6.1)] {
                    var layer = Path()
                    layer.move(to: CGPoint(x: 2.4, y: 6.4 + dy))
                    layer.addLine(to: CGPoint(x: cx, y: 10.7 + dy))
                    layer.addLine(to: CGPoint(x: w - 2.4, y: 6.4 + dy))
                    ctx.stroke(layer, with: .color(color),
                               style: StrokeStyle(lineWidth: 1.85, lineCap: .round, lineJoin: .round))
                }

            case 2:
                // 運程：時間區間標尺（保留雙豎線與中央區間塊，完全移除左右兩點）
                let barStyle = StrokeStyle(lineWidth: 2.05, lineCap: .round)
                var leftBar = Path()
                leftBar.move(to: CGPoint(x: 3.1, y: 2.5))
                leftBar.addLine(to: CGPoint(x: 3.1, y: h - 2.5))
                ctx.stroke(leftBar, with: .color(color), style: barStyle)

                var rightBar = Path()
                rightBar.move(to: CGPoint(x: w - 3.1, y: 2.5))
                rightBar.addLine(to: CGPoint(x: w - 3.1, y: h - 2.5))
                ctx.stroke(rightBar, with: .color(color), style: barStyle)

                let blockRect = CGRect(x: 5.8, y: cy - 2.7, width: w - 11.6, height: 5.4)
                ctx.fill(Path(roundedRect: blockRect, cornerRadius: 1.8), with: .color(color))

            case 3:
                // 合盤：雙人幾何剪影
                let r1: CGFloat = 2.85
                let c1 = CGPoint(x: cx - 2.3, y: 5.5)
                ctx.fill(Path(ellipseIn: CGRect(x: c1.x - r1, y: c1.y - r1, width: r1 * 2, height: r1 * 2)),
                         with: .color(color))
                var b1 = Path()
                b1.move(to: CGPoint(x: 1.6, y: 15.6))
                b1.addQuadCurve(to: CGPoint(x: 11.8, y: 15.6), control: CGPoint(x: c1.x, y: 9.0))
                b1.closeSubpath()
                ctx.fill(b1, with: .color(color))

                let r2: CGFloat = 2.35
                let c2 = CGPoint(x: cx + 3.7, y: 6.2)
                ctx.fill(Path(ellipseIn: CGRect(x: c2.x - r2, y: c2.y - r2, width: r2 * 2, height: r2 * 2)),
                         with: .color(color.opacity(0.82)))
                var b2 = Path()
                b2.move(to: CGPoint(x: 10.2, y: 15.6))
                b2.addQuadCurve(to: CGPoint(x: 16.8, y: 15.6), control: CGPoint(x: c2.x + 0.3, y: 10.0))
                b2.closeSubpath()
                ctx.fill(b2, with: .color(color.opacity(0.82)))

            default:
                // 設定：三軌戰術推桿
                let ys: [CGFloat] = [4.0, 9.0, 14.0]
                let knobs: [CGFloat] = [6.2, 12.2, 7.6]
                for i in 0..<3 {
                    let y = ys[i]
                    let kx = knobs[i]
                    var line1 = Path()
                    line1.move(to: CGPoint(x: 2.2, y: y))
                    line1.addLine(to: CGPoint(x: kx - 2.3, y: y))
                    ctx.stroke(line1, with: .color(color), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))

                    var line2 = Path()
                    line2.move(to: CGPoint(x: kx + 2.3, y: y))
                    line2.addLine(to: CGPoint(x: w - 2.2, y: y))
                    ctx.stroke(line2, with: .color(color), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))

                    let kr = CGRect(x: kx - 1.65, y: y - 2.05, width: 3.3, height: 4.1)
                    ctx.fill(Path(roundedRect: kr, cornerRadius: 1.0), with: .color(color))
                }
            }
        }
        .frame(width: 18, height: 18)
    }
}

// MARK: - 空洞星芒白晝盤徽記（與 App 圖標 13 號一致）

struct DialCrest: View {
    var size: CGFloat = 104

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

            // 電綠錯位底影
            let shRect = CGRect(x: c.x - r + 4, y: c.y - r + 4, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: shRect), with: .color(Z.lime))

            // 純白錶盤與曜墨外圈
            let outerRect = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: outerRect), with: .color(Z.panel))
            ctx.stroke(Path(ellipseIn: outerRect), with: .color(Z.ink), lineWidth: r * 0.068)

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

            // 空洞四角星芒（玫紅故障錯位＋曜墨外星＋電綠內星＋軸心點）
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
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 4)
    }
}
