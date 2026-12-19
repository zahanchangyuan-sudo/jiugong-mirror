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
                         accent: Z.yellowFill)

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
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: t("一生大運時間軸", "Lifetime Pillars", "Pilares de Vida", "Pilastri di Vita"),
                              accent: Z.orange)
                LuckTimeline(periods: periods, birthYear: destiny.birth.year, currentYear: thisYear) { p in
                    detail = DetailItem(row: p.row, triggers: .luck(p, in: destiny), context: t("大運 \(p.span)", "Pillar \(p.span)", "Pilar \(p.span)", "Pilastro \(p.span)"))
                }
            }
            .zPanel(Z.orange)

            ForEach(Array(periods.enumerated()), id: \.offset) { i, p in
                let now = p.contains(thisYear)
                SummaryCard(tag: now ? t("目前", "NOW", "AHORA", "ORA") : "",
                            title: p.span,
                            caption: t("\(p.length)年", "\(p.length) yrs", "\(p.length) años", "\(p.length) anni"),
                            row: p.row, lang: state.lang, accent: now ? Z.lime : Z.orange,
                            palaceHint: t("十二方面", "12 ASPECTS", "12 ASPECTOS", "12 ASPETTI")) {
                    detail = DetailItem(row: p.row, triggers: .luck(p, in: destiny), context: t("大運 \(p.span)", "Pillar \(p.span)", "Pilar \(p.span)", "Pilastro \(p.span)"))
                } onPalaceTap: {
                    aspectsPeriod = p
                }
                .popIn(Double(min(i, 6)) * 0.032)
            }
        }
    }

    // MARK: 流年

    private var yearSection: some View {
        let t = state.t
        let start = year
        let highlight = (thisYear >= start && thisYear < start + 12) ? thisYear - start : nil
        return VStack(alignment: .leading, spacing: 9) {
            YearStepper(year: $year, title: t("由這一年起算十二年", "Twelve years from", "Doce años desde", "Dodici anni da"),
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
        return VStack(alignment: .leading, spacing: 9) {
            YearStepper(year: $year, title: t("選擇流月年份", "Selected year", "Año seleccionado", "Anno selezionato"),
                        lang: state.lang, birthYear: destiny.birth.year)
            ForEach(months) { mo in
                Button {
                    Haptics.tap()
                    detail = DetailItem(row: mo.row, context: t("\(year)年\(mo.month)月 月運", "\(t.month(mo.month)) \(year)", "\(t.month(mo.month)) \(year)", "\(t.month(mo.month)) \(year)"))
                } label: {
                    RowLine(row: mo.row, lang: state.lang, label: t.month(mo.month), highlight: mo.month - 1 == highlight, accent: Z.cyan)
                }
                .buttonStyle(PressStyle())
                .popIn(Double(mo.month) * 0.018)
            }
        }
    }
}

/// 橫向等比例大運斜塊時間軸。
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
                HStack(alignment: .top, spacing: 6) {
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
                                Text(verbatim: "\(p.startYear)")
                                    .font(Z.mono(10, now ? .heavy : .medium))
                                    .foregroundColor(now ? Z.text : Z.dim)
                                ZStack(alignment: .leading) {
                                    Parallelogram(slant: 8)
                                        .fill(v.badgeFill)
                                        .frame(height: 48)
                                    VStack(alignment: .leading, spacing: 0) {
                                        Text(verbatim: "\(p.row.palace)")
                                            .font(Z.displayMono(24))
                                        Text(v.glyph(state.lang))
                                            .font(.system(size: 10, weight: .black))
                                    }
                                    .foregroundColor(v.badgeText)
                                    .padding(.horizontal, 12)
                                }
                                .overlay(Parallelogram(slant: 8).stroke(now ? Z.ink : .clear, lineWidth: 2.8))
                                Text(t("\(startAge)–\(endAge)歲", "age \(startAge)–\(endAge)", "\(startAge)–\(endAge) años", "\(startAge)–\(endAge) anni"))
                                    .font(.system(size: 9.5, weight: .bold))
                                    .foregroundColor(Z.dim)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.7)
                            }
                            .frame(width: max(56, CGFloat(p.length) * unit))
                        }
                        .buttonStyle(PressStyle())
                        .id(p.startYear)
                    }
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 2)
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
                ZBackground(accent: Z.orange)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .center) {
                            ScreenHeader(title: t("大運十二方面", "Twelve Aspects", "Doce Aspectos", "Dodici Aspetti"),
                                         trailing: period.span,
                                         accent: Z.orange)
                            CloseButton { dismiss() }
                        }

                        NavigationLink {
                            RowDetailView(row: period.row, triggers: .luck(period, in: destiny),
                                          context: t("大運 \(period.span)", "Pillar \(period.span)", "Pilar \(period.span)", "Pilastro \(period.span)"))
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(t("本段大運主運勢（點擊查看引動）", "Main reading of this pillar", "Lectura principal de este pilar", "Lettura principale di questo pilastro"))
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Z.dim)
                                RowLine(row: period.row, lang: state.lang, label: period.span, highlight: true, accent: Z.orange)
                            }
                            .zPanel(Z.orange)
                        }
                        .buttonStyle(PressStyle())

                        SectionHeader(title: t("十二方面明細", "All twelve aspects", "Los doce aspectos", "Tutti i dodici aspetti"),
                                      accent: Z.orange)

                        VStack(spacing: 8) {
                            ForEach(aspects) { a in
                                NavigationLink {
                                    RowDetailView(row: a.row, displayPalace: a.aspect,
                                                  context: t("第\(a.aspect)個方面", "Aspect \(a.aspect)", "Aspecto \(a.aspect)", "Aspetto \(a.aspect)"))
                                } label: {
                                    RowLine(row: a.row, lang: state.lang, palace: a.aspect, accent: Z.orange)
                                }
                                .buttonStyle(PressStyle())
                                .popIn(Double(a.aspect) * 0.02)
                            }
                        }
                    }
                    .padding(18)
                    .padding(.bottom, 30)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// MARK: - 合盤（名字合盤與生日合盤合在同一張切角卡內，不拆成兩半）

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
            HStack(alignment: .center) {
                ScreenHeader(title: t("雙人合盤", "Synastry", "Sinastría", "Sinastria"),
                             accent: Z.pink)
                if hasResult, !editing {
                    Button {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.30, dampingFraction: 0.85)) { editing = true }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 11.5, weight: .black))
                            Text(t("更換對象", "Change", "Cambiar", "Cambia"))
                                .font(Z.heavy(12.5))
                        }
                        .foregroundColor(Z.lime)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7.5)
                        .background(Parallelogram(slant: 5).fill(Z.ink))
                    }
                    .buttonStyle(PressStyle())
                }
            }

            if hasResult, !editing {
                if let p = partner {
                    SyncResult(me: state.owner, meDestiny: destiny, partner: p) { item in detail = item }
                        .id(p.id)
                } else if let n = nameSync {
                    NameSyncResult(name: n, destiny: destiny) { item in detail = item }
                        .id(n)
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    SectionHeader(title: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome"),
                                  accent: Z.pink)
                    HStack(spacing: 8) {
                        ZTextField(placeholder: t("輸入英文字母（A–Z）", "English letters (A–Z)", "Letras inglesas (A–Z)", "Lettere inglesi (A–Z)"),
                                   text: $name, icon: "character.textbox", accent: Z.pink)
                        Button {
                            guard !mappedLetters.isEmpty else { return }
                            Haptics.heavy()
                            dismissKeyboard()
                            let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                nameSync = n
                                partner = nil
                                editing = false
                            }
                        } label: {
                            Text(t("解析", "Go", "Ver", "Vai"))
                                .font(Z.heavy(15))
                                .foregroundColor(Z.paper)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12.5)
                                .background(CutCornerShape.zzz(10).fill(Z.pink))
                                .overlay(CutCornerShape.zzz(10).stroke(Z.ink.opacity(0.25), lineWidth: 1.2))
                        }
                        .buttonStyle(PressStyle())
                        .opacity(mappedLetters.isEmpty ? 0.42 : 1)
                        .disabled(mappedLetters.isEmpty)
                    }

                    if !mappedLetters.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(Array(mappedLetters.enumerated()), id: \.offset) { _, item in
                                    Text("\(String(item.letter)) · \(t.palace(item.row.palace))")
                                        .font(.system(size: 11.5, weight: .black))
                                        .foregroundColor(Z.pink)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(Parallelogram(slant: 4).fill(Z.pink.opacity(0.10)))
                                }
                            }
                        }
                    }

                    SectionHeader(title: t("生日合盤（西曆）", "Birth Date Synastry", "Sinastría por Fecha", "Sinastria per Data"),
                                  accent: Z.pink)
                    BirthWheel(date: $date, lang: state.lang)

                    ZButton(title: t("開始合盤", "Sync Charts", "Combinar Cartas", "Combina le Carte"), color: Z.pink) {
                        let p = Profile(name: "", date: date)
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                            partner = p
                            nameSync = nil
                            editing = false
                        }
                    }
                }
                .zPanel(Z.pink)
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
        VStack(alignment: .leading, spacing: 11) {
            SectionHeader(title: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome") + " · " + name,
                          accent: Z.pink)
            VStack(spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    Button {
                        Haptics.tap()
                        onOpen(DetailItem(row: item.row,
                                          triggers: .natal(item.row, in: destiny),
                                          context: t("名字合盤", "Name Synastry", "Sinastría por Nombre", "Sinastria per Nome") + " · \(item.letter)"))
                    } label: {
                        RowLine(row: item.row, lang: lang, label: String(item.letter), accent: Z.pink)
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
            HStack(spacing: 8) {
                side(me?.displayName(lang) ?? t("命主", "Seeker", "Consultante", "Consultante"), meDestiny, Z.green, .leading)
                ZStack {
                    Parallelogram(slant: 8).fill(Z.pink).frame(width: 46, height: 34)
                    Text("VS").font(Z.display(24)).foregroundColor(Z.paper)
                }
                side(t("對方", "Partner", "Pareja", "Partner"), other, Z.cyan, .trailing)
            }
            .padding(14)
            .background(
                ZStack {
                    CutCornerShape.zzz(18).fill(Color.black.opacity(0.075)).offset(x: 2.5, y: 3)
                    CutCornerShape.zzz(18).fill(Z.panel)
                }
            )
            .overlay(HalftoneField(color: Z.pink.opacity(0.09), spacing: 10).clipShape(CutCornerShape.zzz(18)))
            .overlay(CutCornerShape.zzz(18).stroke(Z.ink.opacity(0.18), lineWidth: 1.3))
            .popIn()

            EnneagramCard(lifeNumber: syn.lifeNumber,
                          customTag: t("合盤靈數 \(syn.lifeNumber)", "Composite Number \(syn.lifeNumber)", "Número Combinado \(syn.lifeNumber)", "Numero Combinato \(syn.lifeNumber)"))
                .popIn(0.04)

            SectionHeader(title: t("合盤十二宮", "Combined Twelve Palaces", "Doce Palacios Combinados", "Dodici Palazzi Combinati"),
                          accent: Z.pink)

            PalaceList(rows: syn.chart, lang: lang, accent: Z.pink) { _, r in
                onOpen(DetailItem(row: r, context: t("合盤", "Synastry", "Sinastría", "Sinastria")))
            }
        }
    }

    private func side(_ name: String, _ d: Destiny, _ color: Color, _ alignment: HorizontalAlignment) -> some View {
        let t = state.t
        let type = Enneagram.type(forLifeNumber: d.lifeNumber)
        return VStack(alignment: alignment, spacing: 3) {
            Text(name)
                .font(Z.heavy(16))
                .foregroundColor(Z.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(verbatim: String(format: "%04d.%02d.%02d", d.birth.year, d.birth.month, d.birth.day))
                .font(Z.mono(10.5))
                .foregroundColor(Z.dim)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(t.lifeNumber)
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(Z.dim)
                Text(verbatim: "\(d.lifeNumber)")
                    .font(Z.displayMono(34))
                    .foregroundColor(color)
            }
            Text(Enneagram.name(type, lang: state.lang))
                .font(.system(size: 11.5, weight: .heavy))
                .foregroundColor(Z.text.opacity(0.82))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .trailing)
    }
}

// MARK: - 設定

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
                         accent: Z.lime)

            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: t("本命資料", "Your Birth Profile", "Tus Datos", "I Tuoi Dati"), accent: Z.lime)
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(owner.displayName(lang)).font(Z.heavy(20)).foregroundColor(Z.text)
                        Text(t.date(owner.birth)).font(Z.mono(11.5)).foregroundColor(Z.dim)
                    }
                    Spacer()
                    VStack(spacing: 0) {
                        Text(t.lifeNumber).font(.system(size: 9.5, weight: .heavy)).foregroundColor(Z.dim)
                        Text(verbatim: "\(destiny.lifeNumber)")
                            .font(Z.displayMono(34))
                            .foregroundColor(Z.typeColor(destiny.lifeNumber))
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
            .zPanel(Z.lime)

            VStack(alignment: .leading, spacing: 9) {
                SectionHeader(title: t("介面語言", "Language", "Idioma", "Lingua"), accent: Z.cyan)
                ForEach(Lang.available, id: \.self) { l in
                    choice(l.title, on: l == state.lang) { state.lang = l }
                }
            }
            .zPanel(Z.cyan)

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: t("十二宮含義", "Meanings of the Twelve Palaces", "Significados de los Doce Palacios", "Significati dei Dodici Palazzi"),
                              accent: Z.yellowFill)
                ForEach(1...12, id: \.self) { n in
                    PalaceIndexRow(palace: n, open: openPalace == n) {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                            openPalace = openPalace == n ? nil : n
                        }
                    }
                }
            }
            .zPanel(Z.yellowFill)

            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: t("本機資料", "Storage", "Datos", "Dati"), accent: Z.pink)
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
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Z.dim)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .zPanel(Z.pink)

            Text("MAY · NINE & TWELVE")
                .font(Z.mono(10.5, .bold))
                .foregroundColor(Z.dim)
                .frame(maxWidth: .infinity)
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

    private func rowLabel(icon: String, text: String, color: Color = Z.lime) -> some View {
        let darkIcon = (color == Z.lime || color == Z.yellow || color == Z.yellowFill || color == Z.greenFill)
        return HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .black))
                .foregroundColor(darkIcon ? Z.ink : Z.paper)
                .frame(width: 28, height: 28)
                .background(Parallelogram(slant: 4).fill(color))
            Text(text).font(Z.heavy(15)).foregroundColor(Z.text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Z.dim)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .background(Parallelogram(slant: 6).fill(Z.panel2))
    }

    private func choice(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeOut(duration: 0.18)) { action() }
        } label: {
            HStack {
                Text(title).font(Z.heavy(15)).foregroundColor(Z.ink)
                Spacer()
                if on {
                    Image(systemName: "checkmark").font(.system(size: 13, weight: .black)).foregroundColor(Z.ink)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10.5)
            .background(Parallelogram(slant: 6).fill(on ? Z.lime : Z.panel2))
        }
        .buttonStyle(.plain)
    }
}

struct PalaceIndexRow: View {
    @EnvironmentObject var state: AppState
    let palace: Int
    let open: Bool
    let toggle: () -> Void

    var body: some View {
        let lang = state.lang
        VStack(alignment: .leading, spacing: 8) {
            Button(action: toggle) {
                HStack(spacing: 10) {
                    Text(String(format: "%02d", palace))
                        .font(Z.displayMono(26))
                        .foregroundColor(open ? Z.green : Z.text)
                        .frame(width: 34, alignment: .leading)
                    ElementTag(element: Element.of(palace: palace), lang: lang, compact: true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(Palace.shortName(palace, lang: lang)).font(Z.heavy(14)).foregroundColor(Z.text)
                        Text(Palace.brief(palace, lang: lang)).font(.system(size: 11.5)).foregroundColor(Z.dim).lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: open ? "minus" : "plus")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(Z.dim)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if open {
                KeywordChips(words: Palace.keywords(palace, lang: lang), color: Element.of(palace: palace).color)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
            if palace < 12 {
                Rectangle().fill(Z.line.opacity(0.8)).frame(height: 1)
            }
        }
    }
}
