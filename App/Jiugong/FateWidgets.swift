import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 嚴格只呈現結果（宮位、好／正／壞、果與因、宮位含義），絕不顯示三柱數字與任何推算過程。

struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        HStack(alignment: .lastTextBaseline, spacing: 3.5 * scale) {
            Text(reading.verdict.glyph(lang))
                .font(.system(size: 16 * scale, weight: .black))
                .foregroundColor(reading.verdict.badgeText)
                .padding(.horizontal, 6.5 * scale)
                .padding(.vertical, 1.5 * scale)
                .background(Parallelogram(slant: 4 * scale).fill(reading.verdict.badgeFill))
                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 3 * scale }
            Text(verbatim: "\(reading.result)")
                .font(Z.display(36 * scale))
                .foregroundColor(reading.verdict.color)
            Text(t.causeParticle)
                .font(.system(size: 11 * scale, weight: .heavy))
                .foregroundColor(Z.dim)
            Text(verbatim: "\(reading.cause)")
                .font(Z.display(23 * scale))
                .foregroundColor(Z.text)
        }
        .fixedSize()
    }
}

struct ElementTag: View {
    let element: Element
    let lang: Lang
    var compact = false

    var body: some View {
        if lang == .zh {
            Text(element.rawValue)
                .font(.system(size: compact ? 10 : 12, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                .background(Circle().fill(element.color))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 7.5 : 9, weight: .black))
                .foregroundColor(Z.paper)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .frame(height: compact ? 16 : 20)
                .background(Capsule().fill(element.color))
                .fixedSize()
        }
    }
}

/// 斜切宮位標記：支援純宮位數字模式（今日運勢無五行）與完整模式，外框統一乾淨無雜色例外。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 46
    var highlight = false
    var showElement = true

    var body: some View {
        let e = Element.of(palace: palace)
        let shape = CutCornerShape(tl: 0, tr: size * 0.22, br: 0, bl: size * 0.22)
        VStack(spacing: 0) {
            Text(verbatim: "\(palace)")
                .font(Z.display(showElement ? size * 0.54 : size * 0.62))
                .foregroundColor(Z.text)
            if showElement {
                Text(e.name(lang))
                    .font(.system(size: lang == .zh ? size * 0.195 : size * 0.14, weight: .heavy))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .background(shape.fill(Z.panel2))
        .overlay(
            shape.stroke(highlight ? Z.ink : Z.ink.opacity(0.14), lineWidth: highlight ? 2.0 : 1.1)
        )
    }
}

// MARK: - 十二宮列表（一列一宮）

struct PalaceList: View {
    let rows: [PalaceRow]
    let lang: Lang
    var highlightIndex: Int? = nil
    var accent: Color = Z.lime
    var label: (Int) -> String? = { _ in nil }
    let onTap: (Int, PalaceRow) -> Void

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                Button {
                    Haptics.tap()
                    onTap(i, r)
                } label: {
                    RowLine(row: r, lang: lang, label: label(i), highlight: i == highlightIndex, accent: accent)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(i) * 0.025)
            }
        }
    }
}

/// 單列宮位顯示（本命、流年、月運、大運十二方面、引動、合盤共用）。
struct RowLine: View {
    let row: PalaceRow
    let lang: Lang
    var palace: Int? = nil
    var label: String? = nil
    var highlight = false
    var accent: Color = Z.lime

    var body: some View {
        let p = palace ?? row.palace
        let lightAccent = (accent == Z.lime || accent == Z.yellow || accent == Z.yellowFill || accent == Z.greenFill)
        let shape = CutCornerShape(tl: 0, tr: 12, br: 0, bl: 12)
        HStack(spacing: 11) {
            PalaceMark(palace: p, lang: lang, size: 44, highlight: highlight)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(highlight ? (lightAccent ? Z.ink : Z.paper) : Z.paper)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 1.5)
                            .background(Parallelogram(slant: 4).fill(highlight ? accent : Z.ink.opacity(0.86)))
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(.system(size: 14.5, weight: .heavy))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(Palace.brief(p, lang: lang))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Z.dim)
                    .lineLimit(2)
            }
            Spacer(minLength: 4)
            VerdictBadge(reading: row.reading, lang: lang, scale: 0.84)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10.5)
        .background(
            shape
                .fill(highlight ? accent.opacity(0.11) : Z.panel)
                .shadow(color: Color.black.opacity(0.032), radius: 6, y: 2)
        )
        .overlay(
            shape
                .stroke(highlight ? (lightAccent ? Z.ink.opacity(0.50) : accent) : Z.ink.opacity(0.09), lineWidth: highlight ? 1.6 : 1)
        )
        .contentShape(Rectangle())
    }
}

/// 時間段運勢摘要卡（月運／流年／大運）。
struct SummaryCard: View {
    let tag: String
    let title: String
    let caption: String?
    let row: PalaceRow
    let lang: Lang
    var accent: Color = Z.lime
    var palaceHint: String? = nil
    var showElement: Bool = true
    let onTap: () -> Void
    var onPalaceTap: (() -> Void)? = nil

    var body: some View {
        let t = T(lang)
        let vc = row.reading.verdict.color
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if !tag.isEmpty {
                    SkewTag(text: tag, bg: accent)
                }
                Text(verbatim: title)
                    .font(Z.heavy(15.5))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(Parallelogram(slant: 3).fill(Z.panel2))
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    PalaceMark(palace: row.palace, lang: lang, size: 52, showElement: showElement)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9, weight: .black))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7, weight: .black))
                        }
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 6.5)
                        .padding(.vertical, 2)
                        .background(Parallelogram(slant: 3).fill(Z.ink))
                        .fixedSize()
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tap()
                    if let tap = onPalaceTap { tap() } else { onTap() }
                }

                VStack(alignment: .leading, spacing: 3.5) {
                    Text(t.palaceNamed(row.palace))
                        .font(Z.heavy(17))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Palace.brief(row.palace, lang: lang))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VerdictBadge(reading: row.reading, lang: lang, scale: 0.98)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))  ◂  \(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                    .font(.system(size: 12.5, weight: .heavy))
                    .foregroundColor(vc)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9.5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CutCornerShape(tl: 0, tr: 8, br: 0, bl: 8).fill(vc.opacity(0.068)))
            .overlay(alignment: .leading) { Rectangle().fill(vc).frame(width: 3.5) }
        }
        .zPanel(vc)
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 年份切換器。
struct YearStepper: View {
    @Binding var year: Int
    let title: String
    let lang: Lang
    var birthYear: Int? = nil

    private var thisYear: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }

    var body: some View {
        let t = T(lang)
        HStack(spacing: 10) {
            stepButton("chevron.left") { year -= 1 }
            VStack(spacing: 1) {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                Text(verbatim: "\(year)")
                    .font(Z.display(34))
                    .foregroundColor(Z.text)
                if let b = birthYear, year >= b {
                    Text(t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(Z.mono(10))
                        .foregroundColor(Z.dim)
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .padding(10)
        .background(CutCornerShape.zzz(12).fill(Z.panel))
        .overlay(CutCornerShape.zzz(12).stroke(Z.line, lineWidth: 1.3))
        .overlay(alignment: .topTrailing) {
            if year != thisYear {
                Button {
                    Haptics.tap()
                    withAnimation { year = thisYear }
                } label: {
                    Text(t("回到今年", "This year", "Este año", "Quest'anno"))
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(Z.ink)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2.5)
                        .background(Parallelogram(slant: 4).fill(Z.yellowFill))
                }
                .offset(x: -8, y: -10)
            }
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.15)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 42, height: 42)
                .background(Parallelogram(slant: 6).fill(Z.ink))
        }
        .buttonStyle(PressStyle())
    }
}

/// 斜角分段切換器。
struct ZSegment: View {
    let titles: [String]
    @Binding var selection: Int
    var accent: Color = Z.lime

    var body: some View {
        let darkText = (accent == Z.lime || accent == Z.yellow || accent == Z.yellowFill || accent == Z.greenFill)
        HStack(spacing: 6) {
            ForEach(Array(titles.enumerated()), id: \.offset) { i, title in
                let on = i == selection
                Button {
                    Haptics.tap()
                    dismissKeyboard()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { selection = i }
                } label: {
                    Text(title)
                        .font(Z.heavy(14))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(on ? (darkText ? Z.ink : Z.paper) : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10.5)
                        .background(
                            Parallelogram(slant: 8)
                                .fill(on ? accent : Z.panel)
                                .shadow(color: Color.black.opacity(on ? 0.05 : 0.02), radius: 5, y: 2)
                        )
                        .overlay(
                            Parallelogram(slant: 8)
                                .stroke(on ? (darkText ? Z.ink.opacity(0.15) : Color.clear) : Z.ink.opacity(0.10), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
