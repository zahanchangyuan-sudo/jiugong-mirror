import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 嚴格只呈現結果（宮位、好／正／壞、果與因、宮位含義），絕不顯示三柱數字與任何推算過程。

/// 漫畫判定印章（高對比斜切字標＋硬核壓縮斜體數字）
struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        let v = reading.verdict
        HStack(alignment: .lastTextBaseline, spacing: 3.5 * scale) {
            Text(v.glyph(lang))
                .font(.system(size: 14.5 * scale, weight: .black))
                .foregroundColor(v.badgeText)
                .padding(.horizontal, 7 * scale)
                .padding(.vertical, 2 * scale)
                .background(
                    ZStack {
                        P5Slant(slant: 4 * scale).fill(Z.ink).offset(x: 1.5 * scale, y: 1.5 * scale)
                        P5Slant(slant: 4 * scale).fill(v.badgeFill)
                        P5Slant(slant: 4 * scale).stroke(Z.ink, lineWidth: 1.3 * scale)
                    }
                )
                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 3 * scale }

            Text(verbatim: "\(reading.result)")
                .font(Z.display(34 * scale))
                .foregroundColor(v.color)
                .contentTransition(.numericText())
            Text(t.causeParticle)
                .font(.system(size: 11 * scale, weight: .black))
                .foregroundColor(Z.dim)
            Text(verbatim: "\(reading.cause)")
                .font(Z.display(22 * scale))
                .foregroundColor(Z.text)
                .contentTransition(.numericText())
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
                .font(.system(size: compact ? 10 : 11.5, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: compact ? 19 : 23, height: compact ? 19 : 23)
                .background(P5Slant(slant: 3).fill(element.color))
                .overlay(P5Slant(slant: 3).stroke(Z.ink, lineWidth: 1.2))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 7.5 : 8.5, weight: .black))
                .foregroundColor(Z.paper)
                .lineLimit(1)
                .padding(.horizontal, 7)
                .frame(height: compact ? 17 : 20)
                .background(P5Slant(slant: 4).fill(element.color))
                .overlay(P5Slant(slant: 4).stroke(Z.ink, lineWidth: 1.2))
                .fixedSize()
        }
    }
}

/// 曜墨漫畫宮位方塊：支援純數字模式（今日運勢無五行）與完整模式；十二宮邊框完全統一無例外。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 46
    var highlight = false
    var showElement = true

    var body: some View {
        let e = Element.of(palace: palace)
        VStack(spacing: 0) {
            Text(verbatim: "\(palace)")
                .font(Z.display(showElement ? size * 0.54 : size * 0.64))
                .foregroundColor(Z.text)
                .contentTransition(.numericText())
            if showElement {
                Text(e.name(lang))
                    .font(.system(size: lang == .zh ? size * 0.20 : size * 0.14, weight: .black))
                    .foregroundColor(highlight ? Z.ink.opacity(0.75) : Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .background {
            ZStack {
                P5Quad.alt.fill(Z.ink).offset(x: 2.5, y: 2.5)
                P5Quad.alt.fill(highlight ? Z.lime : Z.panel2)
                P5Quad.alt.stroke(Z.ink, lineWidth: 2)
            }
        }
    }
}

// MARK: - 十二宮列表（一列一宮，十二列視覺完全一致無例外）

struct PalaceList: View {
    let rows: [PalaceRow]
    let lang: Lang
    var highlightIndex: Int? = nil
    var accent: Color = Z.lime
    var label: (Int) -> String? = { _ in nil }
    let onTap: (Int, PalaceRow) -> Void

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                Button {
                    Haptics.tap()
                    onTap(i, r)
                } label: {
                    RowLine(row: r, lang: lang, label: label(i), highlight: i == highlightIndex, accent: accent)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(min(i, 8)) * 0.02)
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
        HStack(spacing: 11) {
            PalaceMark(palace: p, lang: lang, size: 44, highlight: highlight)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(.system(size: 11, weight: .black).monospacedDigit())
                            .foregroundColor(highlight ? Z.ink : Z.paper)
                            .padding(.horizontal, 7.5)
                            .padding(.vertical, 2)
                            .background(P5Slant(slant: 4).fill(highlight ? Z.lime : Z.ink))
                            .overlay(P5Slant(slant: 4).stroke(highlight ? Z.ink : .clear, lineWidth: highlight ? 1.2 : 0))
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(.system(size: 14.5, weight: .black))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(Palace.brief(p, lang: lang))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .lineLimit(2)
            }
            Spacer(minLength: 4)
            VerdictBadge(reading: row.reading, lang: lang, scale: 0.84)
        }
        .padding(.horizontal, 12.5)
        .padding(.vertical, 10.5)
        .background {
            ZStack {
                P5Quad.card.fill(Z.ink).offset(x: 4, y: 4)
                P5Quad.card.stroke(Z.paper, style: StrokeStyle(lineWidth: 5, lineJoin: .miter))
                P5Quad.card.fill(Z.panel)
                P5Quad.card.stroke(Z.ink, style: StrokeStyle(lineWidth: 2.2, lineJoin: .miter))
            }
        }
        .contentShape(Rectangle())
    }
}

/// 時間段運勢摘要卡（月運／流年／大運）：漫畫雙框純白卡片＋斜切標籤＋因果提示條。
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
                    HaloBadge(text: tag, color: accent)
                }
                Text(verbatim: title)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.paper)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 8.5)
                        .padding(.vertical, 3)
                        .background(P5Slant(slant: 4).fill(Z.ink))
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 5) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50, showElement: showElement)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9, weight: .black))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7.5, weight: .black))
                        }
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(P5Slant(slant: 3.5).fill(Z.ink))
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
                        .font(.system(size: 17, weight: .black))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Palace.brief(row.palace, lang: lang))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VerdictBadge(reading: row.reading, lang: lang, scale: 0.96)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    P5Slant(slant: 2.5)
                        .fill(vc)
                        .frame(width: 6, height: 11)
                    Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))  ◂  \(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                        .font(.system(size: 12.5, weight: .black))
                        .foregroundColor(Z.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .padding(.leading, 12)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9.5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(P5Quad.alt.fill(Z.panel2))
            .overlay(alignment: .leading) { Rectangle().fill(vc).frame(width: 4) }
            .overlay(P5Quad.alt.stroke(Z.ink.opacity(0.22), lineWidth: 1.2))
        }
        .zPanel(padding: 14)
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 日曆風格年份切換器。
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
                    .font(.system(size: 10.5, weight: .black))
                    .foregroundColor(Z.paper.opacity(0.74))
                    .lineLimit(1)
                HStack(alignment: .center, spacing: 8) {
                    Text(verbatim: "\(year)")
                        .font(Z.display(36))
                        .foregroundColor(Z.paper)
                        .contentTransition(.numericText())
                    if year != thisYear {
                        Button {
                            Haptics.tap()
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) { year = thisYear }
                        } label: {
                            Text(t("今年", "Now", "Hoy", "Oggi"))
                                .font(.system(size: 11, weight: .black))
                                .foregroundColor(Z.ink)
                                .padding(.horizontal, 8.5)
                                .padding(.vertical, 3)
                                .background(P5Slant(slant: 4).fill(Z.lime))
                                .overlay(P5Slant(slant: 4).stroke(Z.paper, lineWidth: 1.3))
                        }
                        .buttonStyle(PressStyle())
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                    }
                }
                if let b = birthYear, year >= b {
                    Text(t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(Z.mono(10.5, .bold))
                        .foregroundColor(Z.lime)
                        .contentTransition(.numericText())
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .p5DarkPanel(shape: .banner, padding: 11)
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .black))
                .foregroundColor(Z.ink)
                .frame(width: 40, height: 38)
                .background(P5Slant(slant: 6).fill(Z.lime))
                .overlay(P5Slant(slant: 6).stroke(Z.paper, lineWidth: 1.6))
        }
        .buttonStyle(PressStyle())
    }
}

/// 斜切指令分段切換器（曜墨軌道＋螢光黃綠彈動斜切滑塊）。
struct ZSegment: View {
    let titles: [String]
    @Binding var selection: Int
    var accent: Color = Z.lime
    @Namespace private var segNS

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(titles.enumerated()), id: \.offset) { i, title in
                let on = i == selection
                Button {
                    guard !on else { return }
                    Haptics.tap()
                    dismissKeyboard()
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) { selection = i }
                } label: {
                    Text(title)
                        .font(.system(size: 14, weight: .black))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(on ? Z.ink : Z.paper.opacity(0.72))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if on {
                                P5Slant(slant: 7)
                                    .fill(Z.lime)
                                    .overlay(P5Slant(slant: 7).stroke(Z.paper, lineWidth: 1.5))
                                    .matchedGeometryEffect(id: "segPill", in: segNS)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4.5)
        .background {
            ZStack {
                P5Quad.banner.fill(Z.ink).offset(x: 4, y: 4)
                P5Quad.banner.stroke(Z.paper, style: StrokeStyle(lineWidth: 5, lineJoin: .miter))
                P5Quad.banner.fill(Z.ink)
            }
        }
    }
}
