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
                        row: yearRow, lang: lang, accent: Z.violet, showElement: false) {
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

/// 頂部清透命主卡（Cult UI Luminous Bento Card：無厚重黑塊、柔光靈數方磚＋潔淨排版）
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
        let cardShape = RoundedRectangle(cornerRadius: 24, style: .continuous)
        let tileShape = RoundedRectangle(cornerRadius: 18, style: .continuous)

        Button {
            Haptics.tap()
            showType = true
        } label: {
            VStack(spacing: 14) {
                HStack(alignment: .center, spacing: 14) {
                    // 左側柔光靈數方磚
                    VStack(spacing: 1) {
                        Text(t.lifeNumber)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(accent.opacity(0.85))
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.display(38))
                            .foregroundColor(accent)
                            .contentTransition(.numericText())
                    }
                    .frame(width: 72, height: 74)
                    .background(
                        tileShape.fill(
                            LinearGradient(
                                colors: [accent.opacity(0.14), accent.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(tileShape.stroke(accent.opacity(0.20), lineWidth: 0.9))

                    // 右側命主資訊
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 6) {
                            Text(owner.displayName(lang))
                                .font(.system(size: 20, weight: .bold))
                                .tracking(-0.3)
                                .foregroundColor(Z.text)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                            Spacer(minLength: 4)
                            HaloBadge(text: Enneagram.label(type, lang: lang), color: accent, size: 10.5)
                        }

                        Text(t.date(destiny.birth) + "  ·  " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                            .font(.system(size: 12, weight: .medium).monospacedDigit())
                            .foregroundColor(Z.dim)
                            .contentTransition(.numericText())
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)

                        Text(Enneagram.name(type, lang: lang) + " · " + Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(Z.text.opacity(0.78))
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Rectangle().fill(Z.line.opacity(0.8)).frame(height: 0.75)

                HStack(spacing: 8) {
                    Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Z.text.opacity(0.84))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer()
                    HStack(spacing: 4) {
                        Text(t("九型詳解", "Personality profile", "Perfil completo", "Profilo completo"))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Z.dim)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundColor(Z.dim2)
                    }
                }
            }
            .padding(16)
            .background(
                ZStack(alignment: .topLeading) {
                    cardShape.fill(Z.panel)
                    RadialGradient(
                        colors: [accent.opacity(0.075), accent.opacity(0.0)],
                        center: .topLeading,
                        startRadius: 4,
                        endRadius: 210
                    )
                }
                .clipShape(cardShape)
                .shadow(color: Color.black.opacity(0.045), radius: 20, x: 0, y: 8)
                .shadow(color: Color.black.opacity(0.022), radius: 3, x: 0, y: 1)
            )
            .overlay(cardShape.stroke(Color.black.opacity(0.055), lineWidth: 0.8))
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showType) {
            EnneagramDetailView(type: type).environmentObject(state)
        }
    }
}

/// 日期切換膠囊條（Animate UI Inline Pill）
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
            if !cal.isDateInToday(date) {
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) { date = Date() }
                } label: {
                    Text(t("今天", "Today", "Hoy", "Oggi"))
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(Z.paper)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Z.ink))
                }
                .buttonStyle(PressStyle())
                .transition(.scale(scale: 0.85).combined(with: .opacity))
            }
            Spacer(minLength: 0)
            stepButton("chevron.right") { shift(1) }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            Capsule()
                .fill(Z.panel)
                .shadow(color: Color.black.opacity(0.04), radius: 14, y: 5)
                .shadow(color: Color.black.opacity(0.02), radius: 2, y: 1)
        )
        .overlay(Capsule().stroke(Color.black.opacity(0.055), lineWidth: 0.8))
    }

    private func shift(_ v: Int) {
        Haptics.tap()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
            date = cal.date(byAdding: .day, value: v, to: date) ?? date
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 34)
                .background(Circle().fill(Z.panel2))
        }
        .buttonStyle(PressStyle())
    }
}

/// 白天／晚上日運雙聯 Bento 卡：去除螢光色帶與多餘裝飾、無宮位五行，以溫潤日光與靜謐夜色漸層區分晝夜。
struct DayNightCard: View {
    @EnvironmentObject var state: AppState
    let fortune: DayFortune
    let month: Int
    let day: Int
    var onSelectPalace: (Int, String, Color) -> Void

    private static let dayAccent = Color(hex: 0xC97A00)
    private static let nightAccent = Color(hex: 0x5B5CE6)

    var body: some View {
        let t = state.t
        let dayLabel = t("白天日運", "Daytime", "Día", "Giorno")
        let nightLabel = t("晚上日運", "Night", "Noche", "Notte")

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 8) {
                Text(t("日運", "Daily", "Diario", "Giorno"))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(Capsule().fill(Z.panel2))
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(.system(size: 15, weight: .bold).monospacedDigit())
                    .foregroundColor(Z.text)
                    .contentTransition(.numericText())
                Spacer()
            }

            HStack(spacing: 10) {
                half(
                    icon: "sun.max.fill",
                    label: dayLabel,
                    palace: fortune.dayPalace,
                    color: Self.dayAccent,
                    gradient: [Color(hex: 0xFFFDF7), Color(hex: 0xFFF6E6)]
                ) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Self.dayAccent)
                }

                half(
                    icon: "moon.stars.fill",
                    label: nightLabel,
                    palace: fortune.nightPalace,
                    color: Self.nightAccent,
                    gradient: [Color(hex: 0xFAF9FF), Color(hex: 0xF0EFFF)]
                ) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Self.nightAccent)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .zPanel(cut: 24, padding: 14)
    }

    private func half(icon: String, label: String, palace: Int, color: Color, gradient: [Color], action: @escaping () -> Void) -> some View {
        let lang = state.lang
        let tileShape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundColor(color)
                        .frame(width: 25, height: 25)
                        .background(
                            Circle()
                                .fill(Z.panel)
                                .shadow(color: color.opacity(0.14), radius: 4, y: 1)
                        )
                    Text(label)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(Z.text.opacity(0.84))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                }

                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "\(palace)")
                        .font(Z.display(42))
                        .foregroundColor(color)
                        .contentTransition(.numericText())
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(color.opacity(0.72))
                }

                VStack(alignment: .leading, spacing: 3.5) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(Palace.brief(palace, lang: lang))
                        .font(.system(size: 11.5, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineSpacing(2.5)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(13)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(
                tileShape.fill(
                    LinearGradient(colors: gradient, startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            )
            .overlay(tileShape.stroke(color.opacity(0.15), lineWidth: 0.85))
            .contentShape(tileShape)
        }
        .buttonStyle(PressStyle())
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
                         subtitle: t("靈數命宮 · 九型人格 · 十二宮全盤", "Life Number · Enneagram · Twelve Palaces", "Número de Vida · Eneagrama · Doce Palacios", "Numero di Vita · Enneagramma · Dodici Palazzi"))

            HStack(spacing: 0) {
                stat(t.lifeNumber, "\(destiny.lifeNumber)", accent)
                divider
                stat(t.lifePalace, Palace.shortName(destiny.lifeNumber, lang: lang), Z.text)
                divider
                stat(t("出生日期", "Born", "Nacimiento", "Nascita"), String(format: "%04d.%02d.%02d", b.year, b.month, b.day), Z.text)
            }
            .zPanel(cut: 22, padding: 14)
            .popIn()

            EnneagramCard(lifeNumber: destiny.lifeNumber)
                .popIn(0.04)

            HStack {
                SectionHeader(title: t("本命十二宮", "The Twelve Palaces", "Los Doce Palacios", "I Dodici Palazzi"))
                HStack(spacing: 5) {
                    legend(.good)
                    legend(.neutral)
                    legend(.bad)
                }
                .fixedSize()
            }
            .padding(.top, 2)

            PalaceList(rows: destiny.natalChart, lang: lang, accent: accent) { _, r in
                detail = DetailItem(row: r, triggers: .natal(r, in: destiny), context: t("本命", "Natal", "Natal", "Natale"))
            }
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
    }

    private var divider: some View {
        Rectangle().fill(Z.line).frame(width: 0.75, height: 34)
    }

    private func stat(_ label: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Z.dim)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: value)
                .font(value.count <= 2 ? Z.display(28) : .system(size: 16, weight: .bold).monospacedDigit())
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: 32)
        }
        .frame(maxWidth: .infinity)
    }

    private func legend(_ v: Verdict) -> some View {
        HStack(spacing: 3) {
            Text(v.glyph(state.lang))
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(v.color)
                .padding(.horizontal, 7)
                .padding(.vertical, 2.5)
                .background(Capsule().fill(v.softFill))
                .overlay(Capsule().stroke(v.color.opacity(0.22), lineWidth: 0.7))
            if state.lang != .zh {
                Text(state.t.verdict(v))
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundColor(Z.dim)
            }
        }
    }
}
