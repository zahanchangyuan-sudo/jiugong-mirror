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
        let numTile = RoundedRectangle(cornerRadius: 20, style: .continuous)

        ZStack {
            ZBackground(accent: vc)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center, spacing: 8) {
                        if !context.isEmpty {
                            HaloBadge(text: context, color: Z.ink, size: 11.5)
                        }
                        Spacer()
                        CloseButton(icon: isRoot ? "xmark" : "chevron.left") { dismiss() }
                    }

                    // 頂部：雕塑感圓體宮位數字＋宮名＋五行＋判定膠囊
                    HStack(alignment: .center, spacing: 14) {
                        Text(String(format: "%02d", palace))
                            .font(Z.display(40))
                            .foregroundColor(vc)
                            .frame(width: 72, height: 72)
                            .background(numTile.fill(r.verdict.softFill))
                            .overlay(numTile.stroke(vc.opacity(0.22), lineWidth: 0.9))

                        VStack(alignment: .leading, spacing: 6) {
                            Text(Palace.shortName(palace, lang: lang))
                                .font(.system(size: lang == .zh ? 26 : 22, weight: .bold))
                                .tracking(-0.4)
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.6)
                                .lineLimit(2)
                            HStack(spacing: 7) {
                                ElementTag(element: Element.of(palace: palace), lang: lang)
                                Text(t.palace(palace))
                                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                                    .foregroundColor(Z.dim)
                            }
                        }
                    }
                    .popIn()

                    HStack {
                        VerdictBadge(reading: r, lang: lang, scale: 1.2)
                        Spacer()
                        if lang != .zh {
                            Text(t.verdict(r.verdict).uppercased())
                                .font(.system(size: 13, weight: .bold))
                                .tracking(0.8)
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
                .padding(18)
                .padding(.bottom, 30)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func meaningCard(_ title: String, _ sub: String, _ p: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            SectionHeader(title: title, badge: sub)
            KeywordChips(words: Palace.keywords(p, lang: state.lang), color: color)
        }
        .zPanel(cut: 22, padding: 16)
    }
}

/// 因 → 果 柔光流向卡（Aceternity Tracing Flow 風格，去除黃黑警戒線）。
struct CauseEffectFlow: View {
    @EnvironmentObject var state: AppState
    let row: PalaceRow
    let palace: Int

    var body: some View {
        let t = state.t
        let vc = row.reading.verdict.color
        VStack(spacing: 14) {
            SectionHeader(title: t("因 → 果", "Cause → Effect", "Causa → Efecto", "Causa → Effetto"))

            HStack(alignment: .center, spacing: 8) {
                node(row.reading.cause, t.causeWord, Z.cyan)

                // 柔光流向導引線
                VStack(spacing: 6) {
                    ZStack {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Z.cyan.opacity(0.25), vc.opacity(0.85)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 68, height: 3.5)

                        Image(systemName: "arrow.right")
                            .font(.system(size: 11.5, weight: .bold))
                            .foregroundColor(Z.paper)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(vc))
                            .shadow(color: vc.opacity(0.28), radius: 6, y: 2)
                    }
                }
                .frame(width: 72)

                node(row.reading.result, t.effectWord, vc)
            }
            .frame(maxWidth: .infinity)

            Text(t("發生在 \(t.palaceNamed(palace))", "Playing out in \(t.palaceNamed(palace))",
                   "Ocurre en \(t.palaceNamed(palace))", "Si svolge in \(t.palaceNamed(palace))"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Z.dim)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(Z.panel2))
        }
        .zPanel(cut: 22, padding: 16)
    }

    private func node(_ p: Int, _ caption: String, _ color: Color) -> some View {
        VStack(spacing: 7) {
            HaloBadge(text: caption.uppercased(), color: color, size: 10)
            PalaceMark(palace: p, lang: state.lang, size: 54)
            Text(Palace.shortName(p, lang: state.lang))
                .font(.system(size: 12.5, weight: .semibold))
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
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 8) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(Z.orange)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Z.orange.opacity(0.12)))
                Text(title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Z.text)
                Spacer()
                if let span = triggers.span {
                    Text(verbatim: span)
                        .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                        .foregroundColor(Z.orange)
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
        .zPanel(cut: 22, padding: 15)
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
        let tileShape = RoundedRectangle(cornerRadius: 20, style: .continuous)

        ZStack {
            ZBackground(accent: item.accent)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        HaloBadge(text: item.tag, color: item.accent, size: 11.5)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 14) {
                        Text(String(format: "%02d", p))
                            .font(Z.display(40))
                            .foregroundColor(item.accent)
                            .frame(width: 72, height: 72)
                            .background(tileShape.fill(item.accent.opacity(0.11)))
                            .overlay(tileShape.stroke(item.accent.opacity(0.22), lineWidth: 0.9))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(Palace.shortName(p, lang: lang))
                                .font(.system(size: lang == .zh ? 26 : 22, weight: .bold))
                                .tracking(-0.4)
                                .foregroundColor(Z.text)
                            Text(t.palace(p))
                                .font(.system(size: 12.5, weight: .medium).monospacedDigit())
                                .foregroundColor(Z.dim)
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        SectionHeader(title: t("宮位完整含義", "All Keywords", "Todos los Significados", "Tutti i Significati"))
                        KeywordChips(words: Palace.keywords(p, lang: lang), color: item.accent)
                    }
                    .zPanel(cut: 22, padding: 16)
                }
                .padding(18)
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
        let numTile = RoundedRectangle(cornerRadius: 22, style: .continuous)

        ZStack {
            ZBackground(accent: accent)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .center) {
                        HaloBadge(text: t("九型人格詳解", "Enneagram Profile", "Perfil del Eneagrama", "Profilo Enneagramma"), color: Z.ink, size: 11.5)
                        Spacer()
                        CloseButton { dismiss() }
                    }

                    HStack(alignment: .center, spacing: 16) {
                        Text(verbatim: "\(type)")
                            .font(Z.display(52))
                            .foregroundColor(accent)
                            .contentTransition(.numericText())
                            .frame(width: 82, height: 82)
                            .background(
                                numTile.fill(
                                    LinearGradient(
                                        colors: [accent.opacity(0.14), accent.opacity(0.05)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            )
                            .overlay(numTile.stroke(accent.opacity(0.22), lineWidth: 0.9))

                        VStack(alignment: .leading, spacing: 5) {
                            HaloBadge(text: Enneagram.label(type, lang: lang), color: accent)
                            Text(Enneagram.name(type, lang: lang))
                                .font(.system(size: lang == .zh ? 25 : 20, weight: .bold))
                                .tracking(-0.3)
                                .foregroundColor(Z.text)
                                .minimumScaleFactor(0.6)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(Enneagram.tagline(type, lang: lang))
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Z.dim)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .popIn()

                    // 1–9 型滑動切換軌道（Animate UI Animated Tabs）
                    HStack(spacing: 2) {
                        ForEach(1...Enneagram.count, id: \.self) { n in
                            let on = (n == type)
                            let pillShape = RoundedRectangle(cornerRadius: 10, style: .continuous)
                            Button {
                                guard !on else { return }
                                Haptics.tap()
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { type = n }
                            } label: {
                                Text(verbatim: "\(n)")
                                    .font(Z.display(16))
                                    .foregroundColor(on ? Z.text : Z.dim)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 36)
                                    .background {
                                        if on {
                                            pillShape
                                                .fill(Z.panel)
                                                .shadow(color: Color.black.opacity(0.075), radius: 5, y: 2)
                                                .matchedGeometryEffect(id: "typePill", in: typeNS)
                                        }
                                    }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(3.5)
                    .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Z.track))
                    .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(Color.black.opacity(0.045), lineWidth: 0.8))

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(title: t("人格概述", "Overview", "Resumen", "Panoramica"))
                        Text(Enneagram.summary(type, lang: lang))
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundColor(Z.text.opacity(0.90))
                            .lineSpacing(5.5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .zPanel(cut: 22, padding: 16)

                    ForEach(0..<Enneagram.sectionCount, id: \.self) { i in
                        let color = sectionColor(i, accent)
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: Enneagram.sectionTitle(i, lang: lang))
                            ForEach(Array(Enneagram.section(type, i, lang: lang).enumerated()), id: \.offset) { k, line in
                                HStack(alignment: .top, spacing: 10) {
                                    Text(String(format: "%02d", k + 1))
                                        .font(Z.display(14))
                                        .foregroundColor(color)
                                        .frame(width: 24, alignment: .leading)
                                        .padding(.top, 2)
                                    Text(line)
                                        .font(.system(size: 14, weight: .regular))
                                        .foregroundColor(Z.text.opacity(0.88))
                                        .lineSpacing(4.5)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                        .zPanel(cut: 22, padding: 16)
                    }
                }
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

/// 命盤／合盤頁上的清透九型人格入口卡（柔光方磚、無厚重黑塊）。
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
        let tileShape = RoundedRectangle(cornerRadius: 17, style: .continuous)

        Button {
            Haptics.tap()
            showing = true
        } label: {
            HStack(spacing: 14) {
                Text(verbatim: "\(type)")
                    .font(Z.display(36))
                    .foregroundColor(accent)
                    .frame(width: 62, height: 66)
                    .background(
                        tileShape.fill(
                            LinearGradient(
                                colors: [accent.opacity(0.14), accent.opacity(0.05)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    )
                    .overlay(tileShape.stroke(accent.opacity(0.20), lineWidth: 0.9))

                VStack(alignment: .leading, spacing: 4) {
                    HaloBadge(text: tagText, color: accent, size: 10.5)
                    Text(Enneagram.name(type, lang: lang))
                        .font(.system(size: lang == .zh ? 19 : 16.5, weight: .bold))
                        .tracking(-0.2)
                        .foregroundColor(Z.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(Enneagram.tagline(type, lang: lang))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Z.dim)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(Z.dim2)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Z.panel2))
            }
            .zPanel(cut: 22, padding: 14)
        }
        .buttonStyle(PressStyle())
        .sheet(isPresented: $showing) {
            EnneagramDetailView(type: type)
                .environmentObject(state)
        }
    }
}
