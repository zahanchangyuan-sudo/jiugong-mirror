import SwiftUI
import JiugongCore

// MARK: - 印章標籤與章節標題

/// 溫潤印章式小標籤
struct SealTag: View {
    let text: String
    var color: Color = Z.vermilion
    var filled: Bool = true
    var size: CGFloat = 11

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold))
            .foregroundColor(filled ? Z.paper : color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 9)
            .padding(.vertical, 3.5)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(filled ? color : color.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(filled ? Color.clear : color.opacity(0.35), lineWidth: 0.8)
            )
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct SectionHeader: View {
    let title: String
    var badge: String? = nil
    var accent: Color = Z.vermilion

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(accent)
                .frame(width: 3.5, height: 15)
            Text(title)
                .font(Z.serif(16, .bold))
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

/// 頁面頂部主標題：書卷襯線大字，簡潔留白；若無副標則單行呈現。
struct ScreenHeader: View {
    let title: String
    var subtitle: String = ""
    var trailing: String? = nil
    var accent: Color = Z.vermilion

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center, spacing: 10) {
                Text(title)
                    .font(Z.serif(29, .bold))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 0)
                if let trailing = trailing, !trailing.isEmpty {
                    Text(trailing)
                        .font(Z.mono(11.5, .semibold))
                        .foregroundColor(Z.dim)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Z.panel))
                        .overlay(Capsule().stroke(Z.line, lineWidth: 1))
                }
            }
            if !subtitle.isEmpty {
                HStack(spacing: 7) {
                    Circle().fill(accent).frame(width: 5, height: 5)
                    Text(subtitle)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }
        }
        .padding(.top, 4)
    }
}

// MARK: - 表單與按鈕

struct ZButton: View {
    let title: String
    var color: Color = Z.vermilion
    var icon: String = "arrow.right"
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.heavy()
            dismissKeyboard()
            action()
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .font(Z.serif(17, .bold))
                Spacer()
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
            }
            .foregroundColor(Z.paper)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color)
                    .shadow(color: color.opacity(0.22), radius: 8, y: 3)
            )
        }
        .buttonStyle(PressStyle())
    }
}

struct ZTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "person.fill"
    var accent: Color = Z.vermilion

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundColor(accent)
                .frame(width: 20)
            TextField("", text: $text, prompt: Text(placeholder).foregroundColor(Z.dim.opacity(0.75)))
                .font(.system(size: 15.5, weight: .medium))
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
                        .font(.system(size: 15.5))
                        .foregroundColor(Z.dim.opacity(0.6))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11.5)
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
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Z.panel2.opacity(0.7)))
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
                .font(.system(size: 13.5, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Z.panel))
                .overlay(Circle().stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 關鍵詞標籤流（防長外語溢出）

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
    var color: Color = Z.vermilion

    var body: some View {
        FlowLayout(spacing: 6) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                Text(w)
                    .font(.system(size: 13, weight: i < 3 ? .semibold : .regular))
                    .foregroundColor(i < 3 ? color : Z.text.opacity(0.88))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(i < 3 ? color.opacity(0.11) : Z.panel2)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(i < 3 ? color.opacity(0.30) : Z.line.opacity(0.75), lineWidth: 0.8)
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
            VStack(alignment: .leading, spacing: 15) {
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 108)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 東方羅盤徽記（外十二宮刻度 × 內九宮洛書點陣）

struct AlmanacCrest: View {
    var size: CGFloat = 92

    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let r = min(sz.width, sz.height) / 2 - 2

            // 外盤象牙底與朱砂雙細圈
            let outer = CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)
            ctx.fill(Path(ellipseIn: outer), with: .color(Z.panel))
            ctx.stroke(Path(ellipseIn: outer), with: .color(Z.vermilion.opacity(0.75)), lineWidth: 1.5)

            let r2 = r * 0.90
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r2, y: c.y - r2, width: r2 * 2, height: r2 * 2)),
                       with: .color(Z.line), lineWidth: 1)

            // 十二宮細刻度
            for k in 0..<12 {
                let a = -Double.pi / 2 + Double(k) * (Double.pi / 6)
                var tick = Path()
                let rIn = (k % 3 == 0) ? r * 0.72 : r * 0.78
                tick.move(to: CGPoint(x: c.x + CGFloat(cos(a)) * rIn, y: c.y + CGFloat(sin(a)) * rIn))
                tick.addLine(to: CGPoint(x: c.x + CGFloat(cos(a)) * r2, y: c.y + CGFloat(sin(a)) * r2))
                ctx.stroke(tick, with: .color(k == 0 ? Z.vermilion : Z.ink.opacity(0.55)),
                           lineWidth: (k % 3 == 0) ? 1.6 : 1.0)
            }

            // 內圈
            let rCore = r * 0.56
            ctx.stroke(Path(ellipseIn: CGRect(x: c.x - rCore, y: c.y - rCore, width: rCore * 2, height: rCore * 2)),
                       with: .color(Z.ochre.opacity(0.55)), lineWidth: 1)

            // 九宮點陣
            let step = r * 0.20
            for row in -1...1 {
                for col in -1...1 {
                    let center = (row == 0 && col == 0)
                    let d: CGFloat = center ? r * 0.13 : r * 0.08
                    let px = c.x + CGFloat(col) * step
                    let py = c.y + CGFloat(row) * step
                    ctx.fill(Path(ellipseIn: CGRect(x: px - d / 2, y: py - d / 2, width: d, height: d)),
                             with: .color(center ? Z.vermilion : Z.ink.opacity(0.82)))
                }
            }
        }
        .frame(width: size, height: size)
        .shadow(color: Color(hex: 0x3A2E20, alpha: 0.08), radius: 10, y: 4)
    }
}
