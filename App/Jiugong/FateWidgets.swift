import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 嚴格只呈現結果（宮位、好／正／壞、果與因、宮位含義），絕不顯示三柱數字與任何推算過程。

/// 精工柔光判定膠囊（Cult UI Halo Status Pill：乾淨對齊、絕不歪斜擁擠）
struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        let v = reading.verdict
        HStack(spacing: 5 * scale) {
            Text(v.glyph(lang))
                .font(.system(size: 11.5 * scale, weight: .bold))
                .foregroundColor(v.badgeText)
                .padding(.horizontal, 6.5 * scale)
                .padding(.vertical, 2.5 * scale)
                .background(Capsule().fill(v.badgeFill))

            HStack(alignment: .firstTextBaseline, spacing: 2.5 * scale) {
                Text(verbatim: "\(reading.result)")
                    .font(Z.display(18.5 * scale))
                    .foregroundColor(v.color)
                    .contentTransition(.numericText())
                Text(t.causeParticle)
                    .font(.system(size: 10.5 * scale, weight: .semibold))
                    .foregroundColor(Z.dim)
                Text(verbatim: "\(reading.cause)")
                    .font(Z.display(15 * scale))
                    .foregroundColor(Z.text)
                    .contentTransition(.numericText())
            }
        }
        .padding(.leading, 4 * scale)
        .padding(.trailing, 9.5 * scale)
        .padding(.vertical, 4 * scale)
        .background(Capsule().fill(v.softFill))
        .overlay(Capsule().stroke(v.color.opacity(0.20), lineWidth: 0.8))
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
                .font(.system(size: compact ? 10.5 : 11.5, weight: .semibold))
                .foregroundColor(element.color)
                .frame(width: compact ? 20 : 24, height: compact ? 20 : 24)
                .background(Circle().fill(element.color.opacity(0.11)))
                .overlay(Circle().stroke(element.color.opacity(0.22), lineWidth: 0.75))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 8 : 9, weight: .bold))
                .foregroundColor(element.color)
                .lineLimit(1)
                .padding(.horizontal, 7)
                .frame(height: compact ? 18 : 21)
                .background(Capsule().fill(element.color.opacity(0.11)))
                .overlay(Capsule().stroke(element.color.opacity(0.22), lineWidth: 0.75))
                .fixedSize()
        }
    }
}

/// 連續圓角宮位方磚：支援純數字模式（今日運勢無五行）與完整模式；十二宮邊框完全統一無例外。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 46
    var highlight = false
    var showElement = true

    var body: some View {
        let e = Element.of(palace: palace)
        let shape = RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
        VStack(spacing: showElement ? 1 : 0) {
            Text(verbatim: "\(palace)")
                .font(Z.display(showElement ? size * 0.44 : size * 0.50))
                .foregroundColor(highlight ? Z.paper : Z.text)
                .contentTransition(.numericText())
            if showElement {
                Text(e.name(lang))
                    .font(.system(size: lang == .zh ? size * 0.19 : size * 0.14, weight: .medium))
                    .foregroundColor(highlight ? Z.paper.opacity(0.8) : Z.dim)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .frame(width: size, height: size)
        .background(shape.fill(highlight ? Z.ink : Z.panel2))
        .overlay(
            shape.stroke(highlight ? Color.clear : Color.black.opacity(0.055), lineWidth: 0.8)
        )
    }
}

// MARK: - 十二宮列表（一列一宮，十二列視覺完全一致）

struct PalaceList: View {
    let rows: [PalaceRow]
    let lang: Lang
    var highlightIndex: Int? = nil
    var accent: Color = Z.ink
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
    var accent: Color = Z.ink

    var body: some View {
        let p = palace ?? row.palace
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        HStack(spacing: 12) {
            PalaceMark(palace: p, lang: lang, size: 44, highlight: highlight)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(.system(size: 11, weight: .bold).monospacedDigit())
                            .foregroundColor(highlight ? Z.paper : Z.text.opacity(0.82))
                            .padding(.horizontal, 7.5)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(highlight ? Z.ink : Z.panel2))
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Text(Palace.brief(p, lang: lang))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Z.dim)
                    .lineLimit(2)
            }
            Spacer(minLength: 4)
            VerdictBadge(reading: row.reading, lang: lang, scale: 0.92)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(
            shape
                .fill(Z.panel)
                .shadow(color: Color.black.opacity(highlight ? 0.055 : 0.03), radius: 12, y: 4)
                .shadow(color: Color.black.opacity(0.018), radius: 2, y: 1)
        )
        .overlay(
            shape.stroke(highlight ? Z.ink.opacity(0.28) : Color.black.opacity(0.05), lineWidth: highlight ? 1.25 : 0.75)
        )
        .contentShape(Rectangle())
    }
}

/// 時間段運勢摘要卡（月運／流年／大運）：純白連續超橢圓＋柔光膠囊＋內凹因果槽。
struct SummaryCard: View {
    let tag: String
    let title: String
    let caption: String?
    let row: PalaceRow
    let lang: Lang
    var accent: Color = Z.ink
    var palaceHint: String? = nil
    var showElement: Bool = true
    let onTap: () -> Void
    var onPalaceTap: (() -> Void)? = nil

    var body: some View {
        let t = T(lang)
        let vc = row.reading.verdict.color
        let wellShape = RoundedRectangle(cornerRadius: 14, style: .continuous)

        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 8) {
                if !tag.isEmpty {
                    HaloBadge(text: tag, color: accent)
                }
                Text(verbatim: title)
                    .font(.system(size: 15.5, weight: .bold))
                    .tracking(-0.2)
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(.system(size: 11.5, weight: .medium).monospacedDigit())
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 5) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50, showElement: showElement)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9.5, weight: .semibold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7.5, weight: .bold))
                        }
                        .foregroundColor(Z.text)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(Z.panel2))
                        .overlay(Capsule().stroke(Color.black.opacity(0.07), lineWidth: 0.7))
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
                        .font(.system(size: 16.5, weight: .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Palace.brief(row.palace, lang: lang))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                VerdictBadge(reading: row.reading, lang: lang, scale: 1.0)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6.5) {
                    Circle()
                        .fill(vc)
                        .frame(width: 6, height: 6)
                    Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))  ←  \(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(Z.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Z.dim)
                    .padding(.leading, 12.5)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(wellShape.fill(Z.panel2))
        }
        .zPanel(cut: 22, padding: 15)
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 年份切換器（Animate UI 圓體數字滾動過渡）。
struct YearStepper: View {
    @Binding var year: Int
    let title: String
    let lang: Lang
    var birthYear: Int? = nil

    private var thisYear: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }

    var body: some View {
        let t = T(lang)
        HStack(spacing: 12) {
            stepButton("chevron.left") { year -= 1 }
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
                HStack(alignment: .center, spacing: 7) {
                    Text(verbatim: "\(year)")
                        .font(Z.display(28))
                        .foregroundColor(Z.text)
                        .contentTransition(.numericText())
                    if year != thisYear {
                        Button {
                            Haptics.tap()
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) { year = thisYear }
                        } label: {
                            Text(t("今年", "Now", "Hoy", "Oggi"))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(Z.paper)
                                .padding(.horizontal, 8.5)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Z.ink))
                        }
                        .buttonStyle(PressStyle())
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                    }
                }
                if let b = birthYear, year >= b {
                    Text(t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .zPanel(cut: 20, padding: 11)
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Z.text)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Z.panel2))
                .overlay(Circle().stroke(Color.black.opacity(0.055), lineWidth: 0.8))
        }
        .buttonStyle(PressStyle())
    }
}

/// 物理滑動分段切換器（Motion Primitives / Animate UI Animated Tabs）
struct ZSegment: View {
    let titles: [String]
    @Binding var selection: Int
    var accent: Color = Z.ink
    @Namespace private var segNS

    var body: some View {
        let trackShape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let pillShape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        HStack(spacing: 3) {
            ForEach(Array(titles.enumerated()), id: \.offset) { i, title in
                let on = i == selection
                Button {
                    guard !on else { return }
                    Haptics.tap()
                    dismissKeyboard()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { selection = i }
                } label: {
                    Text(title)
                        .font(.system(size: 13.5, weight: on ? .bold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundColor(on ? Z.text : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if on {
                                pillShape
                                    .fill(Z.panel)
                                    .shadow(color: Color.black.opacity(0.075), radius: 6, y: 2)
                                    .shadow(color: Color.black.opacity(0.03), radius: 1, y: 1)
                                    .matchedGeometryEffect(id: "segPill", in: segNS)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3.5)
        .background(trackShape.fill(Z.track))
        .overlay(trackShape.stroke(Color.black.opacity(0.045), lineWidth: 0.8))
    }
}
