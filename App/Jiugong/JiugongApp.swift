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
                .tint(Z.vermilion)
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
        ["sun.max.fill", "square.grid.2x2.fill", "sparkles", "person.2.fill", "gearshape.fill"][rawValue]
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

/// 宣紙膠囊懸浮導航欄：同心膠囊比例、朱砂選中章、五枚圖示與文字基準線嚴格對齊。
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
        .padding(5)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .overlay(Capsule().fill(Z.panel.opacity(0.88)))
                .shadow(color: Color(hex: 0x3A2E20, alpha: 0.10), radius: 14, x: 0, y: 5)
        }
        .overlay {
            Capsule().stroke(Z.line, lineWidth: 1)
        }
        .padding(.horizontal, 18)
        .padding(.bottom, 6)
    }

    private func tabButton(_ tab: Tab) -> some View {
        let on = tab == selection
        return Button {
            guard tab != selection else { return }
            Haptics.tap()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { selection = tab }
        } label: {
            VStack(spacing: 2.5) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14.5, weight: .semibold))
                    .frame(width: 22, height: 18, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 11, weight: on ? .bold : .medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(height: 14, alignment: .center)
            }
            .foregroundColor(on ? Z.paper : Z.dim)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(Capsule())
            .background {
                if on {
                    Capsule()
                        .fill(Z.vermilion)
                        .matchedGeometryEffect(id: "tab", in: ns)
                        .shadow(color: Z.vermilion.opacity(0.28), radius: 6, x: 0, y: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 首次入冊與揭曉

struct RegisterView: View {
    @EnvironmentObject var state: AppState
    @State private var name = ""
    @State private var date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2000, month: 1, day: 1)) ?? Date()
    @State private var reveal: Profile?

    var body: some View {
        let t = state.t
        ZStack {
            ZBackground(accent: Z.vermilion)
                .onTapGesture { dismissKeyboard() }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    AlmanacCrest(size: 92)
                        .padding(.top, 18)
                        .popIn()

                    VStack(spacing: 5) {
                        Text(t("九宮鏡", "Nine & Twelve", "Nueve y Doce", "Nove e Dodici"))
                            .font(Z.serif(34, .bold))
                            .foregroundColor(Z.text)
                        Text(t("九型人格 · 十二宮命書", "Enneagram · Twelve-Palace Almanac", "Eneagrama · Doce Palacios", "Enneagramma · Dodici Palazzi"))
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(Z.dim)
                    }
                    .popIn(0.04)

                    LangPicker()
                        .popIn(0.08)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("命主稱呼", "Name", "Nombre", "Nome"), accent: Z.vermilion)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.ochre)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    .popIn(0.12)

                    ZButton(title: t("展卷排盤", "Open Chart", "Abrir Carta", "Apri Carta")) {
                        withAnimation(.easeOut(duration: 0.22)) {
                            reveal = Profile(name: name, date: date)
                        }
                    }
                    .popIn(0.16)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 40)
            }
            .scrollDismissesKeyboard(.immediately)

            if let r = reveal {
                RevealView(profile: r) {
                    Haptics.success()
                    withAnimation(.easeInOut(duration: 0.28)) { state.owner = r }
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
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(on ? Z.paper : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7.5)
                        .background(Capsule().fill(on ? Z.vermilion : Z.panel))
                        .overlay(Capsule().stroke(on ? Color.clear : Z.line, lineWidth: 1))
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
                    Button { onDone() } label: {
                        Text(t("略過", "Skip", "Saltar", "Salta"))
                            .font(.system(size: 13, weight: .medium))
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
                        Text(t("正在定盤…", "Preparing chart…", "Calculando…", "Calcolo…"))
                            .font(Z.serif(14, .bold))
                            .foregroundColor(Z.dim)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.numeral(i == 0 ? 28 : 34, .bold))
                                        .foregroundColor(step > i ? Z.text : Z.line)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Z.panel2))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(step > i ? accent.opacity(0.5) : Z.line, lineWidth: 1))
                            }
                        }
                        if step > 3 {
                            HStack {
                                SealTag(text: t.lifeNumber, color: accent)
                                Spacer()
                                Text(verbatim: "\(d.lifeNumber)")
                                    .font(Z.numeral(38, .bold))
                                    .foregroundColor(accent)
                            }
                            .transition(.opacity)
                        }
                    }
                    .zPanel()
                    .padding(.horizontal, 22)
                } else {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.08))
                                .frame(width: 148, height: 148)
                            Circle()
                                .stroke(accent.opacity(0.45), lineWidth: 1.5)
                                .frame(width: 148, height: 148)
                            Circle()
                                .stroke(accent.opacity(0.20), lineWidth: 1)
                                .frame(width: 132, height: 132)
                            Text(verbatim: "\(type)")
                                .font(Z.numeral(88, .bold))
                                .foregroundColor(accent)
                        }
                        .transition(.scale(scale: 0.85).combined(with: .opacity))

                        SealTag(text: "\(t.lifeNumber) \(d.lifeNumber) · \(Enneagram.label(type, lang: lang))", color: accent, size: 12)

                        Text(Enneagram.name(type, lang: lang))
                            .font(Z.serif(lang == .zh ? 32 : 25, .bold))
                            .foregroundColor(Z.text)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.7)

                        Text(Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 13.5, weight: .medium))
                            .foregroundColor(Z.dim)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                    }
                }
                Spacer()
                if step >= 6 {
                    ZButton(title: t("進入命書", "Enter", "Entrar", "Entra"), color: accent) {
                        onDone()
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 22)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .task {
            for i in 1...4 {
                try? await Task.sleep(nanoseconds: 240_000_000)
                withAnimation(.easeOut(duration: 0.25)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 300_000_000)
            withAnimation(.spring(response: 0.40, dampingFraction: 0.76)) { step = 5 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 260_000_000)
            withAnimation(.easeOut(duration: 0.30)) { step = 6 }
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
            ZBackground(accent: Z.vermilion)
                .onTapGesture { dismissKeyboard() }
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center) {
                        ScreenHeader(title: t("修改出生資料", "Edit Profile", "Editar Datos", "Modifica Dati"))
                        CloseButton { dismiss() }
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("命主稱呼", "Name", "Nombre", "Nome"), accent: Z.vermilion)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期（西曆）", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.ochre)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    ZButton(title: t("儲存並重新排盤", "Save Changes", "Guardar", "Salva")) {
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
