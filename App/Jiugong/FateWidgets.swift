import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 簡潔統一，嚴格只呈現判讀結果。

struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        HStack(alignment: .lastTextBaseline, spacing: 3.5 * scale) {
            Text(reading.verdict.glyph(lang))
                .font(.system(size: 15 * scale, weight: .black))
                .foregroundColor(reading.verdict.badgeText)
                .padding(.horizontal, 6.5 * scale)
                .padding(.vertical, 2 * scale)
                .background(RoundedRectangle(cornerRadius: 6 * scale, style: .continuous).fill(reading.verdict.badgeFill))
                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 2.5 * scale }
            Text(verbatim: "\(reading.result)")
                .font(Z.display(34 * scale))
                .foregroundColor(reading.verdict.color)
            Text(t.causeParticle)
                .font(.system(size: 11 * scale, weight: .bold))
                .foregroundColor(Z.dim)
            Text(verbatim: "\(reading.cause)")
                .font(Z.display(22 * scale))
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
                .font(.system(size: compact ? 10 : 11.5, weight: .bold))
                .foregroundColor(Z.paper)
                .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                .background(Circle().fill(element.color))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 7.5 : 9, weight: .bold))
                .foregroundColor(Z.paper)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .frame(height: compact ? 16 : 20)
                .background(Capsule().fill(element.color))
                .fixedSize()
        }
    }
}

/// 宮位標記：圓角方塊，上為宮位數字、下為五行，所有宮位樣式一致。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 44

    var body: some View {
        let e = Element.of(palace: palace)
        VStack(spacing: 0) {
            Text(verbatim: "\(palace)")
                .font(Z.display(size * 0.52))
                .foregroundColor(Z.text)
            Text(e.name(lang))
                .font(.system(size: lang == .zh ? size * 0.21 : size * 0.145, weight: .bold))
                .foregroundColor(e.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(width: size, height: size)
        .background(RoundedRectangle(cornerRadius: size * 0.26, style: .continuous).fill(Z.panel2))
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .stroke(e.color.opacity(0.42), lineWidth: 1.1)
        )
    }
}

// MARK: - 十二宮列表（一列一宮，十二宮完全一致）

struct PalaceList: View {
    let rows: [PalaceRow]
    let lang: Lang
    let onTap: (Int, PalaceRow) -> Void

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                Button {
                    Haptics.tap()
                    onTap(i, r)
                } label: {
                    RowLine(row: r, lang: lang)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(i) * 0.02)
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

    var body: some View {
        let p = palace ?? row.palace
        HStack(spacing: 12) {
            PalaceMark(palace: p, lang: lang, size: 44)
            VStack(alignment: .leading, spacing: 2.5) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(highlight ? Z.ink : Z.paper)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 1.5)
                            .background(Capsule().fill(highlight ? Z.lime : Z.ink.opacity(0.82)))
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Text(Palace.brief(p, lang: lang))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Z.dim)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            VerdictBadge(reading: row.reading, lang: lang, scale: 0.84)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(Z.panel)
                .shadow(color: Color.black.opacity(0.025), radius: 6, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(highlight ? Z.ink.opacity(0.45) : Z.line.opacity(0.9), lineWidth: highlight ? 1.4 : 1)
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
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11.5))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9, weight: .bold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7, weight: .bold))
                        }
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 6.5)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Z.ink))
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
                VerdictBadge(reading: row.reading, lang: lang, scale: 0.96)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))  ·  \(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(vc)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(vc.opacity(0.065)))
        }
        .zPanel()
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 年份切換器（按鈕與重置標籤全部內建對齊，不超出邊框）。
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
                HStack(spacing: 6) {
                    Text(verbatim: "\(year)")
                        .font(Z.display(30))
                        .foregroundColor(Z.text)
                    if year != thisYear {
                        Button {
                            Haptics.tap()
                            withAnimation { year = thisYear }
                        } label: {
                            Text(t("今年", "Now", "Hoy", "Oggi"))
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(Z.ink)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2.5)
                                .background(Capsule().fill(Z.lime))
                        }
                    }
                }
                if let b = birthYear, year >= b {
                    Text("\(title) · " + t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                } else {
                    Text(title)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { year += 1 }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Z.panel))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Z.line, lineWidth: 1))
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.15)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 38, height: 38)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Z.panel2))
                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

/// 對稱圓角分段切換器。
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
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) { selection = i }
                } label: {
                    Text(title)
                        .font(.system(size: 14, weight: on ? .bold : .semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundColor(on ? Z.ink : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if on {
                                RoundedRectangle(cornerRadius: 11, style: .continuous)
                                    .fill(Z.lime)
                                    .matchedGeometryEffect(id: "seg", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Z.panel))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Z.line, lineWidth: 1))
    }
}
