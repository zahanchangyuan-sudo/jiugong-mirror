import Foundation
import SwiftUI
import JiugongCore

// MARK: - 標籤與標題（Cult UI Halo Capsule × 現代編輯部字體排印）

struct SkewTag: View {
    let text: String
    var bg: Color = Z.ink
    var fg: Color? = nil
    var size: CGFloat = 11

    var body: some View {
        let autoFG: Color = {
            if let fg = fg { return fg }
            if bg == Z.panel2 || bg == Z.track || bg == Z.lime { return Z.text }
            return Z.paper
        }()
        Text(text)
            .font(.system(size: size, weight: .bold))
            .foregroundColor(autoFG)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Capsule().fill(bg))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// 輕量光暈膠囊標籤（Cult UI Halo Badge：柔光底＋微透明細邊＋高可讀字色）
struct HaloBadge: View {
    let text: String
    var color: Color = Z.ink
    var size: CGFloat = 11

    var body: some View {
        let tone = (color == Z.lime) ? Z.ink : color
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .foregroundColor(tone)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 9.5)
            .padding(.vertical, 3.5)
            .background(Capsule().fill(tone.opacity(0.095)))
            .overlay(Capsule().stroke(tone.opacity(0.18), lineWidth: 0.75))
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.ink

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .tracking(-0.2)
                .foregroundColor(Z.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let badge = badge, !badge.isEmpty {
                Text(badge)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Z.dim)
            }
        }
    }
}

/// 頁面頂部主標題：純粹大氣的呼吸感排印，無雜訊裝飾。
struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var accent: Color = Z.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 29, weight: .bold))
                .tracking(-0.6)
                .foregroundColor(Z.text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            if !subtitle.isEmpty {
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 2)
    }
}

// MARK: - 表單與按鈕（Cult UI Texture Button & Soft Input）

struct ZButton: View {
    let title: String
    var color: Color = Z.ink
    var icon: String = "arrow.right"
    let action: () -> Void

    var body: some View {
        let fillTone = (color == Z.lime) ? Z.ink : color
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .font(.system(size: 16.5, weight: .semibold))
                    .tracking(-0.1)
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 13.5, weight: .bold))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.white.opacity(0.16)))
            }
            .foregroundColor(Z.paper)
            .padding(.horizontal, 18)
            .padding(.vertical, 13)
            .background(
                shape
                    .fill(fillTone)
                    .overlay(
                        shape.fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.16), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                    )
                    .shadow(color: fillTone.opacity(0.24), radius: 14, y: 6)
                    .shadow(color: Color.black.opacity(0.06), radius: 2, y: 1)
            )
            .overlay(
                shape.stroke(Color.white.opacity(0.14), lineWidth: 0.75)
            )
        }
        .buttonStyle(PressStyle())
    }
}

struct ZTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "person.crop.circle"
    var accent: Color = Z.ink

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Z.dim)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim2))
                .font(.system(size: 15.5, weight: .medium))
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
                        .foregroundColor(Z.dim2)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12.5)
        .background(shape.fill(Z.panel2))
        .overlay(shape.stroke(Color.black.opacity(0.06), lineWidth: 0.85))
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
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        DatePicker("", selection: $date, in: range, displayedComponents: .date)
            .datePickerStyle(.wheel)
            .labelsHidden()
            .environment(\.locale, lang.locale)
            .environment(\.calendar, Calendar(identifier: .gregorian))
            .colorScheme(.light)
            .frame(maxWidth: .infinity)
            .background(shape.fill(Z.panel2))
            .overlay(shape.stroke(Color.black.opacity(0.055), lineWidth: 0.85))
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
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 34)
                .background(
                    Circle()
                        .fill(Z.panel)
                        .shadow(color: Color.black.opacity(0.06), radius: 8, y: 2)
                )
                .overlay(Circle().stroke(Color.black.opacity(0.07), lineWidth: 0.8))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 自適應關鍵詞標籤流（Cult UI Soft Capsules，防長外語溢出）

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
    var color: Color = Z.ink

    var body: some View {
        let tone = (color == Z.lime || color == Z.panel2) ? Z.ink : color
        FlowLayout(spacing: 7) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                let primary = i < 3
                Text(w)
                    .font(.system(size: 12.5, weight: primary ? .semibold : .medium))
                    .foregroundColor(primary ? tone : Z.text.opacity(0.84))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(
                        Capsule().fill(primary ? tone.opacity(0.095) : Z.panel2)
                    )
                    .overlay(
                        Capsule().stroke(primary ? tone.opacity(0.20) : Color.black.opacity(0.05), lineWidth: 0.75)
                    )
            }
        }
    }
}

// MARK: - 頁面容器（留白呼吸感，支援點擊或滑動收起鍵盤）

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
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 114)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 底欄專屬精細向量圖標（統一 1.75pt 線重，運程無左右雜點）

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
            let lw: CGFloat = active ? 1.85 : 1.65
            let strokeStyle = StrokeStyle(lineWidth: lw, lineCap: .round, lineJoin: .round)

            switch index {
            case 0:
                // 今日：簡約日輪
                let rCore: CGFloat = 3.6
                let coreRect = CGRect(x: cx - rCore, y: cy - rCore, width: rCore * 2, height: rCore * 2)
                if active {
                    ctx.fill(Path(ellipseIn: coreRect), with: .color(color))
                } else {
                    ctx.stroke(Path(ellipseIn: coreRect), with: .color(color), style: strokeStyle)
                }
                for k in 0..<8 {
                    let a = Double(k) * (.pi / 4)
                    let r0: CGFloat = 6.0
                    let r1: CGFloat = 8.2
                    var ray = Path()
                    ray.move(to: CGPoint(x: cx + CGFloat(cos(a)) * r0, y: cy + CGFloat(sin(a)) * r0))
                    ray.addLine(to: CGPoint(x: cx + CGFloat(cos(a)) * r1, y: cy + CGFloat(sin(a)) * r1))
                    ctx.stroke(ray, with: .color(color), style: strokeStyle)
                }

            case 1:
                // 命盤：三層立體疊盤
                var top = Path()
                top.move(to: CGPoint(x: cx, y: 2.2))
                top.addLine(to: CGPoint(x: w - 2.2, y: 6.4))
                top.addLine(to: CGPoint(x: cx, y: 10.6))
                top.addLine(to: CGPoint(x: 2.2, y: 6.4))
                top.closeSubpath()
                if active {
                    ctx.fill(top, with: .color(color))
                } else {
                    ctx.stroke(top, with: .color(color), style: strokeStyle)
                }

                for dy in [CGFloat(3.3), CGFloat(6.4)] {
                    var layer = Path()
                    layer.move(to: CGPoint(x: 2.6, y: 6.4 + dy))
                    layer.addLine(to: CGPoint(x: cx, y: 10.5 + dy))
                    layer.addLine(to: CGPoint(x: w - 2.6, y: 6.4 + dy))
                    ctx.stroke(layer, with: .color(color), style: strokeStyle)
                }

            case 2:
                // 運程：純淨雙軌區間標尺（完全無左右兩點）
                var leftRail = Path()
                leftRail.move(to: CGPoint(x: 3.4, y: 2.8))
                leftRail.addLine(to: CGPoint(x: 3.4, y: h - 2.8))
                ctx.stroke(leftRail, with: .color(color), style: strokeStyle)

                var rightRail = Path()
                rightRail.move(to: CGPoint(x: w - 3.4, y: 2.8))
                rightRail.addLine(to: CGPoint(x: w - 3.4, y: h - 2.8))
                ctx.stroke(rightRail, with: .color(color), style: strokeStyle)

                let pillRect = CGRect(x: 6.2, y: cy - 2.5, width: w - 12.4, height: 5.0)
                let pill = Path(roundedRect: pillRect, cornerRadius: 2.5)
                if active {
                    ctx.fill(pill, with: .color(color))
                } else {
                    ctx.stroke(pill, with: .color(color), style: strokeStyle)
                }

            case 3:
                // 合盤：交契雙環（簡約高級幾何合盤符號）
                let r: CGFloat = 5.1
                let leftCircle = CGRect(x: cx - 3.0 - r, y: cy - r, width: r * 2, height: r * 2)
                let rightCircle = CGRect(x: cx + 3.0 - r, y: cy - r, width: r * 2, height: r * 2)
                ctx.stroke(Path(ellipseIn: leftCircle), with: .color(color), style: strokeStyle)
                ctx.stroke(Path(ellipseIn: rightCircle), with: .color(color), style: strokeStyle)

            default:
                // 設定：三軌簡約推桿
                let ys: [CGFloat] = [4.4, 9.5, 14.6]
                let knobs: [CGFloat] = [6.6, 12.8, 8.0]
                let kr: CGFloat = 1.9
                for i in 0..<3 {
                    let y = ys[i]
                    let kx = knobs[i]
                    var l1 = Path()
                    l1.move(to: CGPoint(x: 2.4, y: y))
                    l1.addLine(to: CGPoint(x: kx - kr - 0.6, y: y))
                    ctx.stroke(l1, with: .color(color), style: strokeStyle)

                    var l2 = Path()
                    l2.move(to: CGPoint(x: kx + kr + 0.6, y: y))
                    l2.addLine(to: CGPoint(x: w - 2.4, y: y))
                    ctx.stroke(l2, with: .color(color), style: strokeStyle)

                    let kRect = CGRect(x: kx - kr, y: y - kr, width: kr * 2, height: kr * 2)
                    if active {
                        ctx.fill(Path(ellipseIn: kRect), with: .color(color))
                    } else {
                        ctx.stroke(Path(ellipseIn: kRect), with: .color(color), style: strokeStyle)
                    }
                }
            }
        }
        .frame(width: 19, height: 19)
    }
}

// MARK: - 註冊頁星盤徽記（與 13 號圖標呼應）

struct DialCrest: View {
    var size: CGFloat = 96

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
            let c = CGPoint(x: sz.width / 2 - 1, y: sz.height / 2 - 1)
            let r = min(sz.width, sz.height) / 2 - 5

            let shRect = CGRect(x: c.x - r + 3.5, y: c.y - r + 3.5, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: shRect), with: .color(Z.lime))

            let outerRect = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: outerRect), with: .color(Z.panel))
            ctx.stroke(Path(ellipseIn: outerRect), with: .color(Z.ink), lineWidth: r * 0.065)

            let ringR = r * 0.80
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - ringR, y: c.y - ringR, width: ringR * 2, height: ringR * 2)),
                       with: .color(Z.line), lineWidth: 1.0)

            for k in 0..<12 {
                let a = -Double.pi / 2 + Double(k) * (.pi / 6)
                let cardinal = (k % 3 == 0)
                let r0 = r * (cardinal ? 0.75 : 0.81)
                let r1 = r * 0.90
                var tick = Path()
                tick.move(to: CGPoint(x: c.x + CGFloat(cos(a)) * r0, y: c.y + CGFloat(sin(a)) * r0))
                tick.addLine(to: CGPoint(x: c.x + CGFloat(cos(a)) * r1, y: c.y + CGFloat(sin(a)) * r1))
                ctx.stroke(tick, with: .color(Z.ink),
                           style: StrokeStyle(lineWidth: cardinal ? r * 0.054 : r * 0.032, lineCap: .round))
            }

            let sOut = r * 0.62
            let sIn = r * 0.19
            ctx.fill(star4(center: CGPoint(x: c.x + r * 0.05, y: c.y + r * 0.05), outer: sOut, inner: sIn),
                     with: .color(Z.pink))
            ctx.fill(star4(center: c, outer: sOut, inner: sIn), with: .color(Z.ink))
            ctx.fill(star4(center: c, outer: r * 0.34, inner: r * 0.105), with: .color(Z.lime))
            let pr = r * 0.044
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - pr, y: c.y - pr, width: pr * 2, height: pr * 2)),
                     with: .color(Z.ink))
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.08), radius: 14, y: 6)
    }
}
