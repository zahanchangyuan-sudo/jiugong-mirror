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
            ScreenHeader(title: t("今日運勢", "Today", "Lectura de Hoy", "Lettura di Oggi"),
                         subtitle: "")

            HeroProfileCard(owner: owner, destiny: destiny, year: y)
                .popIn()

            DateStrip(date: $date)
                .popIn(0.03)

            DayNightCard(fortune: fortune, month: m, day: d) { p, label, col in
                previewPalace = PalacePreviewItem(palace: p, tag: label, accent: col)
            }
            .popIn(0.06)

            SummaryCard(tag: t("月運", "MONTH", "MES", "MESE"),
                        title: t("\(m)月月運", "\(t.month(m)) — Monthly", "\(t.month(m)) — Mensual", "\(t.month(m)) — Mensile"),
                        caption: t("\(y)年 第\(m)個月", "Month \(m), \(y)", "Mes \(m) de \(y)", "Mese \(m) del \(y)"),
                        row: monthRow, lang: lang, accent: Z.cyan, showElement: false) {
                detail = DetailItem(row: monthRow, context: t("\(y)年\(m)月 月運", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)", "\(t.month(m)) \(y)"))
            }
            .popIn(0.09)

            SummaryCard(tag: t("流年", "YEAR", "AÑO", "ANNO"),
                        title: t("\(y)年流年", "\(y) — Annual", "\(y) — Anual", "\(y) — Annuale"),
                        caption: t("整年的運勢", "Full year", "Todo el año", "Tutto l'anno"),
                        row: yearRow, lang: lang, accent: Z.crimson, showElement: false) {
                detail = DetailItem(row: yearRow, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
            }
            .popIn(0.12)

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
            .popIn(0.15)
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

/// Persona 5 怪盜檔案卡（STATUS / CONFIDANT 風格：曜墨星盤靈數塊＋銳利純白檔案欄）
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
        let age = max(0, year - destiny.birth.year)

        Button {
            Haptics.tap()
            showType = true
        } label: {
            HStack(spacing: 0) {
                // 左側：P5 曜墨怪盜星靈數徽章
                ZStack {
                    Z.ink
                    P5Star()
                        .fill(Z.crimson.opacity(0.28))
                        .frame(width: 112, height: 112)
                        .rotationEffect(.degrees(-14))
                        .offset(x: -10, y: 12)

                    VStack(spacing: 3) {
                        Text(t.lifeNumber)
                            .font(.system(size: 10.5, weight: .black))
                            .foregroundColor(Z.paper)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(P5Slant(slant: 4).fill(Z.crimson))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)

                        ZStack {
                            Text(verbatim: "\(destiny.lifeNumber)")
                                .font(Z.display(84))
                                .foregroundColor(Z.crimson)
                                .offset(x: 3.5, y: 3.5)
                            Text(verbatim: "\(destiny.lifeNumber)")
                                .font(Z.display(84))
                                .foregroundColor(Z.paper)
                                .contentTransition(.numericText())
                        }
                        .frame(height: 74)

                        Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(Z.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.62)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2.5)
                            .background(P5Slant(slant: 4).fill(Z.paper))
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 12)
                }
                .frame(width: 118)
                .clipped()

                // 中央銳利分割線
                Rectangle().fill(Z.ink).frame(width: 2.5)

                // 右側：純白高對比個人檔案
                VStack(alignment: .leading, spacing: 5.5) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(owner.displayName(lang))
                            .font(.system(size: 21, weight: .black))
                            .foregroundColor(Z.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Spacer(minLength: 4)
                        SkewTag(text: Enneagram.label(type, lang: lang), bg: Z.crimson, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + "  ·  " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Rectangle().fill(Z.ink).frame(height: 1.5)
                        .padding(.vertical, 1.5)

                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 19 : 16.5, weight: .black))
                        .foregroundColor(Z.crimson)
                        .skew(-0.08)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(Z.dim)
                        .lineSpacing(1.5)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack {
                        Spacer()
                        HStack(spacing: 4) {
                            Text(t("九型詳解", "Personality profile", "Perfil completo", "Profilo completo"))
                                .font(.system(size: 10.5, weight: .black))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9.5, weight: .black))
                        }
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3.5)
                        .background(P5Slant(slant: 4).fill(Z.ink))
                    }
                    .padding(.top, 2)
                }
                .padding(13)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Z.panel)
            }
            .clipShape(P5Quad.card)
            .background {
                ZStack {
                    P5Quad.card.fill(Z.ink).offset(x: 5, y: 5)
                    P5Quad.card.stroke(Z.paper, style: StrokeStyle(lineWidth: 6.5, lineJoin: .miter))
                }
            }
            .overlay(P5Quad.card.stroke(Z.ink, style: StrokeStyle(lineWidth: 2.6, lineJoin: .miter)))
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showType) {
            EnneagramDetailView(type: type).environmentObject(state)
        }
    }
}

/// Persona 5 經典日曆切換條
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
                .tint(Z.crimson)
                .fixedSize()
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(P5Slant(slant: 5).fill(Z.paper))

            if !cal.isDateInToday(date) {
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.80)) { date = Date() }
                } label: {
                    Text(t("今天", "Today", "Hoy", "Oggi"))
                        .font(.system(size: 11, weight: .black))
                        .foregroundColor(Z.ink)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(P5Slant(slant: 4).fill(Z.yellowFill))
                        .overlay(P5Slant(slant: 4).stroke(Z.paper, lineWidth: 1.4))
                }
                .buttonStyle(PressStyle())
                .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
            Spacer(minLength: 0)
            stepButton("chevron.right") { shift(1) }
        }
        .p5DarkPanel(shape: .banner, padding: 8.5)
    }

    private func shift(_ v: Int) {
        Haptics.tap()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.82)) {
            date = cal.date(byAdding: .day, value: v, to: date) ?? date
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 36, height: 34)
                .background(P5Slant(slant: 5).fill(Z.crimson))
                .overlay(P5Slant(slant: 5).stroke(Z.paper, lineWidth: 1.6))
        }
        .buttonStyle(PressStyle())
    }
}

/// Persona 5「晝／夜」日運卡（對應 P5 放學後 DAYTIME 與夜晚 EVENING：白晝純白 × 黑夜曜墨、無多餘豎線、無宮位五行）
struct DayNightCard: View {
    @EnvironmentObject var state: AppState
    let fortune: DayFortune
    let month: Int
    let day: Int
    var onSelectPalace: (Int, String, Color) -> Void

    private static let dayAccent = Color(hex: 0xDF0012)
    private static let nightAccent = Color(hex: 0xFFD600)

    var body: some View {
        let t = state.t
        let dayLabel = t("白天日運", "Daytime", "Día", "Giorno")
        let nightLabel = t("晚上日運", "Night", "Noche", "Notte")

        VStack(alignment: .leading, spacing: 0) {
            // 曜墨日運頂欄（無右側多餘豎線）
            HStack(spacing: 8) {
                SkewTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), bg: Z.crimson, fg: Z.paper)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(Z.condensed(16, .black))
                    .foregroundColor(Z.paper)
                    .contentTransition(.numericText())
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9.5)
            .background(Z.ink)

            Rectangle().fill(Z.paper).frame(height: 2)

            // 晝白 × 夜墨 強烈雙聯對比
            HStack(spacing: 0) {
                half(
                    icon: "sun.max.fill",
                    label: dayLabel,
                    palace: fortune.dayPalace,
                    dark: false,
                    accent: Self.dayAccent
                ) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Self.dayAccent)
                }

                Rectangle().fill(Z.ink).frame(width: 2.5)

                half(
                    icon: "moon.stars.fill",
                    label: nightLabel,
                    palace: fortune.nightPalace,
                    dark: true,
                    accent: Self.nightAccent
                ) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Z.violet)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(P5Quad.card)
        .background {
            ZStack {
                P5Quad.card.fill(Z.ink).offset(x: 5, y: 5)
                P5Quad.card.stroke(Z.paper, style: StrokeStyle(lineWidth: 6.5, lineJoin: .miter))
            }
        }
        .overlay(P5Quad.card.stroke(Z.ink, style: StrokeStyle(lineWidth: 2.6, lineJoin: .miter)))
    }

    private func half(icon: String, label: String, palace: Int, dark: Bool, accent: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        let titleColor = dark ? Z.paper : Z.text
        let subColor = dark ? Z.paper.opacity(0.72) : Z.dim
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11.5, weight: .black))
                        .foregroundColor(dark ? Z.ink : Z.paper)
                        .frame(width: 24, height: 24)
                        .background(P5Slant(slant: 4).fill(dark ? Z.yellowFill : Z.crimson))
                    Text(label)
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(titleColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    ZStack {
                        Text(verbatim: "\(palace)")
                            .font(Z.display(58))
                            .foregroundColor(dark ? Z.crimson : Z.ink.opacity(0.14))
                            .offset(x: 3, y: 3)
                        Text(verbatim: "\(palace)")
                            .font(Z.display(58))
                            .foregroundColor(dark ? Z.paper : Z.crimson)
                            .contentTransition(.numericText())
                    }
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(subColor)
                }
                .frame(height: 54)

                Rectangle()
                    .fill(dark ? Z.paper.opacity(0.22) : Z.ink.opacity(0.16))
                    .frame(height: 1.5)

                VStack(alignment: .leading, spacing: 3.5) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(.system(size: 15, weight: .black))
                        .foregroundColor(titleColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(Palace.brief(palace, lang: lang))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(subColor)
                        .lineSpacing(2.5)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(dark ? Z.ink2 : Z.panel)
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
        let b = destiny.birth

        ScreenScaffold {
            ScreenHeader(title: t("本命命盤", "Natal Chart", "Carta Natal", "Carta Natale"),
                         subtitle: t("靈數命宮 · 九型人格 · 十二宮全盤", "Life Number · Enneagram · Twelve Palaces", "Número de Vida · Eneagrama · Doce Palacios", "Numero di Vita · Enneagramma · Dodici Palazzi"))

            HStack(spacing: 0) {
                stat(t.lifeNumber, "\(destiny.lifeNumber)", Z.crimson)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text)
                divider
                stat(t("出生日期", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text)
            }
            .zPanel(padding: 13)
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.04)

            HStack {
                SectionHeader(title: t("本命十二宮", "The Twelve Palaces", "Los Doce Palacios", "I Dodici Palazzi"),
                              onRedBackground: true)
                HStack(spacing: 5) {
                    legend(.good)
                    legend(.neutral)
                    legend(.bad)
                }
                .fixedSize()
            }

            PalaceList(rows: destiny.natalChart, lang: lang, accent: Z.crimson) { _, r in
                detail = DetailItem(row: r, triggers: .natal(r, in: destiny), context: t("本命", "Natal", "Natal", "Natale"))
            }
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
    }

    private var divider: some View {
        Rectangle().fill(Z.ink.opacity(0.18)).frame(width: 1.5, height: 36)
    }

    private func stat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text(label)
                .font(.system(size: 10.5, weight: .black))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(value.count <= 2 ? Z.display(34) : .system(size: 16, weight: .black).monospacedDigit())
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
                .font(.system(size: 11, weight: .black))
                .foregroundColor(v.badgeText)
                .padding(.horizontal, 6.5)
                .padding(.vertical, 2)
                .background(P5Slant(slant: 3.5).fill(v.badgeFill))
                .overlay(P5Slant(slant: 3.5).stroke(Z.ink, lineWidth: 1.2))
            if state.lang != .zh {
                Text(state.t.verdict(v))
                    .font(.system(size: 10.5, weight: .black))
                    .foregroundColor(Z.paper)
            }
        }
    }
}
