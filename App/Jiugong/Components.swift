import SwiftUI
import JiugongCore

// MARK: - 標籤與標題

struct SkewTag: View {
    let text: String
    var bg: Color = Z.lime
    var fg: Color? = nil
    var size: CGFloat = 11

    var body: some View {
        let autoFG: Color = {
            if let fg = fg { return fg }
            if bg == Z.ink || bg == Z.pink || bg == Z.violet || bg == Z.blue || bg == Z.red || bg == Z.green || bg == Z.cyan || bg == Z.mint || bg == Z.orange {
                return Z.paper
            }
            return Z.ink
        }()
        Text(text)
            .font(.system(size: size, weight: .black))
            .foregroundColor(autoFG)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 10)
            .padding(.vertical, 3.5)
            .background(Parallelogram(slant: 5).fill(bg))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.lime

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Parallelogram(slant: 2).fill(accent).frame(width: 6, height: 18)
            Text(title)
                .font(Z.heavy(16))
                .foregroundColor(Z.text)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let badge = badge, !badge.isEmpty {
                Text(badge)
                    .font(Z.mono(11, .bold))
                    .foregroundColor(Z.dim)
            }
        }
    }
}

/// 頁面頂部主標題：以當前所選語言為主視覺，乾淨俐落、不夾雜生硬英文大字。
struct ScreenHeader: View {
    let title: String
    let subtitle: String
    var accent: Color = Z.lime

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(title)
                    .font(.system(size: 32, weight: .black))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
            }
            if !subtitle.isEmpty {
                HStack(spacing: 8) {
                    Parallelogram(slant: 4).fill(accent).frame(width: 22, height: 6)
                    Text(subtitle)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
        }
        .padding(.top, 6)
        .padding(.bottom, 2)
    }
}

// MARK: - 表單與按鈕元件

struct ZButton: View {
    let title: String
    var color: Color = Z.lime
    var icon: String = "chevron.right.2"
    let action: () -> Void

    var body: some View {
        let darkText = (color == Z.lime || color == Z.yellow || color == Z.yellowFill || color == Z.greenFill)
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 12) {
                Text(title)
                    .font(Z.heavy(19))
                    .skew()
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .black))
            }
            .foregroundColor(darkText ? Z.ink : Z.paper)
            .padding(.horizontal, 22)
            .padding(.vertical, 15)
            .background(
                CutCornerShape.zzz(15)
                    .fill(color)
                    .shadow(color: color.opacity(0.32), radius: 10, y: 4)
            )
            .overlay(
                CutCornerShape.zzz(15)
                    .stroke(Z.ink.opacity(darkText ? 0.14 : 0), lineWidth: 1)
            )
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
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(accent)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.8)))
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Z.text)
                .tint(accent)
                .submitLabel(.done)
                .onSubmit { dismissKeyboard() }
            if !text.isEmpty {
                Button {
                    Haptics.tap()
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Z.dim.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(CutCornerShape.zzz(10).fill(Z.panel2))
        .overlay(CutCornerShape.zzz(10).stroke(Z.line, lineWidth: 1.3))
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
            .background(CutCornerShape.zzz(12).fill(Z.panel2))
            .overlay(CutCornerShape.zzz(12).stroke(Z.line, lineWidth: 1.3))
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
                .font(.system(size: 15, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 38, height: 38)
                .background(CutCornerShape(tl: 0, tr: 10, br: 0, bl: 10).fill(Z.ink))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 自適應關鍵詞標籤流（防長外語溢出）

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
        let lightFill = (color == Z.lime || color == Z.yellow || color == Z.yellowFill || color == Z.greenFill || color == Z.panel2)
        FlowLayout(spacing: 6) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                Text(w)
                    .font(.system(size: 13, weight: i < 3 ? .heavy : .semibold))
                    .foregroundColor(i < 3 ? (lightFill ? Z.ink : Z.paper) : Z.text)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5.5)
                    .background(
                        Parallelogram(slant: 4).fill(i < 3 ? color : Z.panel2)
                    )
                    .overlay(
                        Parallelogram(slant: 4).stroke(i < 3 ? Color.clear : Z.line.opacity(0.65), lineWidth: 0.8)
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
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 118)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 九型十二宮幾何徽記（外十二格轉盤 × 內九宮矩陣）

struct DialCrest: View {
    var size: CGFloat = 104

    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let r = min(sz.width, sz.height) / 2 - 3

            // 外盤底
            let outerRect = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: outerRect), with: .color(Z.ink))

            // 十二宮扇形格（右上螢光綠代表好、左下玫紅代表警醒、其餘暖白）
            let rIn = r * 0.62
            let rOut = r * 0.89
            let gap = 0.038
            for k in 0..<12 {
                let a0 = -Double.pi / 2 + Double(k) * (Double.pi / 6) + gap
                let a1 = -Double.pi / 2 + Double(k + 1) * (Double.pi / 6) - gap
                var seg = Path()
                seg.addArc(center: c, radius: rOut, startAngle: .radians(a0), endAngle: .radians(a1), clockwise: false)
                seg.addArc(center: c, radius: rIn, startAngle: .radians(a1), endAngle: .radians(a0), clockwise: true)
                seg.closeSubpath()
                let fill: Color = (k == 1) ? Z.lime : (k == 7 ? Z.pink : Z.bg)
                ctx.fill(seg, with: .color(fill))
            }

            // 內圈與九宮點陣
            let coreR = r * 0.50
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - coreR, y: c.y - coreR, width: coreR * 2, height: coreR * 2)),
                       with: .color(Z.bg.opacity(0.22)), lineWidth: 1.2)

            let step = r * 0.19
            for row in -1...1 {
                for col in -1...1 {
                    let isCenter = (row == 0 && col == 0)
                    let d: CGFloat = isCenter ? r * 0.13 : r * 0.085
                    let px = c.x + CGFloat(col) * step
                    let py = c.y + CGFloat(row) * step
                    ctx.fill(Path(ellipseIn: CGRect(x: px - d / 2, y: py - d / 2, width: d, height: d)),
                             with: .color(isCenter ? Z.lime : Z.paper.opacity(0.88)))
                }
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
    }
}
