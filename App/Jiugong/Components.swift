import SwiftUI
import JiugongCore

// MARK: - 絕區零標籤、故障字與標題

struct GlitchText: View {
    let text: String
    var font: Font = Z.display(56)
    var color: Color = Z.text

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 0.08)) { tl in
            let tick = Int(tl.date.timeIntervalSinceReferenceDate * 14.0) % 48
            let glitch = tick < 3
            let jitter: [CGFloat] = [3, -3.5, 2]
            let dx: CGFloat = glitch ? jitter[tick] : 0
            ZStack(alignment: .leading) {
                Text(text).font(font).foregroundColor(Z.pink)
                    .offset(x: dx + 1.5, y: glitch ? -1 : 0)
                    .opacity(glitch ? 0.92 : 0.0)
                Text(text).font(font).foregroundColor(Z.cyan)
                    .offset(x: -dx - 1.5, y: glitch ? 1 : 0)
                    .opacity(glitch ? 0.92 : 0.0)
                Text(text).font(font).foregroundColor(color)
                    .offset(x: glitch ? dx / 2 : 0)
            }
            .fixedSize()
        }
    }
}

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
        HStack(alignment: .center, spacing: 9) {
            Parallelogram(slant: 3).fill(accent).frame(width: 7, height: 17)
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

/// 絕區零風頁首標題：左側雙斜槓色條 ＋ 粗黑標題（無副標時乾淨單行呈現）。
struct ScreenHeader: View {
    let title: String
    var subtitle: String = ""
    var trailing: String? = nil
    var accent: Color = Z.lime

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .center, spacing: 9) {
                HStack(spacing: 3) {
                    Parallelogram(slant: 4).fill(accent).frame(width: 8, height: 24)
                    Parallelogram(slant: 4).fill(Z.ink).frame(width: 4, height: 24)
                }
                Text(title)
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(Z.text)
                    .skew(-0.08)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Spacer(minLength: 0)
                if let trailing = trailing, !trailing.isEmpty {
                    SkewTag(text: trailing, bg: Z.ink, fg: Z.lime, size: 11)
                }
            }
            if !subtitle.isEmpty {
                HStack(spacing: 8) {
                    Parallelogram(slant: 3).fill(accent).frame(width: 18, height: 5)
                    Text(subtitle)
                        .font(.system(size: 12.5, weight: .bold))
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

// MARK: - 絕區零按鈕與輸入框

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
            .padding(.vertical, 14)
            .background(
                ZStack {
                    CutCornerShape.zzz(15)
                        .fill(Z.ink)
                        .offset(x: 2.5, y: 3)
                    CutCornerShape.zzz(15)
                        .fill(color)
                }
            )
            .overlay(
                CutCornerShape.zzz(15)
                    .stroke(Z.ink, lineWidth: 1.5)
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
        .overlay(CutCornerShape.zzz(10).stroke(Z.ink.opacity(0.18), lineWidth: 1.3))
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
            .overlay(CutCornerShape.zzz(12).stroke(Z.ink.opacity(0.16), lineWidth: 1.3))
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
                .foregroundColor(Z.lime)
                .frame(width: 38, height: 38)
                .background(CutCornerShape(tl: 0, tr: 10, br: 0, bl: 10).fill(Z.ink))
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
    var color: Color = Z.lime

    var body: some View {
        let lightFill = (color == Z.lime || color == Z.yellow || color == Z.yellowFill || color == Z.greenFill || color == Z.panel2)
        FlowLayout(spacing: 6) {
            ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                Text(w)
                    .font(.system(size: 13, weight: i < 3 ? .black : .semibold))
                    .foregroundColor(i < 3 ? (lightFill ? Z.ink : Z.paper) : Z.text)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Parallelogram(slant: 4).fill(i < 3 ? color : Z.panel2)
                    )
                    .overlay(
                        Parallelogram(slant: 4).stroke(i < 3 ? Z.ink.opacity(0.15) : Z.line, lineWidth: 0.8)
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
            VStack(alignment: .leading, spacing: 16) {
                content
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 114)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

// MARK: - 絕區零風小電視邦布吉祥物（註冊頁專屬）

struct TVBot: View {
    var size: CGFloat = 106
    var mood: Color = Z.lime

    var body: some View {
        TimelineView(.periodic(from: Date(), by: 0.05)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            let blink = Int(t * 20) % 70 < 3
            let bob = CGFloat(sin(t * 2.4)) * 2.5
            let look = CGFloat(sin(t * 0.7)) * size * 0.03
            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: size * 0.40, y: size * 0.20))
                    p.addLine(to: CGPoint(x: size * 0.26, y: size * 0.04))
                    p.move(to: CGPoint(x: size * 0.60, y: size * 0.20))
                    p.addLine(to: CGPoint(x: size * 0.78, y: size * 0.06))
                }
                .stroke(Z.ink, style: StrokeStyle(lineWidth: size * 0.032, lineCap: .round))
                Circle().fill(Z.pink).frame(width: size * 0.08, height: size * 0.08).position(x: size * 0.26, y: size * 0.04)
                Circle().fill(mood).frame(width: size * 0.08, height: size * 0.08).position(x: size * 0.78, y: size * 0.06)

                RoundedRectangle(cornerRadius: size * 0.16)
                    .fill(Z.panel)
                    .overlay(RoundedRectangle(cornerRadius: size * 0.16).stroke(Z.ink, lineWidth: size * 0.036))
                    .frame(width: size, height: size * 0.74)
                    .position(x: size / 2, y: size * 0.57)

                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.10).fill(Z.ink)
                    HStack(spacing: size * 0.13) {
                        eye(blink: blink)
                        eye(blink: blink)
                    }
                    .offset(x: look)
                }
                .frame(width: size * 0.66, height: size * 0.50)
                .position(x: size * 0.42, y: size * 0.57)

                VStack(spacing: size * 0.06) {
                    Circle().fill(Z.orange).frame(width: size * 0.11, height: size * 0.11)
                    Circle().fill(Z.dim).frame(width: size * 0.08, height: size * 0.08)
                    Capsule().fill(Z.ink).frame(width: size * 0.10, height: size * 0.03)
                    Capsule().fill(Z.ink).frame(width: size * 0.10, height: size * 0.03)
                }
                .position(x: size * 0.87, y: size * 0.56)

                HStack(spacing: size * 0.44) {
                    Capsule().fill(Z.ink).frame(width: size * 0.055, height: size * 0.10)
                    Capsule().fill(Z.ink).frame(width: size * 0.055, height: size * 0.10)
                }
                .position(x: size / 2, y: size * 0.97)
            }
            .frame(width: size, height: size * 1.02)
            .offset(y: bob)
        }
        .frame(width: size, height: size * 1.05)
    }

    private func eye(blink: Bool) -> some View {
        RoundedRectangle(cornerRadius: size * 0.03)
            .fill(mood)
            .frame(width: size * 0.10, height: blink ? size * 0.02 : size * 0.17)
            .shadow(color: mood.opacity(0.8), radius: 5)
    }
}
