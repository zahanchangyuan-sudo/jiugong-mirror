import SwiftUI
import JiugongCore

@main
struct JiugongApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .preferredColorScheme(.dark)
                .tint(Z.crimson)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        ZStack {
            Z.bg.ignoresSafeArea()
            if let owner = state.owner {
                MainView(owner: owner)
                    .id("\(owner.birth.year)-\(owner.birth.month)-\(owner.birth.day)")
                    .transition(.opacity)
            } else {
                RegisterView()
                    .transition(.opacity)
            }
        }
    }
}

enum Tab: Int, CaseIterable, Hashable {
    case today, chart, fortune, sync, settings

    func title(_ t: T) -> String {
        switch self {
        case .today: return t("今日", "Today", "Hoy", "Oggi")
        case .chart: return t("命盤", "Chart", "Carta", "Carta")
        case .fortune: return t("運程", "Fortune", "Destino", "Sorte")
        case .sync: return t("合盤", "Synastry", "Sinastría", "Sinastria")
        case .settings: return t("設定", "Settings", "Ajustes", "Impost.")
        }
    }
}

struct MainView: View {
    @EnvironmentObject var state: AppState
    let owner: Profile
    @State private var tab: Tab = .today
    @State private var loaded: Set<Tab> = [.today]

    var body: some View {
        let destiny = owner.destiny
        let accent = Z.typeColor(destiny.lifeNumber)
        ZStack(alignment: .bottom) {
            ZBackground(accent: accent)

            ZStack {
                if loaded.contains(.today) { TodayView(owner: owner, destiny: destiny).tabLayer(tab == .today) }
                if loaded.contains(.chart) { ChartScreen(owner: owner, destiny: destiny).tabLayer(tab == .chart) }
                if loaded.contains(.fortune) { FortuneView(destiny: destiny).tabLayer(tab == .fortune) }
                if loaded.contains(.sync) { SyncView(destiny: destiny).tabLayer(tab == .sync) }
                if loaded.contains(.settings) { SettingsView(owner: owner, destiny: destiny).tabLayer(tab == .settings) }
            }
            .transaction { $0.animation = nil }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            ZTabBar(selection: Binding(get: { tab }, set: { next in
                dismissKeyboard()
                loaded.insert(next)
                tab = next
            }))
        }
    }
}

private extension View {
    func tabLayer(_ active: Bool) -> some View {
        self
            .opacity(active ? 1 : 0)
            .allowsHitTesting(active)
            .accessibilityHidden(!active)
            .zIndex(active ? 1 : 0)
    }
}

/// Persona 5 怪盜指令底欄：對齊俐落的曜墨外框＋粗白描邊＋彈動緋紅斜切選中塊
struct ZTabBar: View {
    @EnvironmentObject var state: AppState
    @Binding var selection: Tab
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Tab.allCases, id: \.self) { t in
                tabButton(t)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background {
            ZStack {
                P5Quad.banner.fill(Z.ink).offset(x: 4, y: 4)
                P5Quad.banner.stroke(Z.paper, style: StrokeStyle(lineWidth: 5.5, lineJoin: .miter))
                P5Quad.banner.fill(Z.ink)
            }
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    private func tabButton(_ tab: Tab) -> some View {
        let on = tab == selection
        return Button {
            guard tab != selection else { return }
            Haptics.tap()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.78)) { selection = tab }
        } label: {
            VStack(spacing: 3) {
                ZTabGlyph(index: tab.rawValue, color: on ? Z.paper : Z.paper.opacity(0.68), active: on)
                    .frame(width: 20, height: 19, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 10.5, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(height: 13.5, alignment: .center)
            }
            .padding(.horizontal, 4)
            .foregroundColor(on ? Z.paper : Z.paper.opacity(0.68))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
            .background {
                if on {
                    P5Slant(slant: 7)
                        .fill(Z.crimson)
                        .overlay(P5Slant(slant: 7).stroke(Z.paper, lineWidth: 1.8))
                        .rotationEffect(.degrees(-2))
                        .matchedGeometryEffect(id: "tab", in: ns)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 首次註冊與覺醒揭曉儀式

struct RegisterView: View {
    @EnvironmentObject var state: AppState
    @State private var name = ""
    @State private var date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date()
    @State private var reveal: Profile?

    var body: some View {
        let t = state.t
        ZStack {
            ZBackground(accent: Z.crimson)
                .onTapGesture { dismissKeyboard() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    DialCrest(size: 98)
                        .padding(.top, 18)
                        .popIn()

                    VStack(spacing: 8) {
                        Text("May")
                            .font(Z.display(46))
                            .tracking(1)
                            .foregroundColor(Z.paper)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 4)
                            .background {
                                ZStack {
                                    P5Slant(slant: 9).fill(Z.ink).offset(x: 4, y: 4)
                                    P5Slant(slant: 9).fill(Z.ink)
                                    P5Slant(slant: 9).stroke(Z.paper, lineWidth: 2.2)
                                }
                            }
                            .rotationEffect(.degrees(-2.5))

                        Text(t("九型人格 × 十二宮命盤", "Enneagram × Twelve-Palace Reading", "Eneagrama × Carta de Doce Palacios", "Enneagramma × Carta dei Dodici Palazzi"))
                            .font(.system(size: 12.5, weight: .black))
                            .foregroundColor(Z.ink)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(P5Slant(slant: 5).fill(Z.paper))
                            .overlay(P5Slant(slant: 5).stroke(Z.ink, lineWidth: 1.6))
                    }
                    .popIn(0.05)

                    LangPicker()
                        .popIn(0.09)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.crimson)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.crimson)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    .popIn(0.13)

                    ZButton(title: t("開始排盤", "Decode Chart", "Ver Carta", "Apri Carta"), color: Z.ink) {
                        withAnimation(.easeOut(duration: 0.2)) {
                            reveal = Profile(name: name, date: date)
                        }
                    }
                    .popIn(0.17)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.immediately)

            if let r = reveal {
                RevealView(profile: r) {
                    Haptics.success()
                    withAnimation(.easeInOut(duration: 0.30)) { state.owner = r }
                }
                .transition(.opacity)
                .zIndex(2)
            }
        }
    }
}

struct LangPicker: View {
    @EnvironmentObject var state: AppState
    @Namespace private var langNS

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Lang.available, id: \.self) { l in
                let on = l == state.lang
                Button {
                    guard !on else { return }
                    Haptics.tap()
                    withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) { state.lang = l }
                } label: {
                    Text(verbatim: l.shortLabel)
                        .font(.system(size: 13.5, weight: .black))
                        .foregroundColor(on ? Z.ink : Z.paper.opacity(0.75))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8.5)
                        .background {
                            if on {
                                P5Slant(slant: 6)
                                    .fill(Z.paper)
                                    .overlay(P5Slant(slant: 6).stroke(Z.ink, lineWidth: 1.5))
                                    .matchedGeometryEffect(id: "langPill", in: langNS)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background {
            ZStack {
                P5Slant(slant: 6).fill(Z.ink).offset(x: 3, y: 3)
                P5Slant(slant: 6).fill(Z.ink)
                P5Slant(slant: 6).stroke(Z.paper, lineWidth: 1.8)
            }
        }
    }
}

/// 覺醒揭曉儀式：只顯示西曆出生年月日與靈數、九型人格（不顯示三柱數字）。
struct RevealView: View {
    @EnvironmentObject var state: AppState
    let profile: Profile
    var onDone: () -> Void

    @State private var step = 0
    @State private var flash = 0.0

    var body: some View {
        let t = state.t
        let lang = state.lang
        let d = profile.destiny
        let type = Enneagram.type(forLifeNumber: d.lifeNumber)
        let parts: [(String, String)] = [
            (t("年", "YEAR", "AÑO", "ANNO"), "\(profile.birth.year)"),
            (t("月", "MONTH", "MES", "MESE"), "\(profile.birth.month)"),
            (t("日", "DAY", "DÍA", "GIORNO"), "\(profile.birth.day)"),
        ]

        ZStack {
            ZBackground(accent: Z.crimson)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        onDone()
                    } label: {
                        Text(t("略過", "Skip", "Saltar", "Salta"))
                            .font(.system(size: 13, weight: .black))
                            .foregroundColor(Z.paper)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(P5Slant(slant: 5).fill(Z.ink))
                            .overlay(P5Slant(slant: 5).stroke(Z.paper, lineWidth: 1.8))
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)

                Spacer()
                if step < 5 {
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("正在定盤…", "Decoding birth chart…", "Calculando carta…", "Lettura in corso…"), accent: Z.crimson)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .black))
                                        .foregroundColor(step > i ? Z.crimson : Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.display(i == 0 ? 36 : 42))
                                        .foregroundColor(step > i ? Z.text : Z.line)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(P5Quad.card.fill(Z.panel2))
                                .overlay(P5Quad.card.stroke(step > i ? Z.ink : Z.line, lineWidth: 2))
                            }
                        }
                        if step > 3 {
                            HStack {
                                SkewTag(text: t.lifeNumber, bg: Z.crimson)
                                Spacer()
                                Text(verbatim: "\(d.lifeNumber)")
                                    .font(Z.display(46))
                                    .foregroundColor(Z.ink)
                            }
                            .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                    }
                    .zPanel()
                    .padding(.horizontal, 18)
                } else {
                    VStack(spacing: 10) {
                        ZStack {
                            P5Star()
                                .fill(Z.ink)
                                .frame(width: 210, height: 210)
                                .rotationEffect(.degrees(-12))
                                .offset(x: 6, y: 6)
                            P5Star()
                                .fill(Z.paper)
                                .frame(width: 206, height: 206)
                                .rotationEffect(.degrees(-12))
                            P5Star()
                                .fill(Z.ink)
                                .frame(width: 184, height: 184)
                                .rotationEffect(.degrees(-12))
                            Text(verbatim: "\(type)")
                                .font(Z.display(140))
                                .foregroundColor(Z.crimsonBright)
                                .offset(x: 4, y: 4)
                            Text(verbatim: "\(type)")
                                .font(Z.display(140))
                                .foregroundColor(Z.paper)
                        }
                        .frame(height: 215)
                        .transition(.scale(scale: 1.8).combined(with: .opacity))

                        SkewTag(text: "\(t.lifeNumber) \(d.lifeNumber)  ·  \(Enneagram.label(type, lang: lang))", bg: Z.ink, size: 12)

                        Text(Enneagram.name(type, lang: lang))
                            .font(.system(size: lang == .zh ? 34 : 26, weight: .black))
                            .foregroundColor(Z.ink)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 6)
                            .background {
                                ZStack {
                                    P5Quad.banner.fill(Z.ink).offset(x: 4, y: 4)
                                    P5Quad.banner.fill(Z.paper)
                                    P5Quad.banner.stroke(Z.ink, lineWidth: 2.2)
                                }
                            }
                            .rotationEffect(.degrees(-1.8))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)

                        Text(Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 13.5, weight: .black))
                            .foregroundColor(Z.paper)
                            .shadow(color: Z.ink, radius: 0, x: 1.5, y: 1.5)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 26)
                    }
                }
                Spacer()
                if step >= 6 {
                    ZButton(title: t("進入命盤", "Enter", "Entrar", "Entra"), color: Z.ink) {
                        onDone()
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 22)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            Color.white.opacity(flash).ignoresSafeArea().allowsHitTesting(false)
        }
        .task {
            for i in 1...4 {
                try? await Task.sleep(nanoseconds: 250_000_000)
                withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 340_000_000)
            flash = 0.75
            withAnimation(.spring(response: 0.36, dampingFraction: 0.65)) { step = 5 }
            withAnimation(.easeOut(duration: 0.40)) { flash = 0 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 260_000_000)
            withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) { step = 6 }
        }
    }
}

struct ProfileEditor: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var date: Date

    init(profile: Profile) {
        _name = State(initialValue: profile.name)
        _date = State(initialValue: profile.date)
    }

    var body: some View {
        let t = state.t
        ZStack {
            ZBackground(accent: Z.crimson)
                .onTapGesture { dismissKeyboard() }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        ScreenHeader(title: t("修改出生資料", "Edit Profile", "Editar Datos", "Modifica Dati"),
                                     subtitle: t("更改名字或西曆出生日期", "Update name or birth date", "Actualizar nombre o fecha", "Aggiorna nome o data"))
                        Spacer()
                        CloseButton { dismiss() }
                            .padding(.top, 8)
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.crimson)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.crimson)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    ZButton(title: t("儲存並更新命盤", "Save Changes", "Guardar", "Salva"), color: Z.ink) {
                        var p = state.owner ?? Profile(name: name, date: date)
                        p.name = name
                        p.birth = BirthDate(date, calendar: Calendar(identifier: .gregorian))
                        state.owner = p
                        dismiss()
                    }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }
}
