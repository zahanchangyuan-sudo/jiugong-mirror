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
            .font(.system(size: size, weight: .bold))
            .foregroundColor(autoFG)
            .lineLimit(1)
            .minimumScaleFactor(0.65)
            .padding(.horizontal, 9)
            .padding(.vertical, 3.5)
            .background(Capsule().fill(bg))
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.lime

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Capsule().fill(accent == Z.lime ? Z.ink : accent).frame(width: 4, height: 15)
            Text(title)
                .font(.system(size: 15.5, weight: .bold))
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

/// 簡潔單行頁面主標題（不加多餘副標文字）。
struct ScreenHeader: View {
    let title: String
    var trailing: String? = nil
    var accent: Color = Z.lime

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.system(size: 28, weight: .black))
                .foregroundColor(Z.text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            if let trailing = trailing, !trailing.isEmpty {
                Text(trailing)
                    .font(Z.mono(12, .bold))
                    .foregroundColor(Z.dim)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Z.panel))
                    .overlay(Capsule().stroke(Z.line, lineWidth: 1))
            }
        }
        .padding(.top, 4)
    }
}

// MARK: - 表單與按鈕

struct ZButton: View {
    let title: String
    var color: Color = Z.lime
    var icon: String = "arrow.right"
    let action: () -> Void

    var body: some View {
        let darkText = (color == Z.lime || color == Z.yellow || color == Z.yellowFill || color == Z.greenFill)
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .font(.system(size: 16.5, weight: .bold))
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundColor(darkText ? Z.ink : Z.paper)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Z.ink.opacity(darkText ? 0.10 : 0), lineWidth: 1)
            )
        }
        .buttonStyle(PressStyle())
    }
}

struct ZTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "person.fill"
    var accent: Color = Z.green

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(accent)
                .frame(width: 20)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.75)))
                .font(.system(size: 16, weight: .semibold))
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
                        .foregroundColor(Z.dim.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Z.panel2))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Z.line, lineWidth: 1))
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
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Z.panel2))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Z.line, lineWidth: 1))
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
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Z.panel))
                .overlay(Circle().stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 關鍵詞標籤流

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
                    .font(.system(size: 13, weight: i < 3 ? .bold : .medium))
                    .foregroundColor(i < 3 ? (lightFill ? Z.ink : Z.paper) : Z.text)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(i < 3 ? color : Z.panel2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(i < 3 ? Color.clear : Z.line.opacity(0.8), lineWidth: 0.8)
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
            VStack(alignment: .leading, spacing: 14) {
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 108)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 九型十二宮幾何徽記

struct DialCrest: View {
    var size: CGFloat = 92

    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let r = min(sz.width, sz.height) / 2 - 2

            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)), with: .color(Z.ink))

            let rIn = r * 0.63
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

            let step = r * 0.19
            for row in -1...1 {
                for col in -1...1 {
                    let isCenter = (row == 0 && col == 0)
                    let d: CGFloat = isCenter ? r * 0.13 : r * 0.085
                    let px = c.x + CGFloat(col) * step
                    let py = c.y + CGFloat(row) * step
                    ctx.fill(Path(ellipseIn: CGRect(x: px - d / 2, y: py - d / 2, width: d, height: d)),
                             with: .color(isCenter ? Z.lime : Z.paper.opacity(0.9)))
                }
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.10), radius: 8, y: 3)
    }
}
