import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 嚴格只呈現結果（宮位、好／正／壞、果與因、宮位含義），絕不顯示三柱數字與任何推算過程。

struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        let pillShape = Parallelogram(slant: 4 * scale)
        HStack(alignment: .lastTextBaseline, spacing: 3.5 * scale) {
            Text(reading.verdict.glyph(lang))
                .font(.system(size: 15.5 * scale, weight: .black))
                .foregroundColor(reading.verdict.badgeText)
                .padding(.horizontal, 6.5 * scale)
                .padding(.vertical, 1.8 * scale)
                .background(
                    pillShape
                        .fill(reading.verdict.badgeFill)
                        .overlay(
                            pillShape.fill(
                                LinearGradient(colors: [Color.white.opacity(0.24), .clear],
                                               startPoint: .top, endPoint: .bottom)
                            )
                        )
                )
                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 3 * scale }
            Text(verbatim: "\(reading.result)")
                .font(Z.display(35 * scale))
                .foregroundColor(reading.verdict.color)
                .contentTransition(.numericText())
            Text(t.causeParticle)
                .font(.system(size: 10.5 * scale, weight: .heavy))
                .foregroundColor(Z.dim)
            Text(verbatim: "\(reading.cause)")
                .font(Z.display(22.5 * scale))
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
                .foregroundColor(element.color)
                .frame(width: compact ? 19 : 23, height: compact ? 19 : 23)
                .background(Circle().fill(element.color.opacity(0.12)))
                .overlay(Circle().stroke(element.color.opacity(0.28), lineWidth: 0.9))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 7.5 : 8.5, weight: .black))
                .foregroundColor(element.color)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .frame(height: compact ? 17 : 20)
                .background(Capsule().fill(element.color.opacity(0.12)))
                .overlay(Capsule().stroke(element.color.opacity(0.28), lineWidth: 0.9))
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
                .font(Z.display(showElement ? size * 0.53 : size * 0.62))
                .foregroundColor(Z.text)
                .contentTransition(.numericText())
            if showElement {
                Text(e.name(lang))
                    .font(.system(size: lang == .zh ? size * 0.19 : size * 0.135, weight: .bold))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .background(shape.fill(Z.panel2))
        .overlay(
            shape.stroke(highlight ? Z.ink : Z.ink.opacity(0.10), lineWidth: highlight ? 1.8 : 0.95)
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
                .popIn(Double(i) * 0.022)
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
        let lightAccent = (accent == Z.lime || accent == Z.yellowFill)
        let shape = CutCornerShape(tl: 0, tr: 13, br: 0, bl: 13)
        HStack(spacing: 11) {
            PalaceMark(palace: p, lang: lang, size: 44, highlight: highlight)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        let tagShape = Parallelogram(slant: 3.5)
                        Text(verbatim: label)
                            .font(.system(size: 10.5, weight: .black).monospacedDigit())
                            .foregroundColor(highlight ? (lightAccent ? Z.ink : Z.paper) : Z.text.opacity(0.82))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(tagShape.fill(highlight ? accent : Z.panel2))
                            .overlay(tagShape.stroke(Z.ink.opacity(highlight && lightAccent ? 0.14 : 0.08), lineWidth: 0.8))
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
        .padding(.horizontal, 12.5)
        .padding(.vertical, 10.5)
        .background(
            shape
                .fill(highlight ? Color(hex: 0xFCFCF9) : Z.panel)
                .shadow(color: Color.black.opacity(highlight ? 0.05 : 0.025), radius: 8, y: 2)
        )
        .overlay(
            shape
                .stroke(highlight ? Z.ink.opacity(0.32) : Z.ink.opacity(0.075), lineWidth: highlight ? 1.4 : 0.95)
        )
        .contentShape(Rectangle())
    }
}

/// 時間段運勢摘要卡（月運／流年／大運）：雙層嵌框＋光暈標籤＋中性內凹因果槽，克制而高級。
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
        let wellShape = CutCornerShape(tl: 0, tr: 9, br: 0, bl: 9)

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if !tag.isEmpty {
                    HaloBadge(text: tag, color: accent)
                }
                Text(verbatim: title)
                    .font(.system(size: 15.5, weight: .black))
                    .tracking(-0.2)
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11, .semibold))
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5).fill(Z.panel2))
                        .overlay(CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5).stroke(Z.ink.opacity(0.06), lineWidth: 0.8))
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50, showElement: showElement)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 8.5, weight: .black))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7, weight: .black))
                        }
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 6.5)
                        .padding(.vertical, 2)
                        .background(CutCornerShape(tl: 0, tr: 4, br: 0, bl: 4).fill(Z.ink))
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
                        .font(.system(size: 16.5, weight: .black))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Palace.brief(row.palace, lang: lang))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VerdictBadge(reading: row.reading, lang: lang, scale: 0.96)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(vc)
                        .frame(width: 6.5, height: 6.5)
                    Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))  ◂  \(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                        .font(.system(size: 12.5, weight: .heavy))
                        .foregroundColor(Z.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(Z.dim)
                    .padding(.leading, 12.5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9.5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(wellShape.fill(Z.panel2))
            .overlay(wellShape.stroke(Z.ink.opacity(0.06), lineWidth: 0.85))
        }
        .zPanel(vc)
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 年份切換器（Animate UI Sliding Number 滾動數字過渡）。
struct YearStepper: View {
    @Binding var year: Int
    let title: String
    let lang: Lang
    var birthYear: Int? = nil

    private var thisYear: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }

    var body: some View {
        let t = T(lang)
        let outer = CutCornerShape.zzz(15)
        let inner = CutCornerShape.zzz(12.5)
        HStack(spacing: 10) {
            stepButton("chevron.left") { year -= 1 }
            VStack(spacing: 1.5) {
                Text(title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                Text(verbatim: "\(year)")
                    .font(Z.display(34))
                    .foregroundColor(Z.text)
                    .contentTransition(.numericText())
                if let b = birthYear, year >= b {
                    Text(t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(Z.mono(10.5, .semibold))
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .padding(9)
        .background(
            inner
                .fill(Z.panel)
                .overlay(inner.stroke(Z.ink.opacity(0.055), lineWidth: 0.8))
        )
        .padding(2.5)
        .background(
            outer
                .fill(Z.bezel.opacity(0.75))
                .shadow(color: Color.black.opacity(0.038), radius: 12, y: 4)
        )
        .overlay(outer.stroke(Z.ink.opacity(0.075), lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            if year != thisYear {
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { year = thisYear }
                } label: {
                    Text(t("回到今年", "This year", "Este año", "Quest'anno"))
                        .font(.system(size: 10.5, weight: .black))
                        .foregroundColor(Z.ink)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2.5)
                        .background(Parallelogram(slant: 4).fill(Z.lime))
                        .overlay(Parallelogram(slant: 4).stroke(Z.ink.opacity(0.16), lineWidth: 0.9))
                        .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                }
                .offset(x: -8, y: -9)
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        let btnShape = CutCornerShape.zzz(9)
        return Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.84)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 40, height: 40)
                .background(btnShape.fill(Z.panel2))
                .overlay(btnShape.stroke(Z.ink.opacity(0.085), lineWidth: 0.9))
        }
        .buttonStyle(PressStyle())
    }
}

/// 滑動分段切換器（Motion Primitives / Animate UI Animated Tabs：凹槽軌道＋物理滑塊）。
struct ZSegment: View {
    let titles: [String]
    @Binding var selection: Int
    var accent: Color = Z.lime
    @Namespace private var segNS

    var body: some View {
        let trackShape = CutCornerShape.zzz(13)
        let pillShape = CutCornerShape.zzz(10)
        HStack(spacing: 4) {
            ForEach(Array(titles.enumerated()), id: \.offset) { i, title in
                let on = i == selection
                Button {
                    guard !on else { return }
                    Haptics.tap()
                    dismissKeyboard()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { selection = i }
                } label: {
                    Text(title)
                        .font(.system(size: 13.5, weight: on ? .black : .bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(on ? Z.text : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if on {
                                pillShape
                                    .fill(Z.panel)
                                    .shadow(color: Color.black.opacity(0.065), radius: 6, y: 2)
                                    .shadow(color: Color.black.opacity(0.025), radius: 1, y: 1)
                                    .overlay(pillShape.stroke(Z.ink.opacity(0.08), lineWidth: 0.85))
                                    .matchedGeometryEffect(id: "segPill", in: segNS)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3.5)
        .background(trackShape.fill(Z.bezel.opacity(0.88)))
        .overlay(trackShape.stroke(Z.ink.opacity(0.07), lineWidth: 1))
    }
}
