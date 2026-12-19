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
            ScreenHeader(title: t("今日運勢", "Today", "Hoy", "Oggi"))

            HeroProfileCard(owner: owner, destiny: destiny, year: y)
                .popIn()

            DateStrip(date: $date)

            DayNightCard(fortune: fortune, month: m, day: d) { p, label, col in
                previewPalace = PalacePreviewItem(palace: p, tag: label, accent: col)
            }
            .popIn(0.03)

            SummaryCard(tag: t("月運", "MONTH", "MES", "MESE"),
                        title: t("\(m)月月運", "\(t.month(m)) — Monthly", "\(t.month(m)) — Mensual", "\(t.month(m)) — Mensile"),
                        caption: t("\(y)年\(m)月", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"),
                        row: monthRow, lang: lang, accent: Z.cyan) {
                detail = DetailItem(row: monthRow, context: t("\(y)年\(m)月 月運", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"))
            }
            .popIn(0.05)

            SummaryCard(tag: t("流年", "YEAR", "AÑO", "ANNO"),
                        title: t("\(y)年流年", "\(y) — Annual", "\(y) — Anual", "\(y) — Annuale"),
                        caption: "\(y)",
                        row: yearRow, lang: lang, accent: Z.lime) {
                detail = DetailItem(row: yearRow, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
            }
            .popIn(0.07)

            SummaryCard(tag: t("大運", "PILLAR", "PILAR", "PILASTRO"),
                        title: t("當前大運", "Current Pillar", "Pilar Actual", "Pilastro Attuale"),
                        caption: luck.span,
                        row: luck.row, lang: lang, accent: Z.orange,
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

/// 簡潔雙欄命主卡。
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
            HStack(spacing: 14) {
                VStack(spacing: 3) {
                    Text(t.lifeNumber)
                        .font(.system(size: 10.5, weight: .bold))
                        .foregroundColor(Z.paper.opacity(0.88))
                    Text(verbatim: "\(destiny.lifeNumber)")
                        .font(Z.display(72))
                        .foregroundColor(Z.paper)
                        .frame(height: 64)
                    Text("\(t.lifePalace)·\(Palace.shortName(destiny.lifeNumber, lang: lang))")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(Capsule().fill(Z.paper))
                }
                .frame(width: 98)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(LinearGradient(colors: [accent, accent.opacity(0.84)], startPoint: .topLeading, endPoint: .bottomTrailing))
                )

                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(owner.displayName(lang))
                            .font(.system(size: 20, weight: .black))
                            .foregroundColor(Z.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Spacer(minLength: 4)
                        SkewTag(text: Enneagram.label(type, lang: lang), bg: Z.panel2, fg: Z.text, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + " · " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Spacer(minLength: 2)

                    HStack(alignment: .center, spacing: 6) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Enneagram.name(type, lang: lang))
                                .font(.system(size: lang == .zh ? 17.5 : 15.5, weight: .bold))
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
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Z.dim.opacity(0.7))
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Z.panel)
                    .shadow(color: Color.black.opacity(0.04), radius: 10, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Z.line.opacity(0.9), lineWidth: 1)
            )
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
            HStack(spacing: 6) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
                    .environment(\.locale, state.lang.locale)
                    .environment(\.calendar, cal)
                    .colorScheme(.light)
                    .tint(Z.ink)
                if !cal.isDateInToday(date) {
                    Button {
                        Haptics.tap()
                        withAnimation { date = Date() }
                    } label: {
                        Text(t("今天", "Today", "Hoy", "Oggi"))
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Z.ink)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Z.lime))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { shift(1) }
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Z.panel))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Z.line, lineWidth: 1))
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
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Z.panel2))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Z.line, lineWidth: 1))
        }
        .buttonStyle(PressStyle())
    }
}

/// 白天／晚上日運雙聯卡（已移除「點擊查看宮義」多餘提示字）。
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
                SkewTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), bg: Z.ink, fg: Z.lime)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Z.ink)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Z.lime)

            HStack(spacing: 0) {
                half(icon: "sun.max.fill", label: dayLabel, palace: fortune.dayPalace,
                     color: Z.yellow, bg: Z.panel) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Z.yellow)
                }
                Rectangle().fill(Z.line).frame(width: 1)
                half(icon: "moon.stars.fill", label: nightLabel, palace: fortune.nightPalace,
                     color: Z.violet, bg: Color(hex: 0xFAF9FF)) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Z.violet)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Z.line, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.04), radius: 10, y: 3)
    }

    private func half(icon: String, label: String, palace: Int, color: Color, bg: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundColor(color)
                    Text(label).font(.system(size: 12.5, weight: .bold)).foregroundColor(Z.text).lineLimit(1).minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    ElementTag(element: Element.of(palace: palace), lang: lang, compact: true)
                }
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "\(palace)")
                        .font(Z.display(56))
                        .foregroundColor(color)
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Z.dim)
                }
                .frame(height: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(.system(size: 15, weight: .bold))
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
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(bg)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 命盤（十二宮完全一致，無任何例外框色或特殊標籤）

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
            ScreenHeader(title: t("命盤", "Chart", "Carta", "Carta"))

            HStack(spacing: 0) {
                stat(t.lifeNumber, "\(destiny.lifeNumber)", accent)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text)
                divider
                stat(t("生日", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text)
            }
            .padding(.vertical, 13)
            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Z.panel))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Z.line.opacity(0.9), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.04), radius: 10, y: 3)
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.03)

            HStack(alignment: .center) {
                SectionHeader(title: t("十二宮盤", "The Twelve Palaces", "Los Doce Palacios", "I Dodici Palazzi"),
                              accent: accent)
                HStack(spacing: 5) {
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
        Rectangle().fill(Z.line).frame(width: 1, height: 38)
    }

    private func stat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(value.count <= 2 ? Z.display(34) : .system(size: 17, weight: .bold))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .frame(height: 34)
        }
        .frame(maxWidth: .infinity)
    }

    private func legend(_ v: Verdict) -> some View {
        HStack(spacing: 3) {
            Text(v.glyph(state.lang))
                .font(.system(size: 11, weight: .black))
                .foregroundColor(v.badgeText)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 5, style: .continuous).fill(v.badgeFill))
            if state.lang != .zh {
                Text(state.t.verdict(v))
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundColor(Z.dim)
            }
        }
    }
}
