import SwiftUI
import JiugongCore

/// 單宮詳情容器。
struct DetailSheet: View {
    let item: DetailItem

    var body: some View {
        NavigationStack {
            RowDetailView(row: item.row, displayPalace: item.displayPalace,
                          triggers: item.triggers, context: item.context, isRoot: true)
        }
    }
}

/// 單列完整判讀（簡潔清晰，只呈現宮位、好／正／壞、因 → 果、引動與各宮含義）。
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
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 8) {
                        if !context.isEmpty {
                            SkewTag(text: context, bg: Z.ink, size: 11.5)
                        }
                        Spacer()
                        CloseButton(icon: isRoot ? "xmark" : "chevron.left") { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        Text(String(format: "%02d", palace))
                            .font(Z.display(88))
                            .foregroundColor(vc)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Palace.shortName(palace, lang: lang))
                                .font(.system(size: lang == .zh ? 28 : 22, weight: .black))
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.65)
                                .lineLimit(2)
                            HStack(spacing: 6) {
                                ElementTag(element: Element.of(palace: palace), lang: lang)
                                Text(t.palace(palace)).font(.system(size: 12, weight: .semibold)).foregroundColor(Z.dim)
                            }
                        }
                        Spacer(minLength: 4)
                        VerdictBadge(reading: r, lang: lang, scale: 1.15)
                    }
                    .padding(.vertical, 4)
                    .popIn()

                    CauseEffectFlow(row: row, palace: palace)
                        .popIn(0.03)

                    if let triggers = triggers, !triggers.items.isEmpty {
                        TriggerCard(triggers: triggers)
                            .popIn(0.05)
                    }

                    meaningCard("\(t.effectWord) — \(t.palaceNamed(r.result))",
                                t("事情呈現出來的樣子", "How it manifests", "Cómo se manifiesta", "Come si manifesta"),
                                r.result, vc)
                        .popIn(0.07)

                    meaningCard("\(t.causeWord) — \(t.palaceNamed(r.cause))",
                                t("事情背後的起因", "What lies behind it", "Qué hay detrás", "Che cosa c'è dietro"),
                                r.cause, Z.cyan)
                        .popIn(0.09)

                    meaningCard(t("宮位本身", "The Palace Itself", "El Palacio en Sí", "Il Palazzo in Sé") + " — " + t.palaceNamed(palace),
                                t("這件事發生的場域", "The arena it plays out in", "El terreno donde ocurre", "L'ambito in cui si svolge"),
                                palace, Z.ink)
                        .popIn(0.11)
                }
                .padding(18)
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
        .zPanel()
    }
}

/// 因 → 果 視覺流向卡。
struct CauseEffectFlow: View {
    @EnvironmentObject var state: AppState
    let row: PalaceRow
    let palace: Int

    var body: some View {
        let t = state.t
        let vc = row.reading.verdict.color
        VStack(spacing: 12) {
            SectionHeader(title: t("因 → 果", "Cause → Effect", "Causa → Efecto", "Causa → Effetto"),
                          badge: t("發生在 \(t.palaceNamed(palace))", "In \(t.palaceNamed(palace))",
                                   "En \(t.palaceNamed(palace))", "In \(t.palaceNamed(palace))"),
                          accent: vc)

            HStack(alignment: .center, spacing: 8) {
                node(row.reading.cause, t.causeWord, Z.cyan)
                VStack(spacing: 5) {
                    HazardStripes(a: vc, b: .clear, width: 8, phase: 3)
                        .frame(width: 80, height: 14)
                        .clipShape(Parallelogram(slant: 14))
                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(vc)
                }
                .frame(width: 84)
                node(row.reading.result, t.effectWord, row.reading.verdict.badgeFill, textDark: row.reading.verdict != .bad)
            }
            .frame(maxWidth: .infinity)
        }
        .zPanel()
    }

    private func node(_ p: Int, _ caption: String, _ color: Color, textDark: Bool = false) -> some View {
        VStack(spacing: 5) {
            Text(caption.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(textDark ? Z.ink : Z.paper)
                .padding(.horizontal, 9)
                .padding(.vertical, 2)
                .background(Capsule().fill(color))
            PalaceMark(palace: p, lang: state.lang, size: 52)
            Text(Palace.shortName(p, lang: state.lang))
                .font(.system(size: 12.5, weight: .bold))
                .foregroundColor(Z.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: 110)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 引動本命卡片。
struct TriggerCard: View {
    @EnvironmentObject var state: AppState
    let triggers: TriggerList

    var body: some View {
        let t = state.t
        let title = t("引動本命", "Natal Palaces Triggered", "Palacios Natales Activados", "Palazzi Natali Attivati")
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title, badge: triggers.span, accent: Z.orange)
            ForEach(Array(triggers.items.enumerated()), id: \.offset) { _, item in
                NavigationLink {
                    RowDetailView(row: item.row, displayPalace: item.palace, context: title)
                } label: {
                    RowLine(row: item.row, lang: state.lang, palace: item.palace)
                }
                .buttonStyle(PressStyle())
            }
        }
        .zPanel()
    }
}

// MARK: - 日運宮位完整含義彈頁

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
                    HStack(alignment: .center) {
                        SkewTag(text: item.tag, bg: item.accent)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        Text(String(format: "%02d", p))
                            .font(Z.display(84))
                            .foregroundColor(item.accent)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Palace.shortName(p, lang: lang))
                                .font(.system(size: lang == .zh ? 28 : 22, weight: .black))
                                .foregroundColor(Z.text)
                            HStack(spacing: 6) {
                                ElementTag(element: Element.of(palace: p), lang: lang)
                                Text(t.palace(p)).font(.system(size: 12, weight: .semibold)).foregroundColor(Z.dim)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("宮位含義", "Keywords", "Significados", "Significati"),
                                      accent: item.accent)
                        KeywordChips(words: Palace.keywords(p, lang: lang), color: item.accent)
                    }
                    .zPanel()
                }
                .padding(18)
                .padding(.bottom, 30)
            }
        }
    }
}

// MARK: - 九型人格詳解

struct EnneagramDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State var type: Int

    var body: some View {
        let lang = state.lang
        let t = state.t
        let accent = Z.typeColor(type)
        ZStack {
            ZBackground(accent: accent)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center) {
                        SkewTag(text: t("九型人格", "Enneagram", "Eneagrama", "Enneagramma"), bg: Z.ink)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        Text(verbatim: "\(type)")
                            .font(Z.display(116))
                            .foregroundColor(accent)
                            .frame(height: 108)

                        VStack(alignment: .leading, spacing: 5) {
                            SkewTag(text: Enneagram.label(type, lang: lang), bg: accent)
                            Text(Enneagram.name(type, lang: lang))
                                .font(.system(size: lang == .zh ? 26 : 20, weight: .black))
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.65)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundColor(Z.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .popIn()

                    HStack(spacing: 5) {
                        ForEach(1...Enneagram.count, id: \.self) { n in
                            let col = Z.typeColor(n)
                            let dark = (col == Z.yellow || col == Z.yellowFill || col == Z.lime)
                            Button {
                                Haptics.tap()
                                withAnimation(.easeInOut(duration: 0.18)) { type = n }
                            } label: {
                                Text(verbatim: "\(n)")
                                    .font(Z.display(20))
                                    .foregroundColor(n == type ? (dark ? Z.ink : Z.paper) : col)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(n == type ? col : Z.panel))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(n == type ? Color.clear : Z.line, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("人格概述", "Overview", "Resumen", "Panoramica"), accent: accent)
                        Text(Enneagram.summary(type, lang: lang))
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(Z.text.opacity(0.92))
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .zPanel()

                    ForEach(0..<Enneagram.sectionCount, id: \.self) { i in
                        let color = sectionColor(i, accent)
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: Enneagram.sectionTitle(i, lang: lang), accent: color)
                            ForEach(Array(Enneagram.section(type, i, lang: lang).enumerated()), id: \.offset) { k, line in
                                HStack(alignment: .top, spacing: 10) {
                                    Text(String(format: "%02d", k + 1))
                                        .font(Z.display(17))
                                        .foregroundColor(color)
                                        .frame(width: 22, alignment: .leading)
                                    Text(line)
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(Z.text.opacity(0.9))
                                        .lineSpacing(4.5)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .zPanel()
                    }
                }
                .id(type)
                .padding(18)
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

/// 命盤頁九型人格入口卡。
struct EnneagramCard: View {
    @EnvironmentObject var state: AppState
    let lifeNumber: Int
    @State private var showing = false

    var body: some View {
        let lang = state.lang
        let t = state.t
        let type = Enneagram.type(forLifeNumber: lifeNumber)
        let accent = Z.typeColor(type)
        Button {
            Haptics.tap()
            showing = true
        } label: {
            HStack(spacing: 14) {
                Text(verbatim: "\(type)")
                    .font(Z.display(64))
                    .foregroundColor(accent)
                    .frame(width: 52, height: 64)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(accent.opacity(0.10)))

                VStack(alignment: .leading, spacing: 4) {
                    Text(t("九型人格", "Enneagram", "Eneagrama", "Enneagramma") + " · " + Enneagram.label(type, lang: lang))
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(Z.dim)
                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 20 : 17, weight: .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Z.dim)
            }
            .zPanel(padding: 14)
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showing) {
            EnneagramDetailView(type: type)
                .environmentObject(state)
        }
    }
}
