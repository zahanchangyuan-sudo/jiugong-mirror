import SwiftUI
import JiugongCore

// MARK: - 運程：大運／流年／月運

struct FortuneView: View {
    @EnvironmentObject var state: AppState
    let destiny: Destiny
    @State private var seg = 0
    @State private var year = Calendar(identifier: .gregorian).component(.year, from: Date())
    @State private var detail: DetailItem?
    @State private var aspectsPeriod: LuckPeriod?

    private var thisYear: Int { Calendar(identifier: .gregorian).component(.year, from: Date()) }

    var body: some View {
        let t = state.t
        ScreenScaffold {
            ScreenHeader(title: t("運程推演", "Fortune", "Destino", "Sorte"),
                         subtitle: t("一生大運 · 十二年流年 · 逐月月運", "Pillars · Annual · Monthly", "Pilares · Anual · Mensual", "Pilastri · Annuale · Mensile"))

            ZSegment(titles: [t("大運", "Pillars", "Pilares", "Pilastri"),
                              t("流年", "Annual", "Anual", "Annuale"),
                              t("月運", "Monthly", "Mensual", "Mensile")],
                     selection: $seg)

            Group {
                switch seg {
                case 0: luckSection
                case 1: yearSection
                default: monthSection
                }
            }
            .id(seg)
            .transition(.opacity)
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
        .sheet(item: $aspectsPeriod) { p in
            LuckAspectsView(period: p, destiny: destiny).environmentObject(state)
        }
    }

    // MARK: 大運

    private var luckSection: some View {
        let t = state.t
        let periods = destiny.luckPeriods(count: 11)
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: t("一生大運時間軸", "Lifetime Pillars", "Pilares de Vida", "Pilastri di Vita"),
                              accent: Z.lime)
                LuckTimeline(periods: periods, birthYear: destiny.birth.year, currentYear: thisYear) { p in
                    detail = DetailItem(row: p.row, triggers: .luck(p, in: destiny), context: t("大運 \(p.span)", "Pillar \(p.span)", "Pilar \(p.span)", "Pilastro \(p.span)"))
                }
            }
            .zPanel(padding: 14)

            ForEach(Array(periods.enumerated()), id: \.offset) { i, p in
                let now = p.contains(thisYear)
                SummaryCard(tag: now ? t("目前", "NOW", "AHORA", "ORA") : "",
                            title: p.span,
                            caption: t("\(p.length)年", "\(p.length) yrs", "\(p.length) años", "\(p.length) anni"),
                            row: p.row, lang: state.lang, accent: now ? Z.lime : Z.ink,
                            palaceHint: t("十二方面", "12 ASPECTS", "12 ASPECTOS", "12 ASPETTI")) {
                    detail = DetailItem(row: p.row, triggers: .luck(p, in: destiny), context: t("大運 \(p.span)", "Pillar \(p.span)", "Pilar \(p.span)", "Pilastro \(p.span)"))
                } onPalaceTap: {
                    aspectsPeriod = p
                }
                .popIn(Double(min(i, 6)) * 0.03)
            }
        }
    }

    // MARK: 流年

    private var yearSection: some View {
        let t = state.t
        let start = year
        let highlight = (thisYear >= start && thisYear < start + 12) ? thisYear - start : nil
        return VStack(alignment: .leading, spacing: 10) {
            YearStepper(year: $year, title: t("由這一年起算十二年", "Twelve years starting from", "Doce años desde", "Dodici anni da"),
                        lang: state.lang, birthYear: destiny.birth.year)
            ForEach(0..<12, id: \.self) { k in
                let y = start + k
                let r = destiny.year(y)
                Button {
                    Haptics.tap()
                    detail = DetailItem(row: r, triggers: .yearNatal(y, in: destiny), context: t("\(y) 流年", "\(y) Annual", "\(y) Anual", "\(y) Annuale"))
                } label: {
                    RowLine(row: r, lang: state.lang, label: "\(y)", highlight: k == highlight)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(k) * 0.018)
            }
        }
    }

    // MARK: 月運

    private var monthSection: some View {
        let t = state.t
        let months = destiny.monthChart(year: year)
        let thisMonth = Calendar(identifier: .gregorian).component(.month, from: Date())
        let highlight = year == thisYear ? thisMonth - 1 : nil
        return VStack(alignment: .leading, spacing: 10) {
            YearStepper(year: $year, title: t("選擇年份", "Selected year", "Año seleccionado", "Anno selezionato"),
                        lang: state.lang, birthYear: destiny.birth.year)
            ForEach(months) { mo in
                Button {
                    Haptics.tap()
                    detail = DetailItem(row: mo.row, context: t("\(year)年\(mo.month)月 月運", "\(t.month(mo.month)) \(year)", "\(t.month(mo.month)) \(year)", "\(t.month(mo.month)) \(year)"))
                } label: {
                    RowLine(row: mo.row, lang: state.lang, label: t.month(mo.month), highlight: mo.month - 1 == highlight, accent: Z.lime)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(mo.month) * 0.018)
            }
        }
    }
}

/// 橫向大運時間軸（斜切漫畫色塊＋當前階段斜標）
struct LuckTimeline: View {
    @EnvironmentObject var state: AppState
    let periods: [LuckPeriod]
    let birthYear: Int
    let currentYear: Int
    let onTap: (LuckPeriod) -> Void

    private let unit: CGFloat = 15

    var body: some View {
        let t = state.t
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 7) {
                    ForEach(periods) { p in
                        let now = p.contains(currentYear)
                        let startAge = max(0, p.startYear - birthYear)
                        let endAge = max(0, p.endYear - birthYear)
                        let v = p.row.reading.verdict
                        Button {
                            Haptics.tap()
                            onTap(p)
                        } label: {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 4) {
                                    if now {
                                        P5Slant(slant: 2.5)
                                            .fill(Z.ink)
                                            .frame(width: 6, height: 10)
                                    }
                                    Text(verbatim: "\(p.startYear)")
                                        .font(Z.mono(10.5, now ? .black : .bold))
                                        .foregroundColor(now ? Z.limeText : Z.dim)
                                }

                                ZStack(alignment: .leading) {
                                    P5Slant(slant: 8)
                                        .fill(Z.ink)
                                        .offset(x: 2.5, y: 2.5)
                                    P5Slant(slant: 8)
                                        .fill(v.badgeFill)
                                    P5Slant(slant: 8)
                                        .stroke(Z.ink, lineWidth: now ? 2.6 : 1.6)

                                    VStack(alignment: .leading, spacing: 0) {
                                        Text(verbatim: "\(p.row.palace)")
                                            .font(Z.display(26))
                                        Text(v.glyph(state.lang))
                                            .font(.system(size: 10.5, weight: .black))
                                    }
                                    .foregroundColor(v.badgeText)
                                    .padding(.horizontal, 12)
                                }
                                .frame(height: 50)

                                Text(t("\(startAge)–\(endAge)歲", "age \(startAge)–\(endAge)", "\(startAge)–\(endAge) años", "\(startAge)–\(endAge) anni"))
                                    .font(.system(size: 10, weight: .bold).monospacedDigit())
                                    .foregroundColor(Z.dim)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .frame(width: max(62, CGFloat(p.length) * unit))
                        }
                        .buttonStyle(PressStyle())
                        .id(p.startYear)
                    }
                }
                .padding(.vertical, 5)
                .padding(.horizontal, 3)
            }
            .onAppear {
                if let now = periods.first(where: { $0.contains(currentYear) }) {
                    proxy.scrollTo(now.startYear, anchor: .center)
                }
            }
        }
    }
}

/// 大運十二方面彈頁。
struct LuckAspectsView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let period: LuckPeriod
    let destiny: Destiny

    var body: some View {
        let t = state.t
        let aspects = destiny.luckAspects(containing: period.startYear)
        NavigationStack {
            ZStack {
                ZBackground(accent: Z.lime)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .top) {
                            ScreenHeader(title: t("大運十二方面", "Twelve Aspects", "Doce Aspectos", "Dodici Aspetti"),
                                         subtitle: period.span)
                            Spacer()
                            CloseButton { dismiss() }
                                .padding(.top, 8)
                        }

                        NavigationLink {
                            RowDetailView(row: period.row, triggers: .luck(period, in: destiny),
                                          context: t("大運 \(period.span)", "Pillar \(period.span)", "Pilar \(period.span)", "Pilastro \(period.span)"))
                        } label: {
                            VStack(alignment: .leading, spacing: 9) {
                                Text(t("本段大運主運勢（點擊查看引動）", "Main reading of this pillar", "Lectura principal de este pilar", "Lettura principale di questo pilastro"))
                                    .font(.system(size: 12, weight: .black))
                                    .foregroundColor(Z.dim)
                                RowLine(row: period.row, lang: state.lang, label: period.span, highlight: true, accent: Z.lime)
                            }
                            .zPanel(padding: 13)
                        }
                        .buttonStyle(PressStyle())

                        SectionHeader(title: t("十二方面明細", "All twelve aspects", "Los doce aspectos", "Tutti i dodici aspetti"),
                                      onRedBackground: true)
                            .padding(.top, 4)

                        ForEach(aspects) { a in
                            NavigationLink {
                                RowDetailView(row: a.row, displayPalace: a.aspect,
                                              context: t("第\(a.aspect)個方面", "Aspect \(a.aspect)", "Aspecto \(a.aspect)", "Aspetto \(a.aspect)"))
                            } label: {
                                RowLine(row: a.row, lang: state.lang, palace: a.aspect, accent: Z.lime)
                            }
                            .buttonStyle(PressStyle())
                            .popIn(Double(a.aspect) * 0.02)
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 30)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - 合盤：生日合盤 ＋ 名字合盤（統一整合於單一預告信卡片）

struct SyncView: View {
    @EnvironmentObject var state: AppState
    let destiny: Destiny
    @State private var name = ""
    @State private var date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date()
    @State private var partner: Profile?
    @State private var nameSync: String?
    @State private var detail: DetailItem?
    @State private var editing = false

    private var hasResult: Bool { partner != nil || nameSync != nil }

    var body: some View {
        let t = state.t
        let mappedLetters = destiny.namePalaces(name)
        ScreenScaffold {
            ScreenHeader(title: t("雙人合盤", "Synastry", "Sinastría", "Sinastria"),
                         subtitle: t("生日合盤 · 英文名字合盤", "Birth Date Synastry · Name Synastry", "Por Fecha · Por Nombre", "Per Data · Per Nome"))

            if hasResult, !editing {
                Button {
                    Haptics.tap()
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.80)) { editing = true }
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 12.5, weight: .black))
                        Text(t("更換合盤對象", "Change partner", "Cambiar persona", "Cambia persona"))
                            .font(.system(size: 13.5, weight: .black))
                    }
                    .foregroundColor(Z.paper)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9.5)
                    .background {
                        ZStack {
                            P5Slant(slant: 6).fill(Z.ink).offset(x: 3, y: 3)
                            P5Slant(slant: 6).fill(Z.ink)
                            P5Slant(slant: 6).stroke(Z.paper, lineWidth: 2)
                        }
                    }
                }
                .buttonStyle(PressStyle())

                if let p = partner {
                    SyncResult(me: state.owner, meDestiny: destiny, partner: p) { item in detail = item }
                        .id(p.id)
                } else if let n = nameSync {
                    NameSyncResult(name: n, destiny: destiny) { item in detail = item }
                        .id(n)
                }
            } else {
                VStack(alignment: .leading, spacing: 15) {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome"),
                                      accent: Z.lime)
                        HStack(spacing: 8) {
                            ZTextField(placeholder: t("輸入英文字母（A–Z）", "English letters (A–Z)", "Letras inglesas (A–Z)", "Lettere inglesi (A–Z)"),
                                       text: $name, icon: "character.textbox")
                            Button {
                                guard !mappedLetters.isEmpty else { return }
                                Haptics.heavy()
                                dismissKeyboard()
                                let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.80)) {
                                    nameSync = n
                                    partner = nil
                                    editing = false
                                }
                            } label: {
                                Text(t("解析", "Go", "Ver", "Vai"))
                                    .font(.system(size: 15, weight: .black))
                                    .foregroundColor(Z.ink)
                                    .padding(.horizontal, 17)
                                    .padding(.vertical, 12.5)
                                    .background {
                                        ZStack {
                                            P5Slant(slant: 5).fill(Z.ink).offset(x: 2.5, y: 2.5)
                                            P5Slant(slant: 5).fill(Z.lime)
                                            P5Slant(slant: 5).stroke(Z.ink, lineWidth: 1.8)
                                        }
                                    }
                            }
                            .buttonStyle(PressStyle())
                            .opacity(mappedLetters.isEmpty ? 0.42 : 1)
                        }

                        if !mappedLetters.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 6) {
                                    ForEach(Array(mappedLetters.enumerated()), id: \.offset) { _, item in
                                        HaloBadge(text: "\(String(item.letter)) · \(t.palace(item.row.palace))", color: Z.ink, size: 11.5)
                                    }
                                }
                            }
                        }
                    }

                    Rectangle().fill(Z.ink).frame(height: 1.8)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("生日合盤（西曆）", "Birth Date Synastry", "Sinastría por Fecha", "Sinastria per Data"),
                                      accent: Z.lime)
                        BirthWheel(date: $date, lang: state.lang)

                        ZButton(title: t("開始合盤", "Sync Charts", "Combinar Cartas", "Combina le Carte"), color: Z.lime) {
                            let p = Profile(name: "", date: date)
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.80)) {
                                partner = p
                                nameSync = nil
                                editing = false
                            }
                        }
                        .padding(.top, 2)
                    }
                }
                .zPanel(padding: 15)
            }
        }
        .sheet(item: $detail) { item in
            DetailSheet(item: item).environmentObject(state)
        }
    }
}

struct NameSyncResult: View {
    @EnvironmentObject var state: AppState
    let name: String
    let destiny: Destiny
    let onOpen: (DetailItem) -> Void

    var body: some View {
        let t = state.t
        let lang = state.lang
        let items = destiny.namePalaces(name)
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome") + " · " + name,
                          onRedBackground: true)
            VStack(spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    Button {
                        Haptics.tap()
                        onOpen(DetailItem(row: item.row,
                                          triggers: .natal(item.row, in: destiny),
                                          context: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome") + " · \(item.letter)"))
                    } label: {
                        RowLine(row: item.row, lang: lang, label: String(item.letter), accent: Z.lime)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .popIn()
        }
    }
}

struct SyncResult: View {
    @EnvironmentObject var state: AppState
    let me: Profile?
    let meDestiny: Destiny
    let partner: Profile
    let onOpen: (DetailItem) -> Void

    var body: some View {
        let t = state.t
        let lang = state.lang
        let other = partner.destiny
        let syn = meDestiny.synastry(with: other)

        VStack(alignment: .leading, spacing: 16) {
            // 雙人對決風格對照卡
            HStack(spacing: 8) {
                side(me?.displayName(lang) ?? t("命主", "Seeker", "Consultante", "Consultante"), meDestiny, Z.limeText, .leading)
                ZStack {
                    P5Slant(slant: 6)
                        .fill(Z.ink)
                        .offset(x: 2.5, y: 2.5)
                    P5Slant(slant: 6)
                        .fill(Z.lime)
                    P5Slant(slant: 6)
                        .stroke(Z.ink, lineWidth: 1.8)
                    Text("×")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(Z.ink)
                }
                .frame(width: 42, height: 34)
                side(t("對方", "Partner", "Pareja", "Partner"), other, Z.ink, .trailing)
            }
            .zPanel(padding: 15)
            .popIn()

            // 合盤靈數與合盤九型卡
            EnneagramCard(lifeNumber: syn.lifeNumber,
                          customTag: t("合盤靈數 \(syn.lifeNumber)", "Composite Number \(syn.lifeNumber)", "Número Combinado \(syn.lifeNumber)", "Numero Combinato \(syn.lifeNumber)"))
                .popIn(0.04)

            SectionHeader(title: t("合盤十二宮", "Combined Twelve Palaces", "Doce Palacios Combinados", "Dodici Palazzi Combinati"),
                          onRedBackground: true)

            PalaceList(rows: syn.chart, lang: lang, accent: Z.lime) { _, r in
                onOpen(DetailItem(row: r, context: t("合盤", "Synastry", "Sinastría", "Sinastria")))
            }
        }
    }

    private func side(_ name: String, _ d: Destiny, _ color: Color, _ alignment: HorizontalAlignment) -> some View {
        let t = state.t
        let type = Enneagram.type(forLifeNumber: d.lifeNumber)
        return VStack(alignment: alignment, spacing: 3.5) {
            Text(name)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(Z.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: String(format: "%04d.%02d.%02d", d.birth.year, d.birth.month, d.birth.day))
                .font(Z.mono(10.5))
                .foregroundColor(Z.dim)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(t.lifeNumber)
                    .font(.system(size: 10, weight: .black))
                    .foregroundColor(Z.dim)
                Text(verbatim: "\(d.lifeNumber)")
                    .font(Z.display(34))
                    .foregroundColor(color)
            }
            Text(Enneagram.name(type, lang: state.lang))
                .font(.system(size: 11.5, weight: .black))
                .foregroundColor(Z.text.opacity(0.84))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .trailing)
    }
}

// MARK: - 設定（含十二宮含義辭典）

struct SettingsView: View {
    @EnvironmentObject var state: AppState
    let owner: Profile
    let destiny: Destiny
    @State private var editing = false
    @State private var confirmReset = false
    @State private var openPalace: Int?

    var body: some View {
        let t = state.t
        let lang = state.lang
        ScreenScaffold {
            ScreenHeader(title: t("設定與宮義", "Settings", "Ajustes", "Impostazioni"),
                         subtitle: t("本命資料 · 語言切換 · 十二宮完整含義", "Profile · Language · Twelve-Palace Lexicon", "Perfil · Idioma · Significados", "Profilo · Lingua · Significati"))

            // 本人資料
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: t("本命資料", "Your Birth Profile", "Tus Datos", "I Tuoi Dati"), accent: Z.lime)
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(owner.displayName(lang))
                            .font(.system(size: 20, weight: .black))
                            .foregroundColor(Z.text)
                        Text(t.date(owner.birth))
                            .font(Z.mono(11.5))
                            .foregroundColor(Z.dim)
                    }
                    Spacer()
                    VStack(spacing: 0) {
                        Text(t.lifeNumber)
                            .font(.system(size: 10, weight: .black))
                            .foregroundColor(Z.dim)
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.display(36))
                            .foregroundColor(Z.limeText)
                    }
                }
                Button {
                    Haptics.tap()
                    editing = true
                } label: {
                    rowLabel(icon: "pencil", text: t("修改出生資料", "Edit birth details", "Editar datos de nacimiento", "Modifica i dati di nascita"))
                }
                .buttonStyle(PressStyle())
            }
            .zPanel(padding: 15)

            // 語言
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: t("介面語言", "Language", "Idioma", "Lingua"), accent: Z.lime)
                VStack(spacing: 7) {
                    ForEach(Lang.available, id: \.self) { l in
                        choice(l.title, on: l == state.lang) { state.lang = l }
                    }
                }
            }
            .zPanel(padding: 15)

            // 十二宮含義
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: t("十二宮含義", "Meanings of the Twelve Palaces", "Significados de los Doce Palacios", "Significati dei Dodici Palazzi"),
                              accent: Z.lime)
                ForEach(1...12, id: \.self) { n in
                    PalaceIndexRow(palace: n, open: openPalace == n) {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                            openPalace = openPalace == n ? nil : n
                        }
                    }
                }
            }
            .zPanel(padding: 15)

            // 清除資料
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: t("本機資料", "Storage", "Datos", "Dati"), accent: Z.lime)
                Button {
                    Haptics.tap()
                    confirmReset = true
                } label: {
                    rowLabel(icon: "trash", text: t("清除全部資料", "Erase all data", "Borrar todos los datos", "Cancella tutti i dati"), color: Z.pink)
                }
                .buttonStyle(PressStyle())
                Text(t("所有資料僅儲存在這台手機本機，不會上傳至任何伺服器。",
                       "Everything stays on this device only and is never uploaded to any server.",
                       "Todo se guarda únicamente en este dispositivo y nunca se envía a ningún servidor.",
                       "Tutto resta salvato solo su questo dispositivo e non viene mai inviato ad alcun server."))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .zPanel(padding: 15)
        }
        .sheet(isPresented: $editing) {
            ProfileEditor(profile: owner).environmentObject(state)
        }
        .alert(t("清除全部資料？", "Erase all data?", "¿Borrar todos los datos?", "Cancellare tutti i dati?"), isPresented: $confirmReset) {
            Button(t("清除", "Erase", "Borrar", "Cancella"), role: .destructive) { state.reset() }
            Button(t("取消", "Cancel", "Cancelar", "Annulla"), role: .cancel) {}
        } message: {
            Text(t("本命資料會從本機移除，需重新輸入生日。",
                   "Your saved birth profile will be removed from this device.",
                   "Se borrarán tus datos guardados en este dispositivo.",
                   "I dati salvati su questo dispositivo verranno rimossi."))
        }
    }

    private func rowLabel(icon: String, text: String, color: Color = Z.ink) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .black))
                .foregroundColor(Z.paper)
                .frame(width: 28, height: 28)
                .background(P5Slant(slant: 4).fill(color))
            Text(text)
                .font(.system(size: 15, weight: .black))
                .foregroundColor(color == Z.pink ? Z.pink : Z.text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .black))
                .foregroundColor(Z.ink)
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 10)
        .background(P5Quad.card.fill(Z.panel2))
        .overlay(P5Quad.card.stroke(Z.ink, lineWidth: 1.6))
    }

    private func choice(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.spring(response: 0.24, dampingFraction: 0.80)) { action() }
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .black))
                    .foregroundColor(on ? Z.ink : Z.text)
                Spacer()
                if on {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12.5, weight: .black))
                        .foregroundColor(Z.ink)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10.5)
            .background(P5Slant(slant: 6).fill(on ? Z.lime : Z.panel2))
            .overlay(P5Slant(slant: 6).stroke(Z.ink, lineWidth: on ? 2 : 1.4))
        }
        .buttonStyle(PressStyle())
    }
}

struct PalaceIndexRow: View {
    @EnvironmentObject var state: AppState
    let palace: Int
    let open: Bool
    let toggle: () -> Void

    var body: some View {
        let lang = state.lang
        VStack(alignment: .leading, spacing: 9) {
            Button(action: toggle) {
                HStack(spacing: 10) {
                    Text(String(format: "%02d", palace))
                        .font(Z.display(26))
                        .foregroundColor(open ? Z.limeText : Z.text)
                        .frame(width: 32, alignment: .leading)
                    ElementTag(element: Element.of(palace: palace), lang: lang, compact: true)
                    VStack(alignment: .leading, spacing: 1.5) {
                        Text(Palace.shortName(palace, lang: lang))
                            .font(.system(size: 14.5, weight: .black))
                            .foregroundColor(Z.text)
                        Text(Palace.brief(palace, lang: lang))
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(Z.dim)
                            .lineLimit(2)
                    }
                    Spacer()
                    Image(systemName: "plus")
                        .font(.system(size: 11.5, weight: .black))
                        .foregroundColor(open ? Z.ink : Z.paper)
                        .rotationEffect(.degrees(open ? 45 : 0))
                        .frame(width: 24, height: 24)
                        .background(P5Slant(slant: 3.5).fill(open ? Z.lime : Z.ink))
                        .overlay(P5Slant(slant: 3.5).stroke(Z.ink, lineWidth: open ? 1.4 : 0))
                        .animation(.spring(response: 0.24, dampingFraction: 0.78), value: open)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if open {
                KeywordChips(words: Palace.keywords(palace, lang: lang), color: Z.lime)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            if palace < 12 {
                Rectangle().fill(Z.ink.opacity(0.16)).frame(height: 1.2)
            }
        }
    }
}
