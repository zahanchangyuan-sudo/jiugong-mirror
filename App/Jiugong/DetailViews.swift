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
            ZBackground(accent: Z.lime)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center, spacing: 8) {
                        if !context.isEmpty {
                            SkewTag(text: context, bg: Z.ink, fg: Z.paper, size: 12)
                        }
                        Spacer()
                        CloseButton(icon: isRoot ? "xmark" : "chevron.left") { dismiss() }
                    }

                    // 頂部 P5 怪盜宮位大銘牌（純白雙框卡片，確保高對比可讀）
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .center, spacing: 14) {
                            ZStack {
                                Text(String(format: "%02d", palace))
                                    .font(Z.display(84))
                                    .foregroundColor(Z.ink.opacity(0.14))
                                    .offset(x: 4, y: 4)
                                Text(String(format: "%02d", palace))
                                    .font(Z.display(84))
                                    .foregroundColor(vc)
                            }
                            .frame(minWidth: 74)

                            VStack(alignment: .leading, spacing: 6) {
                                Text(Palace.shortName(palace, lang: lang))
                                    .font(.system(size: lang == .zh ? 28 : 22, weight: .black))
                                    .foregroundColor(Z.text)
                                    .skew(-0.08)
                                    .minimumScaleFactor(0.6)
                                    .lineLimit(2)
                                HStack(spacing: 7) {
                                    ElementTag(element: Element.of(palace: palace), lang: lang)
                                    Text(t.palace(palace))
                                        .font(Z.mono(11.5))
                                        .foregroundColor(Z.dim)
                                }
                            }
                            Spacer(minLength: 0)
                        }

                        Rectangle().fill(Z.ink).frame(height: 1.8)

                        HStack {
                            VerdictBadge(reading: r, lang: lang, scale: 1.32)
                            Spacer()
                            if lang != .zh {
                                Text(t.verdict(r.verdict).uppercased())
                                    .font(Z.display(22))
                                    .foregroundColor(vc)
                            }
                        }
                    }
                    .zPanel(padding: 15)
                    .popIn()

                    CauseEffectFlow(row: row, palace: palace)
                        .popIn(0.05)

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
        VStack(alignment: .leading, spacing: 11) {
            SectionHeader(title: title, badge: sub, accent: color)
            KeywordChips(words: Palace.keywords(p, lang: state.lang), color: color)
        }
        .zPanel(padding: 15)
    }
}

/// P5 動感「因 → 果」漫畫衝擊流向卡
struct CauseEffectFlow: View {
    @EnvironmentObject var state: AppState
    let row: PalaceRow
    let palace: Int

    var body: some View {
        let t = state.t
        let vc = row.reading.verdict.color
        VStack(spacing: 14) {
            SectionHeader(title: t("因 → 果", "Cause → Effect", "Causa → Efecto", "Causa → Effetto"),
                          accent: vc)

            HStack(alignment: .center, spacing: 6) {
                node(row.reading.cause, t.causeWord, Z.ink)

                // P5 銳利三連漫畫衝擊箭頭
                VStack(spacing: 4) {
                    HStack(spacing: -2) {
                        ForEach(0..<3, id: \.self) { i in
                            Image(systemName: "chevron.right")
                                .font(.system(size: 18, weight: .black))
                                .foregroundColor(i == 2 ? vc : (i == 1 ? Z.ink : Z.ink.opacity(0.38)))
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(P5Slant(slant: 6).fill(Z.panel2))
                    .overlay(P5Slant(slant: 6).stroke(Z.ink, lineWidth: 1.6))
                }
                .frame(width: 72)

                node(row.reading.result, t.effectWord, row.reading.verdict.badgeFill, textDark: row.reading.verdict == .neutral)
            }
            .frame(maxWidth: .infinity)

            Text(t("發生在 \(t.palaceNamed(palace))", "Playing out in \(t.palaceNamed(palace))",
                   "Ocurre en \(t.palaceNamed(palace))", "Si svolge in \(t.palaceNamed(palace))"))
                .font(.system(size: 12.5, weight: .black))
                .foregroundColor(Z.paper)
                .padding(.horizontal, 14)
                .padding(.vertical, 5.5)
                .background(P5Slant(slant: 5).fill(Z.ink))
        }
        .zPanel(padding: 15)
    }

    private func node(_ p: Int, _ caption: String, _ color: Color, textDark: Bool = false) -> some View {
        VStack(spacing: 6) {
            Text(caption.uppercased())
                .font(.system(size: 10.5, weight: .black))
                .foregroundColor(textDark ? Z.ink : Z.paper)
                .padding(.horizontal, 10)
                .padding(.vertical, 2.5)
                .background(P5Slant(slant: 4).fill(color))
                .overlay(P5Slant(slant: 4).stroke(Z.ink, lineWidth: 1.3))
            PalaceMark(palace: p, lang: state.lang, size: 54)
            Text(Palace.shortName(p, lang: state.lang))
                .font(.system(size: 12.5, weight: .black))
                .foregroundColor(Z.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: 110)
        }
        .frame(maxWidth: .infinity)
    }
}

/// 引動本命卡片（P5 總攻擊 AMBUSH 風格，可點擊深入查看該宮）。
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
                    .foregroundColor(Z.ink)
                    .frame(width: 26, height: 26)
                    .background(P5Slant(slant: 4).fill(Z.yellowFill))
                    .overlay(P5Slant(slant: 4).stroke(Z.ink, lineWidth: 1.4))
                Text(title)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(Z.text)
                Spacer()
                if let span = triggers.span {
                    Text(verbatim: span)
                        .font(Z.mono(11, .bold))
                        .foregroundColor(Z.limeText)
                }
            }
            ForEach(Array(triggers.items.enumerated()), id: \.offset) { _, item in
                NavigationLink {
                    RowDetailView(row: item.row, displayPalace: item.palace, context: title)
                } label: {
                    RowLine(row: item.row, lang: state.lang, palace: item.palace, accent: Z.lime)
                }
                .buttonStyle(PressStyle())
            }
        }
        .zPanel(padding: 14)
    }
}

// MARK: - 日運宮位完整含義預覽彈頁（不含宮位五行）

struct PalaceInfoSheet: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    let item: PalacePreviewItem

    var body: some View {
        let t = state.t
        let lang = state.lang
        let p = item.palace

        ZStack {
            ZBackground(accent: Z.lime)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        SkewTag(text: item.tag, bg: Z.ink, fg: Z.paper, size: 12)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Text(String(format: "%02d", p))
                                .font(Z.display(84))
                                .foregroundColor(Z.lime)
                                .offset(x: 4, y: 4)
                            Text(String(format: "%02d", p))
                                .font(Z.display(84))
                                .foregroundColor(Z.ink)
                        }
                        .frame(minWidth: 74)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(Palace.shortName(p, lang: lang))
                                .font(.system(size: lang == .zh ? 28 : 22, weight: .black))
                                .foregroundColor(Z.text)
                                .skew(-0.08)
                            Text(t.palace(p))
                                .font(Z.mono(12, .bold))
                                .foregroundColor(Z.dim)
                        }
                        Spacer(minLength: 0)
                    }
                    .zPanel(padding: 15)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("宮位完整含義", "All Keywords", "Todos los Significados", "Tutti i Significati"),
                                      accent: Z.lime)
                        KeywordChips(words: Palace.keywords(p, lang: lang), color: Z.lime)
                    }
                    .zPanel(padding: 15)
                }
                .padding(16)
                .padding(.bottom, 30)
            }
        }
    }
}

// MARK: - 九型人格完整百科（協作者檔案風格）

struct EnneagramDetailView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    @State var type: Int
    @Namespace private var typeNS

    var body: some View {
        let lang = state.lang
        let t = state.t

        ZStack {
            ZBackground(accent: Z.lime)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center) {
                        SkewTag(text: t("九型人格詳解", "Enneagram Profile", "Perfil del Eneagrama", "Profilo Enneagramma"), bg: Z.ink, fg: Z.paper, size: 12)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    // 頂部協作者銘牌
                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            P5Slant(slant: 22)
                                .fill(Z.lime.opacity(0.16))
                                .frame(width: 56, height: 112)
                                .rotationEffect(.degrees(12))
                            Text(verbatim: "\(type)")
                                .font(Z.display(74))
                                .foregroundColor(Z.lime)
                                .offset(x: 3, y: 3)
                            Text(verbatim: "\(type)")
                                .font(Z.display(74))
                                .foregroundColor(Z.paper)
                                .contentTransition(.numericText())
                        }
                        .frame(width: 82, height: 92)
                        .background(P5Quad.alt.fill(Z.ink))
                        .clipShape(P5Quad.alt)
                        .overlay(P5Quad.alt.stroke(Z.ink, lineWidth: 2))

                        VStack(alignment: .leading, spacing: 5) {
                            SkewTag(text: Enneagram.label(type, lang: lang), bg: Z.lime, fg: Z.ink, size: 11)
                            Text(Enneagram.name(type, lang: lang))
                                .font(.system(size: lang == .zh ? 25 : 20, weight: .black))
                                .foregroundColor(Z.text)
                                .skew(-0.08)
                                .minimumScaleFactor(0.6)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(Z.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .zPanel(padding: 14)
                    .popIn()

                    // 1–9 型曜墨螢光黃綠滑動軌道
                    HStack(spacing: 2.5) {
                        ForEach(1...Enneagram.count, id: \.self) { n in
                            let on = (n == type)
                            Button {
                                guard !on else { return }
                                Haptics.tap()
                                withAnimation(.spring(response: 0.26, dampingFraction: 0.80)) { type = n }
                            } label: {
                                Text(verbatim: "\(n)")
                                    .font(Z.display(22))
                                    .foregroundColor(on ? Z.ink : Z.paper.opacity(0.68))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background {
                                        if on {
                                            P5Slant(slant: 5)
                                                .fill(Z.lime)
                                                .overlay(P5Slant(slant: 5).stroke(Z.paper, lineWidth: 1.5))
                                                .matchedGeometryEffect(id: "typePill", in: typeNS)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(4)
                    .background {
                        ZStack {
                            P5Quad.banner.fill(Z.ink).offset(x: 3, y: 3)
                            P5Quad.banner.stroke(Z.paper, style: StrokeStyle(lineWidth: 4.5, lineJoin: .miter))
                            P5Quad.banner.fill(Z.ink)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("人格概述", "Overview", "Resumen", "Panoramica"), accent: Z.lime)
                        Text(Enneagram.summary(type, lang: lang))
                            .font(.system(size: 14.5, weight: .semibold))
                            .foregroundColor(Z.text.opacity(0.92))
                            .lineSpacing(5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .zPanel(padding: 15)

                    ForEach(0..<Enneagram.sectionCount, id: \.self) { i in
                        let color = sectionColor(i)
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: Enneagram.sectionTitle(i, lang: lang), accent: color)
                            ForEach(Array(Enneagram.section(type, i, lang: lang).enumerated()), id: \.offset) { k, line in
                                HStack(alignment: .top, spacing: 10) {
                                    Text(String(format: "%02d", k + 1))
                                        .font(Z.display(19))
                                        .foregroundColor(color)
                                        .frame(width: 24, alignment: .leading)
                                    Text(line)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(Z.text.opacity(0.9))
                                        .lineSpacing(4.5)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .zPanel(padding: 15)
                    }
                }
                .padding(16)
                .padding(.bottom, 30)
            }
        }
    }

    private func sectionColor(_ i: Int) -> Color {
        let title = Enneagram.sectionTitle(i, lang: .zh)
        if title.contains("不健康") || title.contains("壓力") { return Z.pink }
        if title.contains("健康") || title.contains("提升") || title.contains("安定") { return Z.green }
        return Z.ink
    }
}

/// 命盤／合盤頁上的協作者阿爾卡納入口卡。
struct EnneagramCard: View {
    @EnvironmentObject var state: AppState
    let lifeNumber: Int
    var customTag: String? = nil
    @State private var showing = false

    var body: some View {
        let lang = state.lang
        let t = state.t
        let type = Enneagram.type(forLifeNumber: lifeNumber)
        let tagText = customTag ?? (t("九型人格", "Enneagram", "Eneagrama", "Enneagramma") + " · " + Enneagram.label(type, lang: lang))

        Button {
            Haptics.tap()
            showing = true
        } label: {
            HStack(spacing: 13) {
                ZStack {
                    P5Slant(slant: 18)
                        .fill(Z.lime.opacity(0.16))
                        .frame(width: 44, height: 92)
                        .rotationEffect(.degrees(12))
                    Text(verbatim: "\(type)")
                        .font(Z.display(56))
                        .foregroundColor(Z.lime)
                        .offset(x: 2.5, y: 2.5)
                    Text(verbatim: "\(type)")
                        .font(Z.display(56))
                        .foregroundColor(Z.paper)
                }
                .frame(width: 64, height: 74)
                .background(P5Quad.alt.fill(Z.ink))
                .clipShape(P5Quad.alt)
                .overlay(P5Quad.alt.stroke(Z.ink, lineWidth: 2))

                VStack(alignment: .leading, spacing: 4.5) {
                    SkewTag(text: tagText, bg: Z.lime, fg: Z.ink, size: 10.5)
                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 21 : 17.5, weight: .black))
                        .foregroundColor(Z.text)
                        .skew(-0.08)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Z.dim)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(Z.paper)
                    .frame(width: 26, height: 26)
                    .background(P5Slant(slant: 4).fill(Z.ink))
            }
            .zPanel(padding: 13)
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showing) {
            EnneagramDetailView(type: type)
                .environmentObject(state)
        }
    }
}
