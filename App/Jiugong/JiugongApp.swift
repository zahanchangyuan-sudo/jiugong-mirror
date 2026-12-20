import SwiftUI
import JiugongCore

@main
struct JiugongApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .preferredColorScheme(.light)
                .tint(Z.ink)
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

    var icon: String {
        ["sun.max.fill", "square.stack.3d.up.fill", "timeline.selection", "person.2.fill", "slider.horizontal.3"][rawValue]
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

struct ZTabBar: View {
    @EnvironmentObject var state: AppState
    @Binding var selection: Tab
    @Namespace private var ns

    private let barShape = CutCornerShape.zzz(14)

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Tab.allCases, id: \.self) { t in
                tabButton(t)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background {
            barShape
                .fill(.ultraThinMaterial)
                .overlay(barShape.fill(Z.paper.opacity(0.86)))
                .shadow(color: Color.black.opacity(0.09), radius: 16, x: 0, y: 6)
                .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
        }
        .overlay {
            barShape.stroke(Z.ink.opacity(0.13), lineWidth: 1.1)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private func tabButton(_ tab: Tab) -> some View {
        let on = tab == selection
        return Button {
            guard tab != selection else { return }
            Haptics.tap()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) { selection = tab }
        } label: {
            VStack(spacing: 3) {
                ZTabGlyph(index: tab.rawValue, color: on ? Z.ink : Z.dim)
                    .frame(width: 20, height: 18, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 10.5, weight: .black))
                    .tracking(0.2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(height: 13.5, alignment: .center)
            }
            .padding(.horizontal, 4)
            .foregroundColor(on ? Z.ink : Z.dim)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
            .background {
                if on {
                    Parallelogram(slant: 7)
                        .fill(Z.lime)
                        .overlay(Parallelogram(slant: 7).stroke(Z.ink.opacity(0.15), lineWidth: 1))
                        .matchedGeometryEffect(id: "tab", in: ns)
                        .shadow(color: Color.black.opacity(0.07), radius: 4, x: 0, y: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 首次註冊與揭曉儀式

struct RegisterView: View {
    @EnvironmentObject var state: AppState
    @State private var name = ""
    @State private var date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date()
    @State private var reveal: Profile?

    var body: some View {
        let t = state.t
        ZStack {
            ZBackground(accent: Z.blue)
                .onTapGesture { dismissKeyboard() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    DialCrest(size: 96)
                        .padding(.top, 16)
                        .popIn()

                    VStack(spacing: 6) {
                        Text("May")
                            .font(.system(size: 38, weight: .black))
                            .foregroundColor(Z.text)
                        Text(t("九型人格 × 十二宮命盤", "Enneagram × Twelve-Palace Reading", "Eneagrama × Carta de Doce Palacios", "Enneagramma × Carta dei Dodici Palazzi"))
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(Z.green)
                    }
                    .popIn(0.05)

                    LangPicker()
                        .popIn(0.10)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.green)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellow)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel(Z.lime)
                    .popIn(0.14)

                    ZButton(title: t("開始排盤", "Decode Chart", "Ver Carta", "Apri Carta")) {
                        withAnimation(.easeOut(duration: 0.2)) {
                            reveal = Profile(name: name, date: date)
                        }
                    }
                    .popIn(0.18)
                }
                .padding(.horizontal, 18)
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

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Lang.available, id: \.self) { l in
                let on = l == state.lang
                Button {
                    Haptics.tap()
                    withAnimation(.easeOut(duration: 0.2)) { state.lang = l }
                } label: {
                    Text(verbatim: l.shortLabel)
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(on ? Z.paper : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background(Parallelogram(slant: 6).fill(on ? Z.ink : Z.panel))
                        .overlay(Parallelogram(slant: 6).stroke(on ? Color.clear : Z.line, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// 揭曉儀式：只顯示西曆出生年月日與靈數、九型人格（不顯示三柱數字）。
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
        let accent = Z.typeColor(type)
        let parts: [(String, String)] = [
            (t("年", "YEAR", "AÑO", "ANNO"), "\(profile.birth.year)"),
            (t("月", "MONTH", "MES", "MESE"), "\(profile.birth.month)"),
            (t("日", "DAY", "DÍA", "GIORNO"), "\(profile.birth.day)"),
        ]

        ZStack {
            Z.bg.ignoresSafeArea()
            HalftoneField(color: accent.opacity(0.12), spacing: 12)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        onDone()
                    } label: {
                        Text(t("略過", "Skip", "Saltar", "Salta"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Z.dim)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)

                Spacer()
                if step < 5 {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(t("正在定盤…", "Decoding birth chart…", "Calculando carta…", "Lettura in corso…"))
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundColor(Z.dim)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundColor(Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.display(i == 0 ? 38 : 44))
                                        .foregroundColor(step > i ? Z.text : Z.line)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(CutCornerShape(tl: 0, tr: 10, br: 0, bl: 10).fill(Z.panel))
                                .overlay(CutCornerShape(tl: 0, tr: 10, br: 0, bl: 10)
                                    .stroke(step > i ? accent : Z.line, lineWidth: 1.5))
                            }
                        }
                        if step > 3 {
                            HStack {
                                SkewTag(text: t.lifeNumber, bg: accent)
                                Spacer()
                                Text(verbatim: "\(d.lifeNumber)")
                                    .font(Z.display(44))
                                    .foregroundColor(accent)
                            }
                            .transition(.move(edge: .leading).combined(with: .opacity))
                        }
                    }
                    .zPanel(accent)
                    .padding(.horizontal, 20)
                } else {
                    VStack(spacing: 6) {
                        ZStack {
                            Text(verbatim: "\(type)")
                                .font(Z.display(220))
                                .foregroundColor(accent.opacity(0.18))
                                .offset(x: 9, y: 9)
                            Text(verbatim: "\(type)")
                                .font(Z.display(220))
                                .foregroundColor(accent)
                        }
                        .frame(height: 205)
                        .transition(.scale(scale: 2.2).combined(with: .opacity))

                        SkewTag(text: "\(t.lifeNumber) \(d.lifeNumber)  ·  \(Enneagram.label(type, lang: lang))", bg: Z.ink, size: 12)
                        Text(Enneagram.name(type, lang: lang))
                            .font(Z.heavy(lang == .zh ? 40 : 30))
                            .foregroundColor(Z.text)
                            .skew()
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)
                            .padding(.top, 8)
                        Text(Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(accent)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                }
                Spacer()
                if step >= 6 {
                    ZButton(title: t("進入命盤", "Enter", "Entrar", "Entra"), color: accent) {
                        onDone()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            Color.white.opacity(flash).ignoresSafeArea().allowsHitTesting(false)
        }
        .task {
            for i in 1...4 {
                try? await Task.sleep(nanoseconds: 280_000_000)
                withAnimation(.spring(response: 0.34, dampingFraction: 0.75)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 380_000_000)
            flash = 0.7
            withAnimation(.spring(response: 0.38, dampingFraction: 0.65)) { step = 5 }
            withAnimation(.easeOut(duration: 0.45)) { flash = 0 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 280_000_000)
            withAnimation(.spring(response: 0.38, dampingFraction: 0.80)) { step = 6 }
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
            ZBackground(accent: Z.yellow)
                .onTapGesture { dismissKeyboard() }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        ScreenHeader(title: t("修改出生資料", "Edit Profile", "Editar Datos", "Modifica Dati"),
                                     subtitle: t("更改名字或西曆出生日期", "Update name or birth date", "Actualizar nombre o fecha", "Aggiorna nome o data"),
                                     accent: Z.yellow)
                        Spacer()
                        CloseButton { dismiss() }
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.green)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellow)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel(Z.yellow)
                    ZButton(title: t("儲存並更新命盤", "Save Changes", "Guardar", "Salva")) {
                        var p = state.owner ?? Profile(name: name, date: date)
                        p.name = name
                        p.birth = BirthDate(date, calendar: Calendar(identifier: .gregorian))
                        state.owner = p
                        dismiss()
                    }
                }
                .padding(18)
            }
            .scrollDismissesKeyboard(.immediately)
        }
    }
}
