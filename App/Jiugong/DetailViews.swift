import SwiftUI
import JiugongCore

/// 單宮詳情容器（支援引動逐層深入）。
struct DetailSheet: View {
    let item: DetailItem

    var body: some View {
        NavigationStack {
            RowDetailView(row: item.row, displayPalace: item.displayPalace,
                          triggers: item.triggers, context: item.context, isRoot: true)
        }
    }
}

/// 單列完整判讀：雙圈宮位圓章、印章吉凶、因 ──▸ 果 飛宮圖、引動本命與三宮詞庫。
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
                VStack(alignment: .leading, spacing: 15) {
                    HStack(alignment: .center, spacing: 8) {
                        if !context.isEmpty {
                            SealTag(text: context, color: Z.ink, size: 11.5)
                        }
                        Spacer()
                        CloseButton(icon: isRoot ? "xmark" : "chevron.left") { dismiss() }
                    }

                    // 頂部：雙圈宮位圓章 ＋ 宮名五行 ＋ 判讀印章
                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(vc.opacity(0.09))
                                .frame(width: 72, height: 72)
                            Circle()
                                .stroke(vc.opacity(0.45), lineWidth: 1.3)
                                .frame(width: 72, height: 72)
                            Circle()
                                .stroke(vc.opacity(0.18), lineWidth: 0.9)
                                .frame(width: 62, height: 62)
                            Text(String(format: "%02d", palace))
                                .font(Z.numeral(32, .bold))
                                .foregroundColor(vc)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            Text(Palace.shortName(palace, lang: lang))
                                .font(Z.serif(lang == .zh ? 26 : 21, .bold))
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.7)
                                .lineLimit(2)
                            HStack(spacing: 6) {
                                ElementTag(element: Element.of(palace: palace), lang: lang)
                                Text(t.palace(palace))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(Z.dim)
                            }
                        }

                        Spacer(minLength: 4)

                        VerdictBadge(reading: r, lang: lang, scale: 1.05)
                    }
                    .zPanel(padding: 15)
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
                                r.cause, Z.celadon)
                        .popIn(0.09)

                    meaningCard(t("宮位本身", "The Palace Itself", "El Palacio en Sí", "Il Palazzo in Sé") + " — " + t.palaceNamed(palace),
                                t("這件事發生的場域", "The arena it plays out in", "El terreno donde ocurre", "L'ambito in cui si svolge"),
                                palace, Z.ochre)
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

/// 飛宮流向圖：因宮 ──〔落於本宮〕──▸ 果宮。
struct CauseEffectFlow: View {
    @EnvironmentObject var state: AppState
    let row: PalaceRow
    let palace: Int

    var body: some View {
        let t = state.t
        let vc = row.reading.verdict.color
        VStack(spacing: 13) {
            SectionHeader(title: t("因 → 果", "Cause → Effect", "Causa → Efecto", "Causa → Effetto"),
                          accent: vc)

            HStack(alignment: .center, spacing: 6) {
                node(row.reading.cause, t.causeWord, Z.celadon)

                VStack(spacing: 6) {
                    Text(t("落於 \(t.palace(palace))", "in \(t.palace(palace))", "en \(t.palace(palace))", "in \(t.palace(palace))"))
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundColor(Z.dim)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    HStack(spacing: 0) {
                        Circle().fill(Z.celadon).frame(width: 5, height: 5)
                        Rectangle()
                            .fill(LinearGradient(colors: [Z.celadon, vc], startPoint: .leading, endPoint: .trailing))
                            .frame(height: 1.6)
                        Image(systemName: "arrowtriangle.right.fill")
                            .font(.system(size: 9))
                            .foregroundColor(vc)
                            .offset(x: -1)
                    }
                    .frame(width: 82)

                    Text(Palace.shortName(palace, lang: state.lang))
                        .font(Z.serif(12, .bold))
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                }
                .frame(width: 90)

                node(row.reading.result, "\(t.effectWord)·\(row.reading.verdict.glyph(state.lang))", vc)
            }
            .frame(maxWidth: .infinity)
        }
        .zPanel()
    }

    private func node(_ p: Int, _ caption: String, _ color: Color) -> some View {
        VStack(spacing: 6) {
            SealTag(text: caption, color: color, filled: false, size: 10)
            PalaceMark(palace: p, lang: state.lang, size: 52)
            Text(Palace.shortName(p, lang: state.lang))
                .font(Z.serif(13.5, .bold))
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
            SectionHeader(title: title, badge: triggers.span, accent: Z.vermilion)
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
                        SealTag(text: item.tag, color: item.accent)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(item.accent.opacity(0.09))
                                .frame(width: 70, height: 70)
                            Circle()
                                .stroke(item.accent.opacity(0.45), lineWidth: 1.3)
                                .frame(width: 70, height: 70)
                            Text(String(format: "%02d", p))
                                .font(Z.numeral(30, .bold))
                                .foregroundColor(item.accent)
                        }
                        VStack(alignment: .leading, spacing: 5) {
                            Text(Palace.shortName(p, lang: lang))
                                .font(Z.serif(lang == .zh ? 26 : 21, .bold))
                                .foregroundColor(Z.text)
                            HStack(spacing: 6) {
                                ElementTag(element: Element.of(palace: p), lang: lang)
                                Text(t.palace(p)).font(.system(size: 12, weight: .medium)).foregroundColor(Z.dim)
                            }
                        }
                    }
                    .zPanel(padding: 15)

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("宮位完整含義", "All Keywords", "Todos los Significados", "Tutti i Significati"),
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
                        SealTag(text: t("九型人格詳解", "Enneagram Profile", "Perfil del Eneagrama", "Profilo Enneagramma"), color: accent)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 15) {
                        ZStack {
                            Circle()
                                .fill(accent.opacity(0.09))
                                .frame(width: 78, height: 78)
                            Circle()
                                .stroke(accent.opacity(0.45), lineWidth: 1.3)
                                .frame(width: 78, height: 78)
                            Circle()
                                .stroke(accent.opacity(0.18), lineWidth: 0.9)
                                .frame(width: 68, height: 68)
                            Text(verbatim: "\(type)")
                                .font(Z.numeral(40, .bold))
                                .foregroundColor(accent)
                        }

                        VStack(alignment: .leading, spacing: 5) {
                            SealTag(text: Enneagram.label(type, lang: lang), color: accent, filled: false, size: 10.5)
                            Text(Enneagram.name(type, lang: lang))
                                .font(Z.serif(lang == .zh ? 25 : 20, .bold))
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.7)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 12.5, weight: .medium))
                                .foregroundColor(Z.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .zPanel(padding: 15)
                    .popIn()

                    // 九型切換圓章列
                    HStack(spacing: 5) {
                        ForEach(1...Enneagram.count, id: \.self) { n in
                            let col = Z.typeColor(n)
                            Button {
                                Haptics.tap()
                                withAnimation(.easeInOut(duration: 0.18)) { type = n }
                            } label: {
                                Text(verbatim: "\(n)")
                                    .font(Z.numeral(17, .bold))
                                    .foregroundColor(n == type ? Z.paper : col)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background(Circle().fill(n == type ? col : Z.panel))
                                    .overlay(Circle().stroke(n == type ? Color.clear : Z.line, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("人格概述", "Overview", "Resumen", "Panoramica"), accent: accent)
                        Text(Enneagram.summary(type, lang: lang))
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(Z.text.opacity(0.90))
                            .lineSpacing(5.5)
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
                                        .font(Z.numeral(14, .bold))
                                        .foregroundColor(color)
                                        .frame(width: 22, alignment: .leading)
                                        .padding(.top, 2)
                                    Text(line)
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(Z.text.opacity(0.88))
                                        .lineSpacing(5)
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
        if title.contains("不健康") || title.contains("壓力") { return Z.crimson }
        if title.contains("健康") || title.contains("提升") || title.contains("安定") { return Z.jade }
        return accent
    }
}

/// 命盤與合盤頁上的九型人格入口卡。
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
        Button {
            Haptics.tap()
            showing = true
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.09))
                        .frame(width: 58, height: 58)
                    Circle()
                        .stroke(accent.opacity(0.42), lineWidth: 1.2)
                        .frame(width: 58, height: 58)
                    Text(verbatim: "\(type)")
                        .font(Z.numeral(28, .bold))
                        .foregroundColor(accent)
                }

                VStack(alignment: .leading, spacing: 4) {
                    SealTag(text: tagText, color: accent, filled: false, size: 10.5)
                    Text(Enneagram.name(type, lang: lang))
                        .font(Z.serif(lang == .zh ? 19 : 16.5, .bold))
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
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(Z.dim.opacity(0.7))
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
