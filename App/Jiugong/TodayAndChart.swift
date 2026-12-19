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
        let type = Enneagram.type(forLifeNumber: destiny.lifeNumber)
        let accent = Z.typeColor(type)

        ScreenScaffold {
            ScreenHeader(title: t("今日運勢", "Today", "Lectura de Hoy", "Lettura di Oggi"),
                         trailing: String(format: "%04d.%02d.%02d", y, m, d),
                         accent: accent)

            HeroProfileCard(owner: owner, destiny: destiny, year: y)
                .popIn()

            DateStrip(date: $date)

            DayNightCard(fortune: fortune, month: m, day: d) { p, label, col in
                previewPalace = PalacePreviewItem(palace: p, tag: label, accent: col)
            }
            .popIn(0.04)

            SummaryCard(tag: t("月運", "MONTH", "MES", "MESE"),
                        title: t("\(m)月月運", "\(t.month(m)) — Monthly", "\(t.month(m)) — Mensual", "\(t.month(m)) — Mensile"),
                        caption: t("\(y)年 第\(m)月", "M\(m) · \(y)", "Mes \(m) · \(y)", "Mese \(m) · \(y)"),
                        row: monthRow, lang: lang, accent: Z.cyan) {
                detail = DetailItem(row: monthRow, context: t("\(y)年\(m)月 月運", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"))
            }
            .popIn(0.06)

            SummaryCard(tag: t("流年", "YEAR", "AÑO", "ANNO"),
                        title: t("\(y)年流年", "\(y) — Annual", "\(y) — Anual", "\(y) — Annuale"),
                        caption: "\(y)",
                        row: yearRow, lang: lang, accent: Z.lime) {
                detail = DetailItem(row: yearRow, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
            }
            .popIn(0.08)

            SummaryCard(tag: t("大運", "PILLAR", "PILAR", "PILASTRO"),
                        title: t("當前大運", "Current Pillar", "Pilar Actual", "Pilastro Attuale"),
                        caption: luck.span,
                        row: luck.row, lang: lang, accent: Z.orange,
                        palaceHint: t("十二方面", "12 ASPECTS", "12 ASPECTOS", "12 ASPETTI")) {
                detail = DetailItem(row: luck.row, triggers: .luck(luck, in: destiny), context: t("大運 \(luck.span)", "Pillar \(luck.span)", "Pilar \(luck.span)", "Pilastro \(luck.span)"))
            } onPalaceTap: {
                aspectsPeriod = luck
            }
            .popIn(0.10)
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

/// 絕區零代理人檔案卡：左側斜網點靈數艙，右側代號、生辰歲數與九型人格，結構俐落不重疊。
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
            HStack(spacing: 0) {
                ZStack {
                    LinearGradient(colors: [accent, accent.opacity(0.84)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    HalftoneField(color: Z.ink.opacity(0.20), spacing: 9, flip: true)
                    VStack(spacing: 4) {
                        SkewTag(text: t.lifeNumber, bg: Z.ink, fg: Z.lime, size: 10)
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.display(100))
                            .foregroundColor(Z.paper)
                            .shadow(color: Z.ink.opacity(0.28), radius: 0, x: 4, y: 4)
                            .frame(height: 84)
                        Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                            .font(.system(size: 10.5, weight: .black))
                            .foregroundColor(Z.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Parallelogram(slant: 4).fill(Z.paper.opacity(0.94)))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 13)
                }
                .frame(width: 122)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(owner.displayName(lang))
                            .font(Z.heavy(22))
                            .foregroundColor(Z.text)
                            .skew(-0.10)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Spacer(minLength: 4)
                        SkewTag(text: Enneagram.label(type, lang: lang), bg: Z.ink, fg: Z.paper, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + "  ·  " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Rectangle().fill(Z.line).frame(height: 1)
                        .padding(.vertical, 1)

                    Text(Enneagram.name(type, lang: lang))
                        .font(Z.heavy(lang == .zh ? 20 : 17))
                        .foregroundColor(accent)
                        .skew(-0.08)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 4) {
                        Spacer()
                        Text(t("九型檔案", "TYPE FILE", "PERFIL", "PROFILO"))
                            .font(.system(size: 10.5, weight: .black))
                            .foregroundColor(Z.ink)
                        Image(systemName: "chevron.right.2")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(accent)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Z.panel)
            }
            .clipShape(CutCornerShape.zzz(20))
            .background(
                CutCornerShape.zzz(20)
                    .fill(Color.black.opacity(0.08))
                    .offset(x: 3, y: 3.5)
            )
            .overlay(CutCornerShape.zzz(20).stroke(Z.ink.opacity(0.22), lineWidth: 1.4))
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showType) {
            EnneagramDetailView(type: type).environmentObject(state)
        }
    }
}

/// 內嵌對齊式日期切換條（回今日標籤不再突出框外壓到上方卡片）。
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
                    .tint(Z.ink)
                if !cal.isDateInToday(date) {
                    Button {
                        Haptics.tap()
                        withAnimation { date = Date() }
                    } label: {
                        Text(t("今天", "TODAY", "HOY", "OGGI"))
                            .font(.system(size: 11, weight: .black))
                            .foregroundColor(Z.ink)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 3.5)
                            .background(Parallelogram(slant: 4).fill(Z.lime))
                            .overlay(Parallelogram(slant: 4).stroke(Z.ink.opacity(0.2), lineWidth: 0.8))
                    }
                }
            }
            .frame(maxWidth: .infinity)
            stepButton("chevron.right") { shift(1) }
        }
        .padding(8)
        .background(CutCornerShape.zzz(12).fill(Z.panel))
        .overlay(CutCornerShape.zzz(12).stroke(Z.ink.opacity(0.16), lineWidth: 1.25))
    }

    private func shift(_ v: Int) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.18)) {
            date = cal.date(byAdding: .day, value: v, to: date) ?? date
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .black))
                .foregroundColor(Z.lime)
                .frame(width: 36, height: 34)
                .background(Parallelogram(slant: 4).fill(Z.ink))
        }
        .buttonStyle(PressStyle())
    }
}

/// 絕區零碳黑頂欄 × 晝夜雙宮日運卡（無「點擊查看宮義」多餘字樣，無掃描線干擾閱讀）。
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
            HStack(spacing: 10) {
                SkewTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), bg: Z.lime, fg: Z.ink)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(Z.heavy(14))
                    .foregroundColor(Z.paper)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9.5)
            .background(Z.ink)

            HStack(spacing: 0) {
                half(icon: "sun.max.fill", label: dayLabel, palace: fortune.dayPalace,
                     color: Z.yellow, bg: Z.panel) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Z.yellow)
                }
                Rectangle().fill(Z.line).frame(width: 1.2)
                half(icon: "moon.stars.fill", label: nightLabel, palace: fortune.nightPalace,
                     color: Z.violet, bg: Color(hex: 0xF7F5FF)) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Z.violet)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(CutCornerShape.zzz(18))
        .background(
            CutCornerShape.zzz(18)
                .fill(Color.black.opacity(0.075))
                .offset(x: 2.5, y: 3)
        )
        .overlay(CutCornerShape.zzz(18).stroke(Z.ink.opacity(0.20), lineWidth: 1.3))
    }

    private func half(icon: String, label: String, palace: Int, color: Color, bg: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 6) {
                    Image(systemName: icon).font(.system(size: 13, weight: .bold)).foregroundColor(color)
                    Text(label).font(Z.heavy(12.5)).foregroundColor(Z.text).lineLimit(1).minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                    ElementTag(element: Element.of(palace: palace), lang: lang, compact: true)
                }
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "\(palace)")
                        .font(Z.displayMono(60))
                        .foregroundColor(color)
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(Z.heavy(12))
                        .foregroundColor(Z.dim)
                }
                .frame(height: 54)
                VStack(alignment: .leading, spacing: 3.5) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(Z.heavy(15))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(Palace.brief(palace, lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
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

// MARK: - 命盤（十二宮完全一致，無任何藍框或例外標籤）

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
                stat(t.lifeNumber, "\(destiny.lifeNumber)", accent)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text)
                divider
                stat(t("出生日期", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text)
            }
            .zPanel(accent, cut: 16, padding: 14)
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.04)

            HStack(alignment: .center) {
                SectionHeader(title: t("本命十二宮", "The Twelve Palaces", "Los Doce Palacios", "I Dodici Palazzi"),
                              accent: accent)
                HStack(spacing: 6) {
                    legend(.good)
                    legend(.neutral)
                    legend(.bad)
                }
                .fixedSize()
            }

            PalaceList(rows: destiny.natalChart, lang: lang, accent: accent) { _, r in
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
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(value.count <= 2 ? Z.displayMono(36) : Z.heavy(17))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 36)
        }
        .frame(maxWidth: .infinity)
    }

    private func legend(_ v: Verdict) -> some View {
        HStack(spacing: 3) {
            Text(v.glyph(state.lang))
                .font(.system(size: 11.5, weight: .black))
                .foregroundColor(v.badgeText)
                .padding(.horizontal, 6)
                .padding(.vertical, 1.5)
                .background(Parallelogram(slant: 3).fill(v.badgeFill))
            if state.lang != .zh {
                Text(state.t.verdict(v))
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundColor(Z.dim)
            }
        }
    }
}
