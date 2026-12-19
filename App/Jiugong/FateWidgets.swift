import SwiftUI
import JiugongCore

// 命盤與運勢共用元件 —— 書卷印章式排版，數字等寬對齊，嚴格只呈現判讀結果。

/// 印章式判讀徽章：左側「好／正／壞」方章，右側等寬對齊「果 · 因」。
struct VerdictBadge: View {
    let reading: Reading
    let lang: Lang
    var scale: CGFloat = 1

    var body: some View {
        let t = T(lang)
        let vc = reading.verdict.color
        HStack(alignment: .center, spacing: 6 * scale) {
            // 傳統圓角方印章
            Text(reading.verdict.glyph(lang))
                .font(Z.serif(14 * scale, .bold))
                .foregroundColor(Z.paper)
                .frame(width: 25 * scale, height: 25 * scale)
                .background(
                    RoundedRectangle(cornerRadius: 6 * scale, style: .continuous)
                        .fill(vc)
                )

            HStack(alignment: .firstTextBaseline, spacing: 3 * scale) {
                Text(verbatim: "\(reading.result)")
                    .font(Z.numeral(24 * scale, .bold))
                    .foregroundColor(vc)
                    .frame(minWidth: 25 * scale, alignment: .trailing)

                Text(t.causeParticle)
                    .font(.system(size: 11 * scale, weight: .semibold))
                    .foregroundColor(Z.dim)

                Text(verbatim: "\(reading.cause)")
                    .font(Z.numeral(18 * scale, .semibold))
                    .foregroundColor(Z.text)
                    .frame(minWidth: 20 * scale, alignment: .leading)
            }
        }
        .padding(.horizontal, 8 * scale)
        .padding(.vertical, 5 * scale)
        .background(
            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .fill(reading.verdict.softWash)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10 * scale, style: .continuous)
                .stroke(vc.opacity(0.22), lineWidth: 0.8)
        )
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
                .font(Z.serif(compact ? 10.5 : 12, .bold))
                .foregroundColor(element.color)
                .frame(width: compact ? 19 : 23, height: compact ? 19 : 23)
                .background(Circle().fill(element.color.opacity(0.12)))
                .overlay(Circle().stroke(element.color.opacity(0.35), lineWidth: 0.8))
        } else {
            Text(element.name(lang).uppercased())
                .font(.system(size: compact ? 8 : 9.5, weight: .bold))
                .foregroundColor(element.color)
                .lineLimit(1)
                .padding(.horizontal, 6)
                .frame(height: compact ? 16 : 20)
                .background(Capsule().fill(element.color.opacity(0.12)))
                .overlay(Capsule().stroke(element.color.opacity(0.35), lineWidth: 0.8))
                .fixedSize()
        }
    }
}

/// 宮位圓角方章：上為襯線宮位數字，下為五行細標。
struct PalaceMark: View {
    let palace: Int
    let lang: Lang
    var size: CGFloat = 46

    var body: some View {
        let e = Element.of(palace: palace)
        VStack(spacing: 1) {
            Text(verbatim: "\(palace)")
                .font(Z.numeral(size * 0.44, .bold))
                .foregroundColor(Z.text)
            Text(e.name(lang))
                .font(.system(size: lang == .zh ? size * 0.21 : size * 0.145, weight: .semibold))
                .foregroundColor(e.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(width: size, height: size)
        .background(
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(Z.panel2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .stroke(Z.line, lineWidth: 1)
        )
    }
}

// MARK: - 十二宮列表（一列一宮，十二宮完全統一無例外）

struct PalaceList: View {
    let rows: [PalaceRow]
    let lang: Lang
    let onTap: (Int, PalaceRow) -> Void

    var body: some View {
        VStack(spacing: 9) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                Button {
                    Haptics.tap()
                    onTap(i, r)
                } label: {
                    RowLine(row: r, lang: lang)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(i) * 0.018)
            }
        }
    }
}

/// 單列宮位顯示（十二列欄位與右側印章垂直嚴絲合縫對齊）。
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

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    if let label = label, !label.isEmpty {
                        Text(verbatim: label)
                            .font(Z.mono(11, .bold))
                            .foregroundColor(highlight ? Z.paper : Z.text)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(highlight ? Z.vermilion : Z.panel2)
                            )
                    }
                    Text(Palace.shortName(p, lang: lang))
                        .font(Z.serif(16, .bold))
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

            VerdictBadge(reading: row.reading, lang: lang, scale: 0.90)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Z.panel)
                .shadow(color: Color(hex: 0x3A2E20, alpha: 0.03), radius: 7, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(highlight ? Z.vermilion.opacity(0.55) : Z.line, lineWidth: highlight ? 1.4 : 1)
        )
        .contentShape(Rectangle())
    }
}

/// 雙層書籤式時間運勢卡（月運／流年／大運）。
struct SummaryCard: View {
    let tag: String
    let title: String
    let caption: String?
    let row: PalaceRow
    let lang: Lang
    var accent: Color = Z.vermilion
    var palaceHint: String? = nil
    let onTap: () -> Void
    var onPalaceTap: (() -> Void)? = nil

    var body: some View {
        let t = T(lang)
        let vc = row.reading.verdict.color
        VStack(alignment: .leading, spacing: 12) {
            // 頂欄：時段章與期限
            HStack(spacing: 8) {
                if !tag.isEmpty {
                    SealTag(text: tag, color: accent)
                }
                Text(verbatim: title)
                    .font(Z.serif(16, .bold))
                    .foregroundColor(Z.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 0)
                if let caption = caption {
                    Text(verbatim: caption)
                        .font(Z.mono(11.5, .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
            }

            // 中欄：宮位印記 ＋ 宮名簡介 ＋ 右側判讀方章
            HStack(spacing: 12) {
                VStack(spacing: 5) {
                    PalaceMark(palace: row.palace, lang: lang, size: 50)
                    if let hint = palaceHint {
                        HStack(spacing: 2) {
                            Text(hint)
                                .font(.system(size: 9.5, weight: .bold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 7.5, weight: .bold))
                        }
                        .foregroundColor(Z.vermilion)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(Z.vermilion.opacity(0.10)))
                        .overlay(Capsule().stroke(Z.vermilion.opacity(0.30), lineWidth: 0.8))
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
                        .font(Z.serif(18, .bold))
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

            HairlineDivider()

            // 底欄：因 ──▸ 果 清晰流向與果宮關鍵詞
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("\(t.causeWord) \(t.palaceNamed(row.reading.cause))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Z.text.opacity(0.82))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(vc)
                    Text("\(t.effectWord) \(t.palaceNamed(row.reading.result))")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(vc)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.75)

                Text(Palace.brief(row.reading.result, lang: lang))
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .zPanel()
        .contentShape(Rectangle())
        .onTapGesture {
            Haptics.tap()
            onTap()
        }
    }
}

/// 內嵌對齊式年份切換器。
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
                HStack(spacing: 8) {
                    Text(verbatim: "\(year)")
                        .font(Z.numeral(28, .bold))
                        .foregroundColor(Z.text)
                    if year != thisYear {
                        Button {
                            Haptics.tap()
                            withAnimation { year = thisYear }
                        } label: {
                            Text(t("今年", "Now", "Hoy", "Oggi"))
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(Z.vermilion)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 3)
                                .background(Capsule().fill(Z.vermilion.opacity(0.11)))
                        }
                    }
                }
                if let b = birthYear, year >= b {
                    Text("\(title) · " + t("\(year - b)歲", "age \(year - b)", "\(year - b) años", "\(year - b) anni"))
                        .font(.system(size: 11.5, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                } else {
                    Text(title)
                        .font(.system(size: 11.5, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)

            stepButton("chevron.right") { year += 1 }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Z.panel))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Z.line, lineWidth: 1))
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.15)) { action() }
        } label: {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Z.panel2))
                .overlay(Circle().stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

/// 膠囊式分段切換器（大運／流年／月運）。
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
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) { selection = i }
                } label: {
                    Text(title)
                        .font(Z.serif(14.5, on ? .bold : .medium))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .foregroundColor(on ? Z.paper : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9.5)
                        .background {
                            if on {
                                Capsule()
                                    .fill(Z.vermilion)
                                    .matchedGeometryEffect(id: "seg", in: ns)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().fill(Z.panel))
        .overlay(Capsule().stroke(Z.line, lineWidth: 1))
    }
}
