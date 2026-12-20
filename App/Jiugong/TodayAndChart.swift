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

/// 頂部 Bento 雙艙命主卡：左側曜墨內嵌艙承載靈數與命宮，右側畫廊白艙乾淨排列姓名、生辰與九型人格。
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
        let outer = CutCornerShape.zzz(20)
        let inner = CutCornerShape.zzz(17.5)
        let dialShape = CutCornerShape.zzz(13)

        Button {
            Haptics.tap()
            showType = true
        } label: {
            HStack(spacing: 12) {
                // 左艙：內嵌曜墨靈數艙（Bento Sculpted Dial Tile）
                ZStack {
                    LinearGradient(colors: [Color(hex: 0x1A1C24), Color(hex: 0x101116)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    HalftoneField(color: Color.white.opacity(0.10), spacing: 11, flip: true)

                    VStack(spacing: 4) {
                        HStack(spacing: 4) {
                            Circle().fill(Z.lime).frame(width: 5, height: 5)
                            Text(t.lifeNumber)
                                .font(.system(size: 10.5, weight: .bold))
                                .tracking(0.6)
                                .foregroundColor(Z.paper.opacity(0.76))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.display(78))
                            .foregroundColor(Z.paper)
                            .contentTransition(.numericText())
                            .frame(height: 68)
                        Text("\(t.lifePalace) · \(Palace.shortName(destiny.lifeNumber, lang: lang))")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(Z.paper.opacity(0.92))
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5)
                                    .fill(Color.white.opacity(0.11))
                            )
                            .overlay(
                                CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5)
                                    .stroke(Color.white.opacity(0.14), lineWidth: 0.8)
                            )
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 11)
                }
                .frame(width: 110)
                .clipShape(dialShape)
                .overlay(
                    dialShape.stroke(
                        LinearGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.04)],
                                       startPoint: .top, endPoint: .bottom),
                        lineWidth: 0.9
                    )
                )

                // 右艙：命主資料與九型人格入口
                VStack(alignment: .leading, spacing: 5.5) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(owner.displayName(lang))
                            .font(.system(size: 20.5, weight: .black))
                            .tracking(-0.3)
                            .foregroundColor(Z.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)
                        Spacer(minLength: 4)
                        HaloBadge(text: Enneagram.label(type, lang: lang), color: accent, size: 10.5)
                    }

                    Text(t.date(destiny.birth) + "  ·  " + t("\(age)歲", "age \(age)", "\(age) años", "\(age) anni"))
                        .font(Z.mono(11, .semibold))
                        .foregroundColor(Z.dim)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Rectangle().fill(Z.line.opacity(0.75)).frame(height: 1)
                        .padding(.vertical, 1.5)

                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 18 : 16, weight: .black))
                        .tracking(-0.2)
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.65)

                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(Z.dim)
                        .lineSpacing(1.5)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 4) {
                        Spacer()
                        HStack(spacing: 3.5) {
                            Text(t("九型詳解", "Personality profile", "Perfil completo", "Profilo completo"))
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(Z.text.opacity(0.78))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 9, weight: .black))
                                .foregroundColor(Z.dim)
                        }
                        .padding(.horizontal, 8.5)
                        .padding(.vertical, 3)
                        .background(CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5).fill(Z.panel2))
                        .overlay(CutCornerShape(tl: 0, tr: 5, br: 0, bl: 5).stroke(Z.ink.opacity(0.06), lineWidth: 0.8))
                    }
                    .padding(.top, 1)
                }
                .padding(.vertical, 4)
                .padding(.trailing, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(10)
            .background(
                inner
                    .fill(Z.panel)
                    .overlay(inner.stroke(Z.ink.opacity(0.055), lineWidth: 0.8))
            )
            .padding(3)
            .background(
                outer
                    .fill(Z.bezel.opacity(0.75))
                    .shadow(color: Color.black.opacity(0.05), radius: 16, x: 0, y: 6)
                    .shadow(color: Color.black.opacity(0.025), radius: 2, x: 0, y: 1)
            )
            .overlay(outer.stroke(Z.ink.opacity(0.08), lineWidth: 1))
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
        let outer = CutCornerShape.zzz(14)
        let inner = CutCornerShape.zzz(11.5)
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
        .padding(6.5)
        .background(
            inner
                .fill(Z.panel)
                .overlay(inner.stroke(Z.ink.opacity(0.055), lineWidth: 0.8))
        )
        .padding(2.5)
        .background(
            outer
                .fill(Z.bezel.opacity(0.72))
                .shadow(color: Color.black.opacity(0.035), radius: 10, y: 3)
        )
        .overlay(outer.stroke(Z.ink.opacity(0.075), lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            if !cal.isDateInToday(date) {
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { date = Date() }
                } label: {
                    Text(t("回到今天", "Today", "Hoy", "Oggi"))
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

    private func shift(_ v: Int) {
        Haptics.tap()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.84)) {
            date = cal.date(byAdding: .day, value: v, to: date) ?? date
        }
    }

    private func stepButton(_ icon: String, _ action: @escaping () -> Void) -> some View {
        let btnShape = CutCornerShape.zzz(8)
        return Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 12.5, weight: .bold))
                .foregroundColor(Z.text)
                .frame(width: 34, height: 32)
                .background(btnShape.fill(Z.panel2))
                .overlay(btnShape.stroke(Z.ink.opacity(0.08), lineWidth: 0.9))
        }
        .buttonStyle(PressStyle())
    }
}

/// 白天／晚上日運雙聯 Bento 卡：乾淨無多餘裝飾、無五行標記，支援數字滾動過渡。
struct DayNightCard: View {
    @EnvironmentObject var state: AppState
    let fortune: DayFortune
    let month: Int
    let day: Int
    var onSelectPalace: (Int, String, Color) -> Void

    private static let dayAccent = Color(hex: 0xD48600)
    private static let dayBadgeBG = Color(hex: 0xFFF4DC)
    private static let nightAccent = Color(hex: 0x5746DC)
    private static let nightBadgeBG = Color(hex: 0xEEECFD)

    var body: some View {
        let t = state.t
        let dayLabel = t("白天日運", "Daytime", "Día", "Giorno")
        let nightLabel = t("晚上日運", "Night", "Noche", "Notte")
        let outer = CutCornerShape.zzz(18)
        let inner = CutCornerShape.zzz(15.5)

        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                SkewTag(text: t("日運", "DAILY", "DIARIO", "GIORNO"), bg: Z.ink, fg: Z.lime)
                Text(t("\(month)月\(day)日", "\(day) \(t.month(month))", "\(day) \(t.month(month))", "\(day) \(t.month(month))"))
                    .font(.system(size: 14, weight: .black).monospacedDigit())
                    .foregroundColor(Z.ink)
                    .contentTransition(.numericText())
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9.5)
            .background(
                Z.lime.overlay(
                    LinearGradient(colors: [Color.white.opacity(0.32), .clear],
                                   startPoint: .top, endPoint: .bottom)
                )
            )

            Rectangle().fill(Z.ink.opacity(0.08)).frame(height: 1)

            HStack(spacing: 0) {
                half(icon: "sun.max.fill", label: dayLabel, palace: fortune.dayPalace,
                     color: Self.dayAccent, badgeBG: Self.dayBadgeBG, bg: Z.panel) {
                    onSelectPalace(fortune.dayPalace, dayLabel, Self.dayAccent)
                }
                Rectangle().fill(Z.line.opacity(0.85)).frame(width: 1)
                half(icon: "moon.stars.fill", label: nightLabel, palace: fortune.nightPalace,
                     color: Self.nightAccent, badgeBG: Self.nightBadgeBG, bg: Color(hex: 0xFAF9F7)) {
                    onSelectPalace(fortune.nightPalace, nightLabel, Self.nightAccent)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .clipShape(inner)
        .overlay(inner.stroke(Z.ink.opacity(0.065), lineWidth: 0.8))
        .padding(3)
        .background(
            outer
                .fill(Z.bezel.opacity(0.75))
                .shadow(color: Color.black.opacity(0.048), radius: 16, x: 0, y: 6)
                .shadow(color: Color.black.opacity(0.022), radius: 2, x: 0, y: 1)
        )
        .overlay(outer.stroke(Z.ink.opacity(0.08), lineWidth: 1))
    }

    private func half(icon: String, label: String, palace: Int, color: Color, badgeBG: Color, bg: Color, action: @escaping () -> Void) -> some View {
        let lang = state.lang
        let badgeShape = CutCornerShape(tl: 0, tr: 6, br: 0, bl: 6)
        return Button {
            Haptics.tap()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    Image(systemName: icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(color)
                        .frame(width: 23, height: 23)
                        .background(badgeShape.fill(badgeBG))
                        .overlay(badgeShape.stroke(color.opacity(0.18), lineWidth: 0.8))
                    Text(label)
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 0)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: "\(palace)")
                        .font(Z.display(58))
                        .foregroundColor(Z.text)
                        .contentTransition(.numericText())
                    Text(state.t("宮", "PAL.", "PAL.", "PAL."))
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(Z.dim)
                }
                .frame(height: 54)

                Rectangle().fill(Z.line.opacity(0.7)).frame(height: 1)

                VStack(alignment: .leading, spacing: 3.5) {
                    Text(Palace.shortName(palace, lang: lang))
                        .font(.system(size: 14.5, weight: .heavy))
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
            .padding(.vertical, 13.5)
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
            .zPanel(accent, cut: 16, padding: 12)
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
