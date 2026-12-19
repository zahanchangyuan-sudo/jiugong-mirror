import SwiftUI
import JiugongCore

// 絕區零命盤元件 —— 等寬壓縮斜體數字讓十二宮整列垂直對齊，嚴格只呈現判讀結果。

struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        HStack(alignment: .lastTextBaseline, spacing: 3.5 * scale) {
            Text(reading.verdict.glyph(lang))
                .font(.system(size: 15.5 * scale, weight: .black))
                .foregroundColor(reading.verdict.badgeText)
                .padding(.horizontal, 6.5 * scale)
                .padding(.vertical, 1.5 * scale)
                .background(Parallelogram(slant: 4 * scale).fill(reading.verdict.badgeFill))
                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 3 * scale }

            Text(verbatim: "\(reading.result)")
                .font(Z.displayMono(35 * scale))
                .foregroundColor(reading.verdict.color)
                .frame(minWidth: 27 * scale, alignment: .trailing)

            Text(t.causeParticle)
                .font(.system(size: 11 * scale, weight: .heavy))
                .foregroundColor(Z.dim)

            Text(verbatim: "\(reading.cause)")
                .font(Z.displayMono(23 * scale))
                .foregroundColor(Z.text)
                .frame(minWidth: 19 * scale, alignment: .leading)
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

/// 斜切宮位標記：上為宮位數字，下為五行，十二宮完全統一。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 45
    var highlight = false

    var body: some View {
        let e = Element.of(palace: palace)
        VStack(spacing: 0) {
            Text(verbatim: "\(palace)")
                .font(Z.displayMono(size * 0.54))
                .foregroundColor(Z.text)
            Text(e.name(lang))
                .font(.system(size: lang == .zh ? size * 0.20 : size * 0.145, weight: .heavy))
                .foregroundColor(e.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(width: size, height: size)
        .background(CutCornerShape(tl: 0, tr: size * 0.22, br: 0, bl: size * 0.22).fill(Z.panel2))
        .overlay(
            CutCornerShape(tl: 0, tr: size * 0.22, br: 0, bl: size * 0.22)
                .stroke(highlight ? Z.ink : e.color.opacity(0.68), lineWidth: highlight ? 2.2 : 1.4)
        )
    }
}

// MARK: - 十二宮列表（一列一宮，十二宮完全統一無例外框）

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
                .popIn(Double(i) * 0.022)
            }
        }
    }
}

/// 單列宮位顯示。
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
        HStack(spacing: 11) {
            PalaceMark(palace: p, lang: lang, size: 44, highlight: highlight)
            VStack(alignment: .leading, spacing: 2.5) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(highlight ? (lightAccent ? Z.ink : Z.paper) : Z.paper)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 1.5)
                            .background(Parallelogram(slant: 4).fill(highlight ? accent : Z.ink))
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(.system(size: 14.5, weight: .black))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(Palace.brief(p, lang: lang))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            VerdictBadge(reading: row.reading, lang: lang, scale: 0.82)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            ZStack {
                CutCornerShape(tl: 0, tr: 12, br: 0, bl: 12)
                    .fill(Color.black.opacity(0.055))
                    .offset(x: 2, y: 2.5)
                CutCornerShape(tl: 0, tr: 12, br: 0, bl: 12)
                    .fill(highlight ? accent.opacity(0.12) : Z.panel)
            }
        )
        .overlay(
            CutCornerShape(tl: 0, tr: 12, br: 0, bl: 12)
                .stroke(highlight ? Z.ink : Z.ink.opacity(0.15), lineWidth: highlight ? 1.8 : 1.15)
        )
        .contentShape(Rectangle())
    }
}

/// 絕區零機能摘要卡（月運／流年／大運）。
struct SummaryCard: View {
    let tag: String
    let title: String
    let caption: String?
    let row: PalaceRow
    let lang: Lang
    var accent: Color = Z.lime
    var palaceHint: String? = nil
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
                    .font(Z.heavy(15))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.dim)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Parallelogram(slant: 3).fill(Z.panel2))
                        .lineLimit(1)
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9, weight: .black))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7, weight: .black))
                        }
                        .foregroundColor(Z.lime)
                        .padding(.horizontal, 6.5)
                        .padding(.vertical, 2.5)
                        .background(Parallelogram(slant: 3).fill(Z.ink))
                        .fixedSize()
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tap()
                    if let tap = onPalaceTap { tap() } else { onTap() }
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(t.palaceNamed(row.palace))
                        .font(Z.heavy(17))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Palace.brief(row.palace, lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VerdictBadge(reading: row.reading, lang: lang, scale: 0.96)
            }

            VStack(alignment: .leading, spacing: 3.5) {
                HStack(spacing: 6) {
                    Text("\(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(Z.text)
                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(vc)
                    Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(vc)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.72)

                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(CutCornerShape(tl: 0, tr: 8, br: 0, bl: 8).fill(vc.opacity(0.08)))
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

/// 內嵌對齊式年份切換器（重置標籤不超出框外）。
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
            VStack(spacing: 2) {
                HStack(spacing: 8) {
                    Text(verbatim: "\(year)")
                        .font(Z.displayMono(32))
                        .foregroundColor(Z.text)
                    if year != thisYear {
                        Button {
                            Haptics.tap()
                            withAnimation { year = thisYear }
                        } label: {
                            Text(t("今年", "NOW", "HOY", "OGGI"))
                                .font(.system(size: 10.5, weight: .black))
                                .foregroundColor(Z.ink)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2.5)
                                .background(Parallelogram(slant: 4).fill(Z.lime))
                                .overlay(Parallelogram(slant: 4).stroke(Z.ink.opacity(0.2), lineWidth: 0.8))
                        }
                    }
                }
                if let b = birthYear, year >= b {
                    Text("\(title) · " + t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(Z.mono(10.5, .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                } else {
                    Text(title)
                        .font(Z.mono(10.5, .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .padding(10)
        .background(CutCornerShape.zzz(12).fill(Z.panel))
        .overlay(CutCornerShape.zzz(12).stroke(Z.ink.opacity(0.16), lineWidth: 1.25))
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.15)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(Z.lime)
                .frame(width: 40, height: 40)
                .background(Parallelogram(slant: 6).fill(Z.ink))
        }
        .buttonStyle(PressStyle())
    }
}

/// 絕區零碳黑底 × 螢光電綠斜切分段切換器。
struct ZSegment: View {
    let titles: [String]
    @Binding var selection: Int
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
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
                        .minimumScaleFactor(0.72)
                        .foregroundColor(on ? Z.ink : Z.paper.opacity(0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if on {
                                Parallelogram(slant: 7)
                                    .fill(Z.lime)
                                    .matchedGeometryEffect(id: "zseg", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(CutCornerShape.zzz(12).fill(Z.ink))
    }
}
