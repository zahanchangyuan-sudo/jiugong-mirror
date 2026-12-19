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
        ["bolt.fill", "square.grid.2x2.fill", "sparkles", "person.2.fill", "gearshape.fill"][rawValue]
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

/// 絕區零碳黑切角懸浮導航欄：螢光電綠選中斜塊、五個圖示與文字基準線嚴絲合縫對齊。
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
        .padding(.vertical, 6)
        .background {
            barShape
                .fill(Z.ink)
                .shadow(color: Color.black.opacity(0.20), radius: 12, x: 0, y: 5)
        }
        .overlay(alignment: .topLeading) {
            Rectangle().fill(Z.lime).frame(width: 28, height: 3)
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
                Image(systemName: tab.icon)
                    .font(.system(size: 14.5, weight: .bold))
                    .frame(width: 22, height: 18, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 10.5, weight: .black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
                    .frame(height: 14, alignment: .center)
            }
            .padding(.horizontal, 4)
            .foregroundColor(on ? Z.ink : Color(hex: 0xA8AAB6))
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
            .background {
                if on {
                    Parallelogram(slant: 6)
                        .fill(Z.lime)
                        .matchedGeometryEffect(id: "tab", in: ns)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 首次註冊與揭曉（MAY）

struct RegisterView: View {
    @EnvironmentObject var state: AppState
    @State private var name = ""
    @State private var date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date()
    @State private var reveal: Profile?

    var body: some View {
        let t = state.t
        ZStack {
            ZBackground(accent: Z.lime)
                .onTapGesture { dismissKeyboard() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 15) {
                    TVBot(size: 102)
                        .padding(.top, 16)
                        .popIn()

                    GlitchText(text: "MAY", font: Z.display(62))
                        .popIn(0.04)

                    Text(t("九型十二宮", "Nine & Twelve", "Nueve y Doce", "Nove e Dodici"))
                        .font(Z.heavy(18))
                        .foregroundColor(Z.green)
                        .skew()
                        .popIn(0.08)

                    LangPicker()
                        .popIn(0.11)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("代號", "Codename", "Nombre", "Nome"), accent: Z.lime)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellowFill)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel(Z.lime)
                    .popIn(0.14)

                    ZButton(title: t("開始解析", "Start", "Empezar", "Inizia")) {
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
                    withAnimation(.easeOut(duration: 0.18)) { state.lang = l }
                } label: {
                    Text(verbatim: l.shortLabel)
                        .font(.system(size: 13.5, weight: .black))
                        .foregroundColor(on ? Z.lime : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7.5)
                        .background(Parallelogram(slant: 6).fill(on ? Z.ink : Z.panel))
                        .overlay(Parallelogram(slant: 6).stroke(Z.ink.opacity(on ? 0 : 0.16), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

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
            HalftoneField(color: accent.opacity(0.13), spacing: 12)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button { onDone() } label: {
                        SkewTag(text: t("略過", "SKIP", "SALTAR", "SALTA"), bg: Z.ink, fg: Z.lime, size: 11)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)

                Spacer()
                if step < 5 {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(t("信號解析中…", "DECODING SIGNAL…", "ANALIZANDO…", "ANALISI…"))
                            .font(Z.mono(12, .heavy))
                            .foregroundColor(Z.dim)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .heavy))
                                        .foregroundColor(Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.displayMono(i == 0 ? 38 : 44))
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
                                    .font(Z.displayMono(44))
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
                                .foregroundColor(Z.ink.opacity(0.14))
                                .offset(x: 9, y: 9)
                            Text(verbatim: "\(type)")
                                .font(Z.display(220))
                                .foregroundColor(accent)
                        }
                        .frame(height: 205)
                        .transition(.scale(scale: 2.3).combined(with: .opacity))

                        SkewTag(text: "\(t.lifeNumber) \(d.lifeNumber)  ·  \(Enneagram.label(type, lang: lang))", bg: Z.ink, fg: Z.lime, size: 12)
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
                    ZButton(title: t("進入", "Enter", "Entrar", "Entra"), color: Z.lime) {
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
                try? await Task.sleep(nanoseconds: 250_000_000)
                withAnimation(.spring(response: 0.34, dampingFraction: 0.75)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 340_000_000)
            flash = 0.72
            withAnimation(.spring(response: 0.38, dampingFraction: 0.62)) { step = 5 }
            withAnimation(.easeOut(duration: 0.45)) { flash = 0 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 260_000_000)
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
            ZBackground(accent: Z.yellowFill)
                .onTapGesture { dismissKeyboard() }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center) {
                        ScreenHeader(title: t("修改出生資料", "Edit Profile", "Editar Datos", "Modifica Dati"),
                                     accent: Z.yellowFill)
                        CloseButton { dismiss() }
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("代號", "Codename", "Nombre", "Nome"), accent: Z.lime)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellowFill)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel(Z.yellowFill)
                    ZButton(title: t("儲存", "Save", "Guardar", "Salva")) {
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
