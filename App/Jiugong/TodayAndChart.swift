import SwiftUI
import JiugongCore

// MARK: - 今日

struct TodayView: View {
    @EnvironmentObject var state: AppState
    let owner: Profile
    let destiny: Destiny
    @State private var date = Date()
    @State private var detail: DetailItem?
    @State private var aspectsPeriod: LuckPeriod?
    @State private var previewPalace: PalacePreviewItem?

    private var cal: Calendar { Calendar(identifier: .gregorian) }

    var body: some View {
        let t = state.t
        let lang = state.lang
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let y = c.year ?? 2026, m = c.month ?? 1, d = c.day ?? 1
        let fortune = destiny.dayFortune(month: m, day: d)
        let yearRow = destiny.year(y)
        let monthRow = destiny.month(m, year: y).row
        let luck = destiny.luckPeriod(containing: y)

        ScreenScaffold {
            ScreenHeader(title: t("今日運勢", "Today", "Hoy", "Oggi"),
                         trailing: String(format: "%04d.%02d.%02d", y, m, d))

            HeroProfileCard(owner: owner, destiny: destiny, year: y)
                .popIn()

            DateStrip(date: $date)

            DayNightCard(fortune: fortune, month: m, day: d) { p, label, col in
                previewPalace = PalacePreviewItem(palace: p, tag: label, accent: col)
            }
            .popIn(0.03)

            SummaryCard(tag: t("月運", "MONTH", "MES", "MESE"),
                        title: t("\(m)月月運", "\(t.month(m)) — Monthly", "\(t.month(m)) — Mensual", "\(t.month(m)) — Mensile"),
                        caption: t("\(y)年 第\(m)月", "\(t.month(m)) \(y)", "Mes \(m) · \(y)", "Mese \(m) · \(y)"),
                        row: monthRow, lang: lang, accent: Z.celadon) {
                detail = DetailItem(row: monthRow, context: t("\(y)年\(m)月 月運", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"))
            }
            .popIn(0.05)

            SummaryCard(tag: t("流年", "YEAR", "AÑO", "ANNO"),
                        title: t("\(y)年流年", "\(y) — Annual", "\(y) — Anual", "\(y) — Annuale"),
                        caption: t("全年運勢", "Full year", "Todo el año", "Tutto l'anno"),
                        row: yearRow, lang: lang, accent: Z.vermilion) {
                detail = DetailItem(row: yearRow, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
            }
            .popIn(0.07)

            SummaryCard(tag: t("大運", "PILLAR", "PILAR", "PILASTRO"),
                        title: t("當前大運", "Current Pillar", "Pilar Actual", "Pilastro Attuale"),
                        caption: luck.span,
                        row: luck.row, lang: lang, accent: Z.ochre,
                        palaceHint: t("十二方面", "12 ASPECTS", "12 ASPECTOS", "12 ASPETTI")) {
                detail = DetailItem(row: luck.row, triggers: .luck(luck, in: destiny), context: t("大運 \(luck.span)", "Pillar \(luck.span)", "Pilar \(luck.span)", "Pilastro \(luck.span)"))
            } onPalaceTap: {
                aspectsPeriod = luck
            }
            .popIn(0.09)
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
        .sheet(item: $aspectsPeriod) { p in
            LuckAspectsView(period: p, destiny: destiny).environmentObject(state)
        }
        .sheet(item: $previewPalace) { item in
            PalaceInfoSheet(item: item).environmentObject(state)
        }
    }
}

/// 命書名帖主卡：左側雙圈羅盤靈數章，右側生辰歲數與九型人格。
struct HeroProfileCard: View {
    @EnvironmentObject var state: AppState
    let owner: Profile
    let destiny: Destiny
    let year: Int
    @State private var showType = false

    var body: some View {
        let t = state.t
        let lang = state.lang
        let type = Enneagram.type(forLifeNumber: destiny.lifeNumber)
        let accent = Z.typeColor(type)
        let age = max(0, year - destiny.birth.year)

        Button {
            Haptics.tap()
            showType = true
        } label: {
            HStack(spacing: 15) {
                // 左側雙圈靈數圓章
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(0.08))
                            .frame(width: 78, height: 78)
                        Circle()
                            .stroke(accent.opacity(0.45), lineWidth: 1.3)
                            .frame(width: 78, height: 78)
                        Circle()
                            .stroke(accent.opacity(0.18), lineWidth: 0.9)
                            .frame(width: 68, height: 68)
                        VStack(spacing: 0) {
                            Text(t.lifeNumber)
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundColor(Z.dim)
                            Text(verbatim: "\(destiny.lifeNumber)")
                                .font(Z.numeral(38, .bold))
                                .foregroundColor(accent)
                        }
                    }
                    Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundColor(accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(accent.opacity(0.10)))
                }

                // 右側名帖內容
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(owner.displayName(lang))
                            .font(Z.serif(21, .bold))
                            .foregroundColor(Z.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 4)
                        SealTag(text: Enneagram.label(type, lang: lang), color: accent, filled: false, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + " · " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    HairlineDivider()
                        .padding(.vertical, 2)

                    HStack(alignment: .center, spacing: 6) {
                        VStack(alignment: .leading, spacing: 2.5) {
                            Text(Enneagram.name(type, lang: lang))
                                .font(Z.serif(lang == .zh ? 17.5 : 15.5, .bold))
                                .foregroundColor(accent)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 11.5, weight: .regular))
                                .foregroundColor(Z.dim)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        Spacer(minLength: 2)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Z.dim.opacity(0.7))
                    }
                }
            }
            .zPanel(padding: 15)
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showType) {
            EnneagramDetailView(type: type).environmentObject(state)
        }
    }
}

struct DateStrip: View {
    @EnvironmentObject var state: AppState
    @Binding var date: Date
    private var cal: Calendar { Calendar(identifier: .gregorian) }

    var body: some View {
        let t = state.t
        HStack(spacing: 8) {
            stepButton("chevron.left") { shift(-1) }
            HStack(spacing: 8) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .environment(\.locale, state.lang.locale)
                    .environment(\.calendar, cal)
                    .colorScheme(.light)
                    .tint(Z.vermilion)
                if !cal.isDateInToday(date) {
                    Button {
                        Haptics.tap()
                        withAnimation { date = Date() }
                    } label: {
                        Text(t("今日", "Today", "Hoy", "Oggi"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Z.vermilion)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Z.vermilion.opacity(0.11)))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { shift(1) }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Z.panel))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Z.line, lineWidth: 1))
    }

    private func shift(_ v: Int) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.16)) {
            date = cal.date(byAdding: .day, value: v, to: date) ?? date
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Z.panel2))
                .overlay(Circle().stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

/// 晝夜雙宮曆卡：左晝（晨金）右夜（暮靛），版面清雅，無多餘提示字。
struct DayNightCard: View {
    @EnvironmentObject var state: AppState
    let fortune: DayFortune
    let month: Int
    let day: Int
    var onSelectPalace: (Int, String, Color) -> Void

    var body: some View {
        let t = state.t
        let dayLabel = t("白天日運", "Daytime", "Día", "Giorno")
        let nightLabel = t("晚上日運", "Night", "Noche", "Notte")
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                SealTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), color: Z.vermilion)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(Z.serif(14.5, .bold))
                    .foregroundColor(Z.text)
                Spacer()
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)
            .background(Z.panel2.opacity(0.75))

            HairlineDivider()

            HStack(spacing: 0) {
                half(icon: "sun.max.fill", label: dayLabel, palace: fortune.dayPalace,
                     color: Z.ochre, bg: Color(hex: 0xFFFDF8)) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Z.ochre)
                }
                Rectangle().fill(Z.line).frame(width: 0.8)
                half(icon: "moon.stars.fill", label: nightLabel, palace: fortune.nightPalace,
                     color: Z.indigo, bg: Color(hex: 0xF9FAFE)) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Z.indigo)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Z.line, lineWidth: 1))
        .shadow(color: Color(hex: 0x3A2E20, alpha: 0.045), radius: 12, x: 0, y: 4)
    }

    private func half(icon: String, label: String, palace: Int, color: Color, bg: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(color)
                    Text(label)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    ElementTag(element: Element.of(palace: palace), lang: lang, compact: true)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: "\(palace)")
                        .font(Z.numeral(44, .bold))
                        .foregroundColor(color)
                    Text(state.t("宮", "Pal.", "Pal.", "Pal."))
                        .font(Z.serif(13, .bold))
                        .foregroundColor(Z.dim)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(Z.serif(16, .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(Palace.brief(palace, lang: lang))
                        .font(.system(size: 11.5, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineSpacing(2)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(15)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(bg)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 命盤（十二宮完全統一無例外框）

struct ChartScreen: View {
    @EnvironmentObject var state: AppState
    let owner: Profile
    let destiny: Destiny
    @State private var detail: DetailItem?

    var body: some View {
        let t = state.t
        let lang = state.lang
        let accent = Z.typeColor(Enneagram.type(forLifeNumber: destiny.lifeNumber))
        let b = destiny.birth

        ScreenScaffold {
            ScreenHeader(title: t("本命命盤", "Natal Chart", "Carta Natal", "Carta Natale"),
                         accent: accent)

            HStack(spacing: 0) {
                stat(t.lifeNumber, "\(destiny.lifeNumber)", accent, isNum: true)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text, isNum: false)
                divider
                stat(t("出生日期", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text, isDate: true)
            }
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Z.panel))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Z.line, lineWidth: 1))
            .shadow(color: Color(hex: 0x3A2E20, alpha: 0.045), radius: 12, x: 0, y: 4)
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.03)

            HStack(alignment: .center) {
                SectionHeader(title: t("十二宮盤", "The Twelve Palaces", "Los Doce Palacios", "I Dodici Palazzi"),
                              accent: accent)
                HStack(spacing: 6) {
                    legend(.good)
                    legend(.neutral)
                    legend(.bad)
                }
                .fixedSize()
            }

            PalaceList(rows: destiny.natalChart, lang: lang) { _, r in
                detail = DetailItem(row: r, triggers: .natal(r, in: destiny), context: t("本命", "Natal", "Natal", "Natale"))
            }
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
    }

    private var divider: some View {
        Rectangle().fill(Z.line).frame(width: 0.8, height: 38)
    }

    private func stat(_ label: String, _ value: String, _ color: Color, isNum: Bool = false, isDate: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(isNum ? Z.numeral(28, .bold) : (isDate ? Z.mono(14.5, .semibold) : Z.serif(18, .bold)))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .frame(height: 32)
        }
        .frame(maxWidth: .infinity)
    }

    private func legend(_ v: Verdict) -> some View {
        HStack(spacing: 3) {
            Text(v.glyph(state.lang))
                .font(Z.serif(11, .bold))
                .foregroundColor(Z.paper)
                .frame(width: 19, height: 19)
                .background(RoundedRectangle(cornerRadius: 4.5, style: .continuous).fill(v.color))
            if state.lang != .zh {
                Text(state.t.verdict(v))
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundColor(Z.dim)
            }
        }
    }
}
