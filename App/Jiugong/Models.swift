import SwiftUI
import UIKit
import JiugongCore

/// 已儲存的個人出生資料。
struct Profile: Identifiable, Equatable, Hashable, Codable {
    var id: UUID
    var name: String
    var birth: BirthDate

    init(id: UUID = UUID(), name: String, birth: BirthDate) {
        self.id = id
        self.name = name
        self.birth = birth
    }

    init(name: String, date: Date) {
        self.init(name: name, birth: BirthDate(date, calendar: Calendar(identifier: .gregorian)))
    }

    func displayName(_ lang: Lang) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        return T(lang)("命主", "Seeker", "Consultante", "Consultante")
    }

    var destiny: Destiny {
        Destiny(birth: birth, anchor: .fixed2017)
    }

    var date: Date {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: birth.year, month: birth.month, day: birth.day)) ?? Date()
    }

    var dotDate: String {
        String(format: "%04d.%02d.%02d", birth.year, birth.month, birth.day)
    }
}

/// 全域狀態：本人與語言，只存於本機 UserDefaults。
@MainActor
final class AppState: ObservableObject {

    private enum Key {
        static let owner = "jg.owner"
        static let lang = "jg.lang"
    }

    @Published var owner: Profile? {
        didSet { save(owner, to: Key.owner) }
    }

    @Published var lang: Lang = .zh {
        didSet { UserDefaults.standard.set(lang.rawValue, forKey: Key.lang) }
    }

    var t: T { T(lang) }

    init() {
        let d = UserDefaults.standard
        if let saved = load(Profile.self, from: Key.owner) {
            owner = saved
        } else {
            // 無縫相容 v1 舊版儲存的生日
            let oldY = d.integer(forKey: "birth.y")
            if oldY > 0 {
                let migrated = Profile(name: "", birth: BirthDate(year: oldY, month: max(1, d.integer(forKey: "birth.m")), day: max(1, d.integer(forKey: "birth.d"))))
                owner = migrated
                save(migrated, to: Key.owner)
            }
        }

        if let raw = d.string(forKey: Key.lang), let l = Lang(rawValue: raw), Lang.available.contains(l) {
            lang = l
        } else {
            lang = Lang.detect()
        }
    }

    func reset() {
        let d = UserDefaults.standard
        d.removeObject(forKey: "birth.y")
        d.removeObject(forKey: "birth.m")
        d.removeObject(forKey: "birth.d")
        owner = nil
    }

    private func save<V: Encodable>(_ value: V?, to key: String) {
        let d = UserDefaults.standard
        guard let value = value, let data = try? JSONEncoder().encode(value) else {
            d.removeObject(forKey: key)
            return
        }
        d.set(data, forKey: key)
    }

    private func load<V: Decodable>(_ type: V.Type, from key: String) -> V? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(V.self, from: data)
    }
}

/// 詳情頁裡「引動本命」清單。
struct TriggerList {
    var span: String? = nil
    let items: [TriggerItem]

    /// 流年引動本命宮位。
    static func yearNatal(_ y: Int, in destiny: Destiny) -> TriggerList {
        TriggerList(span: "\(y)", items: destiny.triggeredNatalRows(forYear: y).map { TriggerItem(palace: $0.palace, row: $0) })
    }

    /// 大運引動本命宮位。
    static func luck(_ p: LuckPeriod, in destiny: Destiny) -> TriggerList {
        TriggerList(span: p.span, items: destiny.triggeredNatalRows(for: p).map { TriggerItem(palace: $0.palace, row: $0) })
    }

    /// 本命盤某一宮引動本命盤宮位。
    static func natal(_ row: PalaceRow, in destiny: Destiny) -> TriggerList {
        TriggerList(items: destiny.triggeredNatalRows(byNatal: row).map { TriggerItem(palace: $0.palace, row: $0) })
    }
}

struct TriggerItem {
    let palace: Int
    let row: PalaceRow
}

/// 要打開的單宮詳情。
struct DetailItem: Identifiable {
    let id = UUID()
    let row: PalaceRow
    var displayPalace: Int? = nil
    var triggers: TriggerList? = nil
    var context: String = ""
}

/// 日運（白天／晚上）點開單純查看該宮完整含義用。
struct PalacePreviewItem: Identifiable {
    let id = UUID()
    let palace: Int
    let tag: String
    let accent: Color
}

enum Haptics {
    static func tap() { UIImpactFeedbackGenerator(style: .rigid).impactOccurred() }
    static func heavy() { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

func dismissKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
