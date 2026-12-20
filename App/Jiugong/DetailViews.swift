import SwiftUI
import JiugongCore

/// 單宮詳情容器（支援引動層層點擊深入）。
struct DetailSheet: View {
    let item: DetailItem

    var body: some View {
        NavigationStack {
            RowDetailView(row: item.row, displayPalace: item.displayPalace,
                          triggers: item.triggers, context: item.context, isRoot: true)
        }
    }
}

/// 單列完整判讀：只呈現宮位、好／正／壞、因 → 果、引動與各宮關鍵詞，絕不顯示三柱與算式。
struct RowDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let row: PalaceRow
    var displayPalace: Int? = nil
    var triggers: TriggerList? = nil
    var context: String = ""
    var isRoot = false

    private var palace: Int { displayPalace ?? row.palace }

    var body: some View {
        let t = state.t
        let lang = state.lang
        let r = row.reading
        let vc = r.verdict.color
        ZStack {
            ZBackground(accent: vc)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top, spacing: 8) {
                        if !context.isEmpty {
                            SkewTag(text: context, bg: Z.ink, size: 12)
                        }
                        Spacer()
                        CloseButton(icon: isRoot ? "xmark" : "chevron.left") { dismiss() }
                    }

                    // 頂部：同色系雙層大宮位數字、宮名、五行
                    HStack(alignment: .center, spacing: 12) {
                        ZStack {
                            Text(String(format: "%02d", palace))
                                .font(Z.display(106))
                                .foregroundColor(vc.opacity(0.18))
                                .offset(x: 5, y: 5)
                            Text(String(format: "%02d", palace))
                                .font(Z.display(106))
                                .foregroundColor(vc)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Palace.shortName(palace, lang: lang))
                                .font(Z.heavy(lang == .zh ? 30 : 24))
                                .foregroundColor(Z.text)
                                .skew()
                                .minimumScaleFactor(0.6)
                                .lineLimit(2)
                            HStack(spacing: 6) {
                                ElementTag(element: Element.of(palace: palace), lang: lang)
                                Text(t.palace(palace)).font(Z.mono(11.5)).foregroundColor(Z.dim)
                            }
                        }
                    }
                    .popIn()

                    HStack {
                        VerdictBadge(reading: r, lang: lang, scale: 1.45)
                        Spacer()
                        if lang != .zh {
                            Text(t.verdict(r.verdict).uppercased())
                                .font(Z.display(22))
                                .foregroundColor(vc)
                        }
                    }
                    .popIn(0.03)

                    CauseEffectFlow(row: row, palace: palace)
                        .popIn(0.06)

                    if let triggers = triggers, !triggers.items.isEmpty {
                        TriggerCard(triggers: triggers)
                            .popIn(0.08)
                    }

                    meaningCard("\(t.effectWord) — \(t.palaceNamed(r.result))",
                                t("事情呈現出來的樣子", "How it manifests", "Cómo se manifiesta", "Come si manifesta"),
                                r.result, vc)
                        .popIn(0.10)

                    meaningCard("\(t.causeWord) — \(t.palaceNamed(r.cause))",
                                t("事情背後的起因", "What lies behind it", "Qué hay detrás", "Che cosa c'è dietro"),
                                r.cause, Z.cyan)
                        .popIn(0.12)

                    meaningCard(t("宮位本身", "The Palace Itself", "El Palacio en Sí", "Il Palazzo in Sé") + " — " + t.palaceNamed(palace),
                                t("這件事發生的場域", "The arena it plays out in", "El terreno donde ocurre", "L'ambito in cui si svolge"),
                                palace, Z.ink)
                        .popIn(0.14)
                }
                .padding(16)
                .padding(.bottom, 30)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func meaningCard(_ title: String, _ sub: String, _ p: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title, badge: sub, accent: color)
            KeywordChips(words: Palace.keywords(p, lang: state.lang), color: color)
        }
        .zPanel(color)
    }
}

/// 因 → 果 視覺流向卡（phase: 3 保證左右各 5pt 對稱、4 條完整斜紋無右緣殘線）。
struct CauseEffectFlow: View {
    @EnvironmentObject var state: AppState
    let row: PalaceRow
    let palace: Int

    var body: some View {
        let t = state.t
        let vc = row.reading.verdict.color
        VStack(spacing: 12) {
            SectionHeader(title: t("因 → 果", "Cause → Effect", "Causa → Efecto", "Causa → Effetto"),
                          accent: vc)

            HStack(alignment: .center, spacing: 8) {
                node(row.reading.cause, t.causeWord, Z.cyan)
                VStack(spacing: 6) {
                    HazardStripes(a: vc, b: .clear, width: 8, phase: 3)
                        .frame(width: 80, height: 14)
                        .clipShape(Parallelogram(slant: 14))
                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 23, weight: .black))
                        .foregroundColor(vc)
                }
                .frame(width: 84)
                node(row.reading.result, t.effectWord, row.reading.verdict.badgeFill, textDark: row.reading.verdict != .bad)
            }
            .frame(maxWidth: .infinity)

            Text(t("發生在 \(t.palaceNamed(palace))", "Playing out in \(t.palaceNamed(palace))",
                   "Ocurre en \(t.palaceNamed(palace))", "Si svolge in \(t.palaceNamed(palace))"))
                .font(.system(size: 12.5, weight: .heavy))
                .foregroundColor(Z.text.opacity(0.8))
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Parallelogram(slant: 4).fill(Z.panel2))
        }
        .zPanel(vc)
    }

    private func node(_ p: Int, _ caption: String, _ color: Color, textDark: Bool = false) -> some View {
        VStack(spacing: 5) {
            Text(caption.uppercased())
                .font(.system(size: 10, weight: .black))
                .foregroundColor(textDark ? Z.ink : Z.paper)
                .padding(.horizontal, 9)
                .padding(.vertical, 2)
                .background(Parallelogram(slant: 4).fill(color))
            PalaceMark(palace: p, lang: state.lang, size: 56)
            Text(Palace.shortName(p, lang: state.lang))
                .font(.system(size: 12.5, weight: .heavy))
                .foregroundColor(Z.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: 110)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 引動本命卡片（可點擊繼續深入查看該宮）。
struct TriggerCard: View {
    @EnvironmentObject var state: AppState
    let triggers: TriggerList

    var body: some View {
        let t = state.t
        let title = t("引動本命", "Natal Palaces Triggered", "Palacios Natales Activados", "Palazzi Natali Attivati")
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 13, weight: .black))
                    .foregroundColor(Z.paper)
                    .frame(width: 26, height: 26)
                    .background(Parallelogram(slant: 4).fill(Z.orange))
                Text(title).font(Z.heavy(16)).foregroundColor(Z.text)
                Spacer()
                if let span = triggers.span {
                    Text(verbatim: span).font(Z.mono(11, .bold)).foregroundColor(Z.orange)
                }
            }
            ForEach(Array(triggers.items.enumerated()), id: \.offset) { _, item in
                NavigationLink {
                    RowDetailView(row: item.row, displayPalace: item.palace, context: title)
                } label: {
                    RowLine(row: item.row, lang: state.lang, palace: item.palace, accent: Z.orange)
                }
                .buttonStyle(PressStyle())
            }
        }
        .zPanel(Z.orange)
    }
}

// MARK: - 日運宮位完整含義預覽彈頁

struct PalaceInfoSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let item: PalacePreviewItem

    var body: some View {
        let t = state.t
        let lang = state.lang
        let p = item.palace
        ZStack {
            ZBackground(accent: item.accent)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        SkewTag(text: item.tag, bg: item.accent)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 12) {
                        ZStack {
                            Text(String(format: "%02d", p))
                                .font(Z.display(104))
                                .foregroundColor(item.accent.opacity(0.18))
                                .offset(x: 5, y: 5)
                            Text(String(format: "%02d", p))
                                .font(Z.display(104))
                                .foregroundColor(item.accent)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(Palace.shortName(p, lang: lang))
                                .font(Z.heavy(lang == .zh ? 30 : 24))
                                .foregroundColor(Z.text)
                                .skew()
                            Text(t.palace(p))
                                .font(Z.mono(12, .bold))
                                .foregroundColor(Z.dim)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("宮位完整含義", "All Keywords", "Todos los Significados", "Tutti i Significati"),
                                      accent: item.accent)
                        KeywordChips(words: Palace.keywords(p, lang: lang), color: item.accent)
                    }
                    .zPanel(item.accent)
                }
                .padding(16)
                .padding(.bottom, 30)
            }
        }
    }
}

// MARK: - 九型人格完整百科

struct EnneagramDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State var type: Int
    @Namespace private var typeNS

    var body: some View {
        let lang = state.lang
        let t = state.t
        let accent = Z.typeColor(type)
        ZStack {
            ZBackground(accent: accent)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        SkewTag(text: t("九型人格詳解", "Enneagram Profile", "Perfil del Eneagrama", "Profilo Enneagramma"), bg: Z.ink)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Text(verbatim: "\(type)")
                                .font(Z.display(146))
                                .foregroundColor(accent.opacity(0.14))
                                .offset(x: 5, y: 5)
                            Text(verbatim: "\(type)")
                                .font(Z.display(146))
                                .foregroundColor(Z.text)
                                .contentTransition(.numericText())
                        }
                        .frame(height: 138)

                        VStack(alignment: .leading, spacing: 6) {
                            HaloBadge(text: Enneagram.label(type, lang: lang), color: accent)
                            Text(Enneagram.name(type, lang: lang))
                                .font(.system(size: lang == .zh ? 27 : 21, weight: .black))
                                .tracking(-0.3)
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.6)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(Z.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .popIn()

                    // 1–9 型滑動切換軌道（Animate UI Animated Tabs）
                    HStack(spacing: 3) {
                        ForEach(1...Enneagram.count, id: \.self) { n in
                            let on = (n == type)
                            let pillShape = CutCornerShape.zzz(8)
                            Button {
                                guard !on else { return }
                                Haptics.tap()
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { type = n }
                            } label: {
                                Text(verbatim: "\(n)")
                                    .font(Z.display(20))
                                    .foregroundColor(on ? Z.text : Z.dim)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background {
                                        if on {
                                            pillShape
                                                .fill(Z.panel)
                                                .shadow(color: Color.black.opacity(0.07), radius: 5, y: 2)
                                                .overlay(pillShape.stroke(Z.ink.opacity(0.09), lineWidth: 0.85))
                                                .matchedGeometryEffect(id: "typePill", in: typeNS)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(3.5)
                    .background(CutCornerShape.zzz(11).fill(Z.bezel.opacity(0.88)))
                    .overlay(CutCornerShape.zzz(11).stroke(Z.ink.opacity(0.07), lineWidth: 1))

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("人格概述", "Overview", "Resumen", "Panoramica"), accent: accent)
                        Text(Enneagram.summary(type, lang: lang))
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Z.text.opacity(0.92))
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .zPanel(accent)

                    ForEach(0..<Enneagram.sectionCount, id: \.self) { i in
                        let color = sectionColor(i, accent)
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: Enneagram.sectionTitle(i, lang: lang), accent: color)
                            ForEach(Array(Enneagram.section(type, i, lang: lang).enumerated()), id: \.offset) { k, line in
                                HStack(alignment: .top, spacing: 10) {
                                    Text(String(format: "%02d", k + 1))
                                        .font(Z.display(18))
                                        .foregroundColor(color)
                                        .frame(width: 24, alignment: .leading)
                                    Text(line)
                                        .font(.system(size: 14.5, weight: .medium))
                                        .foregroundColor(Z.text.opacity(0.9))
                                        .lineSpacing(4.5)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .zPanel(color)
                    }
                }
                .padding(16)
                .padding(.bottom, 30)
            }
        }
    }

    private func sectionColor(_ i: Int, _ accent: Color) -> Color {
        let title = Enneagram.sectionTitle(i, lang: .zh)
        if title.contains("不健康") || title.contains("壓力") { return Z.pink }
        if title.contains("健康") || title.contains("提升") || title.contains("安定") { return Z.green }
        return accent
    }
}

/// 命盤／合盤頁上的九型人格 Bento 入口卡。
struct EnneagramCard: View {
    @EnvironmentObject var state: AppState
    let lifeNumber: Int
    var customTag: String? = nil
    @State private var showing = false

    var body: some View {
        let lang = state.lang
        let t = state.t
        let type = Enneagram.type(forLifeNumber: lifeNumber)
        let accent = Z.typeColor(type)
        let tagText = customTag ?? (t("九型人格", "Enneagram", "Eneagrama", "Enneagramma") + " · " + Enneagram.label(type, lang: lang))
        let tileShape = CutCornerShape.zzz(12)

        Button {
            Haptics.tap()
            showing = true
        } label: {
            HStack(spacing: 13) {
                ZStack {
                    LinearGradient(colors: [Color(hex: 0x1A1C24), Color(hex: 0x101116)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Text(verbatim: "\(type)")
                        .font(Z.display(52))
                        .foregroundColor(Z.paper)
                }
                .frame(width: 64, height: 76)
                .clipShape(tileShape)
                .overlay(
                    tileShape.stroke(
                        LinearGradient(colors: [Color.white.opacity(0.22), Color.white.opacity(0.04)],
                                       startPoint: .top, endPoint: .bottom),
                        lineWidth: 0.9
                    )
                )

                VStack(alignment: .leading, spacing: 4.5) {
                    HaloBadge(text: tagText, color: accent)
                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 20 : 17, weight: .black))
                        .tracking(-0.2)
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Z.dim)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(Z.dim)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Z.panel2))
            }
            .zPanel(accent, cut: 16, padding: 12)
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showing) {
            EnneagramDetailView(type: type)
                .environmentObject(state)
        }
    }
}
