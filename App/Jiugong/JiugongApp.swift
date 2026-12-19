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

    /// 視覺重心一致的五枚圖示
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

/// 精準對齊的底部導航欄：對稱圓角外框、四邊等距內距、固定圖示框高與固定文字行高。
struct ZTabBar: View {
    @EnvironmentObject var state: AppState
    @Binding var selection: Tab
    @Namespace private var ns

    private let barShape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Tab.allCases, id: \.self) { t in
                tabButton(t)
            }
        }
        .padding(6)
        .background {
            barShape
                .fill(.ultraThinMaterial)
                .overlay(barShape.fill(Z.paper.opacity(0.86)))
                .shadow(color: Color.black.opacity(0.09), radius: 14, x: 0, y: 4)
        }
        .overlay {
            barShape.stroke(Z.line, lineWidth: 1)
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
            VStack(spacing: 3) {
                Image(systemName: tab.icon)
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 22, height: 20, alignment: .center)
                Text(tab.title(state.t))
                    .font(.system(size: 11, weight: on ? .bold : .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .frame(height: 14, alignment: .center)
            }
            .foregroundColor(on ? Z.ink : Z.dim)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .contentShape(Rectangle())
            .background {
                if on {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Z.lime)
                        .matchedGeometryEffect(id: "tab", in: ns)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 首次註冊與揭曉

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
                    DialCrest(size: 88)
                        .padding(.top, 20)
                        .popIn()

                    Text(t("九宮鏡", "Nine & Twelve", "Nueve y Doce", "Nove e Dodici"))
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(Z.text)
                        .popIn(0.04)

                    LangPicker()
                        .popIn(0.08)

                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.green)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellow)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
                    .popIn(0.12)

                    ZButton(title: t("開始排盤", "Start", "Empezar", "Inizia")) {
                        withAnimation(.easeOut(duration: 0.2)) {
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
                        .font(.system(size: 13.5, weight: .bold))
                        .foregroundColor(on ? Z.paper : Z.dim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7.5)
                        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(on ? Z.ink : Z.panel))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(on ? Color.clear : Z.line, lineWidth: 1))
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

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button { onDone() } label: {
                        Text(t("略過", "Skip", "Saltar", "Salta"))
                            .font(.system(size: 13, weight: .semibold))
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
                        Text(t("正在排盤…", "Decoding…", "Calculando…", "Calcolo…"))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Z.dim)
                        HStack(spacing: 10) {
                            ForEach(0..<3, id: \.self) { i in
                                VStack(spacing: 4) {
                                    Text(parts[i].0)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(Z.dim)
                                    Text(verbatim: step > i ? parts[i].1 : "····")
                                        .font(Z.display(i == 0 ? 36 : 42))
                                        .foregroundColor(step > i ? Z.text : Z.line)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.5)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Z.panel2))
                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(step > i ? accent : Z.line, lineWidth: 1.3))
                            }
                        }
                        if step > 3 {
                            HStack {
                                SkewTag(text: t.lifeNumber, bg: accent)
                                Spacer()
                                Text(verbatim: "\(d.lifeNumber)")
                                    .font(Z.display(42))
                                    .foregroundColor(accent)
                            }
                            .transition(.opacity)
                        }
                    }
                    .zPanel()
                    .padding(.horizontal, 20)
                } else {
                    VStack(spacing: 8) {
                        Text(verbatim: "\(type)")
                            .font(Z.display(180))
                            .foregroundColor(accent)
                            .frame(height: 170)
                            .transition(.scale(scale: 1.8).combined(with: .opacity))

                        SkewTag(text: "\(t.lifeNumber) \(d.lifeNumber)  ·  \(Enneagram.label(type, lang: lang))", bg: Z.ink, size: 12)
                        Text(Enneagram.name(type, lang: lang))
                            .font(.system(size: lang == .zh ? 34 : 26, weight: .black))
                            .foregroundColor(Z.text)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.65)
                            .padding(.top, 4)
                        Text(Enneagram.tagline(type, lang: lang))
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Z.dim)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                }
                Spacer()
                if step >= 6 {
                    ZButton(title: t("進入", "Enter", "Entrar", "Entra"), color: accent) {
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
                withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) { step = i }
                Haptics.tap()
            }
            try? await Task.sleep(nanoseconds: 320_000_000)
            flash = 0.6
            withAnimation(.spring(response: 0.36, dampingFraction: 0.7)) { step = 5 }
            withAnimation(.easeOut(duration: 0.4)) { flash = 0 }
            Haptics.heavy()
            try? await Task.sleep(nanoseconds: 250_000_000)
            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) { step = 6 }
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
                    HStack(alignment: .center) {
                        ScreenHeader(title: t("修改出生資料", "Edit Profile", "Editar Datos", "Modifica Dati"))
                        CloseButton { dismiss() }
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        SectionHeader(title: t("稱呼", "Name", "Nombre", "Nome"), accent: Z.green)
                        ZTextField(placeholder: t("你的名字（可留空）", "Your name (optional)", "Tu nombre (opcional)", "Il tuo nome (facoltativo)"),
                                   text: $name)
                        SectionHeader(title: t("出生日期", "Date of birth", "Fecha de nacimiento", "Data di nascita"), accent: Z.yellow)
                        BirthWheel(date: $date, lang: state.lang)
                    }
                    .zPanel()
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
