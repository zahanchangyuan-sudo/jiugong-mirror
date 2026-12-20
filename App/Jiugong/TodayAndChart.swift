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
                         subtitle: "",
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
                        caption: t("\(y)年 第\(m)個月", "Month \(m), \(y)", "Mes \(m) de \(y)", "Mese \(m) del \(y)"),
                        row: monthRow, lang: lang, accent: Z.cyan, showElement: false) {
                detail = DetailItem(row: monthRow, context: t("\(y)年\(m)月 月運", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"))
            }
            .popIn(0.06)

            SummaryCard(tag: t("流年", "YEAR", "AÑO", "ANNO"),
                        title: t("\(y)年流年", "\(y) — Annual", "\(y) — Anual", "\(y) — Annuale"),
                        caption: t("整年的運勢", "Full year", "Todo el año", "Tutto l'anno"),
                        row: yearRow, lang: lang, accent: Z.lime, showElement: false) {
                detail = DetailItem(row: yearRow, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
            }
            .popIn(0.08)

            SummaryCard(tag: t("大運", "PILLAR", "PILAR", "PILASTRO"),
                        title: t("當前大運", "Current Pillar", "Pilar Actual", "Pilastro Attuale"),
                        caption: luck.span,
                        row: luck.row, lang: lang, accent: Z.orange,
                        palaceHint: t("十二方面", "12 ASPECTS", "12 ASPECTOS", "12 ASPETTI"),
                        showElement: false) {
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

/// 頂部雙欄命主卡：左側色塊承載靈數與命宮，右側乾淨排列姓名、生辰年齡與九型人格，絕不重疊。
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
        let panelTop = (type == 6) ? Color(hex: 0xD48300) : accent
        let panelBottom = (type == 6) ? Color(hex: 0xB46A00) : accent.opacity(0.84)
        let age = max(0, year - destiny.birth.year)

        Button {
            Haptics.tap()
            showType = true
        } label: {
            HStack(spacing: 0) {
                // 左欄：靈數主視覺色塊
                ZStack {
                    LinearGradient(colors: [panelTop, panelBottom], startPoint: .topLeading, endPoint: .bottomTrailing)
                    HalftoneField(color: Z.ink.opacity(0.16), spacing: 9, flip: true)
                    VStack(spacing: 5) {
                        Text(t.lifeNumber)
                            .font(.system(size: 11, weight: .black))
                            .tracking(0.8)
                            .foregroundColor(Z.paper.opacity(0.92))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.display(100))
                            .foregroundColor(Z.paper)
                            .shadow(color: Z.ink.opacity(0.24), radius: 0, x: 3.5, y: 3.5)
                            .frame(height: 84)
                        Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                            .font(.system(size: 10.5, weight: .black))
                            .foregroundColor(Z.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .padding(.horizontal, 8.5)
                            .padding(.vertical, 3)
                            .background(Parallelogram(slant: 4).fill(Z.paper.opacity(0.95)))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 14)
                }
                .frame(width: 126)

                // 右欄：命主資料與九型人格入口
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .center) {
                        Text(owner.displayName(lang))
                            .font(Z.heavy(21.5))
                            .foregroundColor(Z.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Spacer(minLength: 4)
                        SkewTag(text: Enneagram.label(type, lang: lang), bg: Z.ink, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + "  ·  " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(Z.mono(11, .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Rectangle().fill(Z.line.opacity(0.85)).frame(height: 1)
                        .padding(.vertical, 2)

                    Text(Enneagram.name(type, lang: lang))
                        .font(Z.heavy(lang == .zh ? 19.5 : 17))
                        .foregroundColor(accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineSpacing(1.5)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 4) {
                        Spacer()
                        HStack(spacing: 4) {
                            Text(t("九型詳解", "Personality profile", "Perfil completo", "Profilo completo"))
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(Z.text.opacity(0.82))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9.5, weight: .black))
                                .foregroundColor(accent)
                        }
                        .padding(.horizontal, 8.5)
                        .padding(.vertical, 3)
                        .background(Parallelogram(slant: 4).fill(Z.panel2))
                    }
                    .padding(.top, 2)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Z.panel)
            }
            .clipShape(CutCornerShape.zzz(22))
            .overlay(CutCornerShape.zzz(22).stroke(Z.ink.opacity(0.11), lineWidth: 1.1))
            .shadow(color: Color.black.opacity(0.055), radius: 14, y: 5)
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
            Spacer(minLength: 0)
            DatePicker("", selection: $date, displayedComponents: .date)
                .labelsHidden()
                .environment(\.locale, state.lang.locale)
                .environment(\.calendar, cal)
                .colorScheme(.light)
                .tint(Z.ink)
                .fixedSize()
            Spacer(minLength: 0)
            stepButton("chevron.right") { shift(1) }
        }
        .padding(8)
        .background(
            CutCornerShape.zzz(12)
                .fill(Z.panel)
                .shadow(color: Color.black.opacity(0.035), radius: 8, y: 3)
        )
        .overlay(CutCornerShape.zzz(12).stroke(Z.ink.opacity(0.10), lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            if !cal.isDateInToday(date) {
                Button {
                    Haptics.tap()
                    withAnimation { date = Date() }
                } label: {
                    Text(t("回到今天", "Today", "Hoy", "Oggi"))
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(Z.ink)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 2.5)
                        .background(Parallelogram(slant: 4).fill(Z.yellowFill))
                        .overlay(Parallelogram(slant: 4).stroke(Z.ink.opacity(0.15), lineWidth: 0.9))
                }
                .offset(x: -8, y: -10)
            }
        }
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
                .font(.system(size: 13, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 36, height: 34)
                .background(Parallelogram(slant: 4).fill(Z.ink))
        }
        .buttonStyle(PressStyle())
    }
}

/// 白天／晚上日運雙聯卡：乾淨呈現宮位與含義（無五行標記），點擊任一半部可看該宮完整關鍵詞。
struct DayNightCard: View {
    @EnvironmentObject var state: AppState
    let fortune: DayFortune
    let month: Int
    let day: Int
    var onSelectPalace: (Int, String, Color) -> Void

    private static let dayAccent = Color(hex: 0xDC8A00)
    private static let dayBadgeBG = Color(hex: 0xFFF3D6)
    private static let nightAccent = Color(hex: 0x5B47E0)
    private static let nightBadgeBG = Color(hex: 0xECEAFE)

    var body: some View {
        let t = state.t
        let dayLabel = t("白天日運", "Daytime", "Día", "Giorno")
        let nightLabel = t("晚上日運", "Night", "Noche", "Notte")
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                SkewTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), bg: Z.ink, fg: Z.lime)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(Z.heavy(14.5))
                    .foregroundColor(Z.ink)
                Spacer()
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { i in
                        Parallelogram(slant: 3)
                            .fill(Z.ink.opacity(i == 2 ? 0.55 : 0.22))
                            .frame(width: 5, height: 11)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Z.lime)

            Rectangle().fill(Z.ink.opacity(0.08)).frame(height: 1)

            HStack(spacing: 0) {
                half(icon: "sun.max.fill", label: dayLabel, palace: fortune.dayPalace,
                     color: Self.dayAccent, badgeBG: Self.dayBadgeBG, bg: Z.panel) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Self.dayAccent)
                }
                Rectangle().fill(Z.line).frame(width: 1)
                half(icon: "moon.stars.fill", label: nightLabel, palace: fortune.nightPalace,
                     color: Self.nightAccent, badgeBG: Self.nightBadgeBG, bg: Color(hex: 0xF7F8FC)) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Self.nightAccent)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(CutCornerShape.zzz(18))
        .overlay(CutCornerShape.zzz(18).stroke(Z.ink.opacity(0.12), lineWidth: 1.1))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 4)
    }

    private func half(icon: String, label: String, palace: Int, color: Color, badgeBG: Color, bg: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(color)
                        .frame(width: 22, height: 22)
                        .background(Parallelogram(slant: 3).fill(badgeBG))
                    Text(label)
                        .font(Z.heavy(13))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: "\(palace)")
                        .font(Z.display(62))
                        .foregroundColor(color)
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(Z.heavy(12))
                        .foregroundColor(Z.dim)
                }
                .frame(height: 56)

                Rectangle().fill(Z.line.opacity(0.75)).frame(height: 1)

                VStack(alignment: .leading, spacing: 4) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(Z.heavy(15))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(Palace.brief(palace, lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineSpacing(2.5)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(bg)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 命盤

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
                         subtitle: t("靈數命宮 · 九型人格 · 十二宮全盤", "Life Number · Enneagram · Twelve Palaces", "Número de Vida · Eneagrama · Doce Palacios", "Numero di Vita · Enneagramma · Dodici Palazzi"),
                         accent: accent)

            HStack(spacing: 0) {
                stat(t.lifeNumber, "\(destiny.lifeNumber)", accent)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text)
                divider
                stat(t("出生日期", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text)
            }
            .padding(.vertical, 14)
            .background(
                CutCornerShape.zzz(16)
                    .fill(Z.panel)
                    .shadow(color: Color.black.opacity(0.048), radius: 14, y: 5)
            )
            .overlay {
                ZStack(alignment: .topLeading) {
                    Color.clear
                    Parallelogram(slant: 3)
                        .fill(accent)
                        .frame(width: 44, height: 3.5)
                        .offset(x: -3)
                }
                .clipShape(CutCornerShape.zzz(16))
                .allowsHitTesting(false)
            }
            .overlay(CutCornerShape.zzz(16).stroke(Z.ink.opacity(0.095), lineWidth: 1).allowsHitTesting(false))
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.04)

            HStack {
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
        Rectangle().fill(Z.line).frame(width: 1, height: 40)
    }

    private func stat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(value.count <= 2 ? Z.display(36) : Z.heavy(18))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 38)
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
