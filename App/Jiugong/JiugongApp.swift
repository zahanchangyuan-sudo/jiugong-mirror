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

/// 懸浮液態毛玻璃膠囊底欄（Aceternity Floating Dock × Animate UI Spring Pill）
struct ZTabBar: View {
    @EnvironmentObject var state: AppState
    @Binding var selection: Tab
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 2) {
            ForEach(Tab.allCases, id: \.self) { t in
                tabButton(t)
            }
        }
        .padding(5)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(Z.paper.opacity(0.80)))
                .shadow(color: Color.black.opacity(0.09), radius: 22, x: 0, y: 10)
                .shadow(color: Color.black.opacity(0.04), radius: 3, x: 0, y: 1)
        }
        .overlay {
            Capsule()
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.95), Color.black.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.9
                )
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 8)
    }

    private func tabButton(_ tab: Tab) -> some View {
        let on = tab == selection
        return Button {
            guard tab != selection else { return }
            Haptics.tap()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.80)) { selection = tab }
        } label: {
            VStack(spacing: 3) {
                ZTabGlyph(index: tab.rawValue, color: on ? Z.paper : Z.dim, active: on)
                    .scaleEffect(on ? 1.02 : 0.96)
                    .frame(width: 20, height: 19, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 10, weight: on ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .frame(height: 13, alignment: .center)
            }
            .padding(.horizontal, 4)
            .foregroundColor(on ? Z.paper : Z.dim)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(Capsule())
            .background {
                if on {
                    Capsule()
                        .fill(Z.ink)
                        .overlay(
                            Capsule().fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.14), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        )
                        .matchedGeometryEffect(id: "tab", in: ns)
                        .shadow(color: Z.ink.opacity(0.24), radius: 8, x: 0, y: 3)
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
            ZBackground(accent: Z.violet)
                .onTapGesture { dismissKeyboard() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    DialCrest(size: 92)
                        .padding(.top, 20)
                        .popIn()

                    VStack(spacing: 5) {
                        Text("May")
                            .font(.system(size: 34, weight: .bold))
                            .tracking(-0.8)
                            .foregroundColor(Z.text)
                        Text(t("九型人格 × 十二宮命盤", "Enneagram × Twelve-Palace Reading", "Eneagrama × Carta de Doce Palacios", "Enneagramma × Carta dei Dodici Palazzi"))
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(Z.dim)
                    }
                    .popIn(0.05)

                    LangPicker()
                        .popIn(0.09)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"))
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"))
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    .popIn(0.13)

                    ZButton(title: t("開始排盤", "Decode Chart", "Ver Carta", "Apri Carta")) {
                        withAnimation(.easeOut(duration: 0.22)) {
                            reveal = Profile(name: name, date: date)
                        }
                    }
                    .popIn(0.17)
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
    @Namespace private var langNS

    var body: some View {
        let trackShape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        let pillShape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        HStack(spacing: 3) {
            ForEach(Lang.available, id: \.self) { l in
                let on = l == state.lang
                Button {
                    guard !on else { return }
                    Haptics.tap()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { state.lang = l }
                } label: {
                    Text(verbatim: l.shortLabel)
                        .font(.system(size: 13, weight: on ? .bold : .medium))
                        .foregroundColor(on ? Z.text : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8.5)
                        .background {
                            if on {
                                pillShape
                                    .fill(Z.panel)
                                    .shadow(color: Color.black.opacity(0.07), radius: 6, y: 2)
                                    .shadow(color: Color.black.opacity(0.03), radius: 1, y: 1)
                                    .matchedGeometryEffect(id: "langPill", in: langNS)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3.5)
        .background(trackShape.fill(Z.track))
        .overlay(trackShape.stroke(Color.black.opacity(0.045), lineWidth: 0.8))
    }
}

/// 揭曉儀式：只顯示西曆出生年月日與靈數、九型人格（不顯示三柱數字）。
struct RevealView: View {
    @EnvironmentObject var state: AppState
    let profile: Profile
    var onDone: () -> Void

    @State private var step = 0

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
            ZBackground(accent: accent)

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        onDone()
                    } label: {
                        Text(t("略過", "Skip", "Saltar", "Salta"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Z.dim)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Z.panel.opacity(0.8)))
                            .overlay(Capsule().stroke(Color.black.opacity(0.06), lineWidth: 0.75))
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)

                Spacer()
                if step < 5 {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(t("正在定盤…", "Decoding birth chart…", "Calculando carta…", "Lettura in corso…"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Z.dim)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                let tileShape = RoundedRectangle(cornerRadius: 16, style: .continuous)
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.display(i == 0 ? 30 : 34))
                                        .foregroundColor(step > i ? Z.text : Z.dim2)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(tileShape.fill(Z.panel2))
                                .overlay(tileShape.stroke(step > i ? accent.opacity(0.35) : Color.black.opacity(0.05), lineWidth: 1))
                            }
                        }
                        if step > 3 {
                            HStack {
                                HaloBadge(text: t.lifeNumber, color: accent, size: 12)
                                Spacer()
                                Text(verbatim: "\(d.lifeNumber)")
                                    .font(Z.display(40))
                                    .foregroundColor(accent)
                            }
                            .padding(.top, 4)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                    .zPanel()
                    .padding(.horizontal, 20)
                } else {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [accent.opacity(0.18), accent.opacity(0.02)],
                                        center: .center,
                                        startRadius: 16,
                                        endRadius: 92
                                    )
                                )
                                .frame(width: 184, height: 184)
                            Text(verbatim: "\(type)")
                                .font(Z.display(128))
                                .foregroundColor(accent)
                        }
                        .transition(.scale(scale: 0.85).combined(with: .opacity))

                        HaloBadge(text: "\(t.lifeNumber) \(d.lifeNumber)  ·  \(Enneagram.label(type, lang: lang))", color: accent, size: 12)

                        Text(Enneagram.name(type, lang: lang))
                            .font(.system(size: lang == .zh ? 34 : 26, weight: .bold))
                            .tracking(-0.5)
                            .foregroundColor(Z.text)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)

                        Text(Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Z.dim)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                }
                Spacer()
                if step >= 6 {
                    ZButton(title: t("進入命盤", "Enter", "Entrar", "Entra")) {
                        onDone()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 22)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .task {
            for i in 1...4 {
                try? await Task.sleep(nanoseconds: 260_000_000)
                withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 320_000_000)
            withAnimation(.spring(response: 0.44, dampingFraction: 0.78)) { step = 5 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 260_000_000)
            withAnimation(.spring(response: 0.38, dampingFraction: 0.84)) { step = 6 }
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
            ZBackground(accent: Z.blue)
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
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"))
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"))
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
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
