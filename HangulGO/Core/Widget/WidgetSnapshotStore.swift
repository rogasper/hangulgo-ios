import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

struct HangulGOWidgetSnapshot: Codable, Equatable, Sendable {
    let hangul: String
    let spokenHangul: String
    let romanization: String
    let meaningId: String
    let batchimBreakdown: String
    let tagKey: String
    let dueCount: Int
    let streakDays: Int
    let averageMasteryPct: Int
    let noRomanizationActive: Bool
    let freezeNewCards: Bool
    let updatedAt: Date
}

enum WidgetDeepLink: Equatable, Sendable {
    case fsrsReview
    case study(mode: Int)
    
    static let scheme = "hangulgo"
    static let fsrsReviewURL = URL(string: "hangulgo://fsrs-review")!
    static let studyURL = URL(string: "hangulgo://study")!
    
    static func parse(_ url: URL) -> WidgetDeepLink? {
        guard url.scheme?.lowercased() == scheme else { return nil }
        let host = url.host?.lowercased() ?? ""
        switch host {
        case "fsrs-review":
            return .fsrsReview
        case "study":
            return .study(mode: 1)
        default:
            return nil
        }
    }
}

enum WidgetSnapshotStore: Sendable {
    static let appGroupId = "group.com.rogas.hangulgo.app"
    static let storageKey = "hangulgo_widget_snapshot_v1"
    static let widgetKind = "HangulGOWidget"
    
    private static let fallbackTerms: [(hangul: String, spoken: String, rom: String, meaning: String, breakdown: String, tag: String)] = [
            ("송금", "송금", "song-geum", "Transfer dana / remitansi", "송 (ㅇ=-ng) + 금 (ㅁ=-m)", "송금"),
            ("환율", "화뉼", "hwan-yul", "Kurs / Nilai tukar valas", "환 (ㄴ=-n) + 율 (ㄹ=-l)", "환율"),
            ("정산", "정산", "jeong-san", "Settlement & rekonsiliasi", "정 (ㅇ=-ng) + 산 (ㄴ=-n)", "정산"),
            ("잔액", "자낵", "ja-naek", "Saldo akun tersedia", "잔 (ㄴ) + 액 (ㄱ) · Liaison [자낵]", "정산"),
            ("확인", "화긴", "hwa-gin", "Konfirmasi / verifikasi", "확 (ㄱ) + 인 (ㅇ) · Liaison [화긴]", "송금"),
            ("연동", "연동", "yeon-dong", "Integrasi API / sistem", "연 (ㄴ=-n) + 동 (ㅇ=-ng)", "연동")
        ]
    
    static func save(_ snapshot: HangulGOWidgetSnapshot, defaults: UserDefaults? = nil) {
            let store = defaults ?? UserDefaults(suiteName: appGroupId) ?? .standard
            guard let data = try? JSONEncoder().encode(snapshot) else { return }
            store.set(data, forKey: storageKey)
            #if canImport(WidgetKit)
            if defaults == nil {
                WidgetCenter.shared.reloadTimelines(ofKind: widgetKind)
            }
            #endif
    }
    
    static func load(defaults: UserDefaults? = nil, referenceDate: Date = Date()) -> HangulGOWidgetSnapshot {
            let store = defaults ?? UserDefaults(suiteName: appGroupId) ?? .standard
            if let data = store.data(forKey: storageKey),
               let decoded = try? JSONDecoder().decode(HangulGOWidgetSnapshot.self, from: data) {
                return decoded
            }
            return fallbackSnapshot(for: referenceDate)
    }
    
    static func fallbackSnapshot(for date: Date = Date()) -> HangulGOWidgetSnapshot {
            let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
            let item = fallbackTerms[(dayOfYear - 1) % fallbackTerms.count]
            return HangulGOWidgetSnapshot(
                hangul: item.hangul,
                spokenHangul: item.spoken,
                romanization: item.rom,
                meaningId: item.meaning,
                batchimBreakdown: item.breakdown,
                tagKey: item.tag,
                dueCount: 12,
                streakDays: 14,
                averageMasteryPct: 85,
                noRomanizationActive: false,
                freezeNewCards: false,
                updatedAt: date
            )
    }
    
}
