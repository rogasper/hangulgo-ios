import SwiftUI
import WidgetKit

private enum WidgetPalette {
    static let volt500 = Color(red: 217 / 255, green: 249 / 255, blue: 61 / 255)
    static let volt400 = Color(red: 226 / 255, green: 255 / 255, blue: 84 / 255)
    static let onyx800 = Color(red: 28 / 255, green: 29 / 255, blue: 33 / 255)
    static let onyx700 = Color(red: 39 / 255, green: 41 / 255, blue: 47 / 255)
    static let paper50 = Color.white
    static let slate300 = Color(red: 203 / 255, green: 213 / 255, blue: 225 / 255)
    static let popViolet = Color(red: 155 / 255, green: 123 / 255, blue: 255 / 255)
    static let popCoral = Color(red: 255 / 255, green: 107 / 255, blue: 74 / 255)
    static let popSky = Color(red: 56 / 255, green: 189 / 255, blue: 248 / 255)
}

struct HangulGOWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: HangulGOWidgetSnapshot
}

struct HangulGOWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> HangulGOWidgetEntry {
        HangulGOWidgetEntry(date: Date(), snapshot: WidgetSnapshotStore.fallbackSnapshot())
    }
    
    func getSnapshot(in context: Context, completion: @escaping (HangulGOWidgetEntry) -> Void) {
        let entry = HangulGOWidgetEntry(
            date: Date(),
            snapshot: WidgetSnapshotStore.load(referenceDate: Date())
        )
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<HangulGOWidgetEntry>) -> Void) {
        let now = Date()
        let entry = HangulGOWidgetEntry(
            date: now,
            snapshot: WidgetSnapshotStore.load(referenceDate: now)
        )
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 4, to: now) ?? now.addingTimeInterval(14_400)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct HangulGOWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: HangulGOWidgetEntry
    
    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
                .widgetURL(WidgetDeepLink.fsrsReviewURL)
                .containerBackground(for: .widget) {
                    WidgetPalette.onyx800
                }
        case .accessoryRectangular:
            lockScreenRectangularView
                .widgetURL(WidgetDeepLink.fsrsReviewURL)
                .containerBackground(for: .widget) {
                    Color.clear
                }
        default:
            smallView
                .widgetURL(WidgetDeepLink.fsrsReviewURL)
                .containerBackground(for: .widget) {
                    WidgetPalette.onyx800
                }
        }
    }
    
    // MARK: - Home Screen Small
    
    private var smallView: some View {
        let s = entry.snapshot
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("한글GO!")
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(WidgetPalette.onyx800)
                Spacer()
                Text("\(s.dueCount) due")
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .foregroundStyle(WidgetPalette.volt400)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(WidgetPalette.onyx800)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(WidgetPalette.volt500)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(s.hangul)
                        .font(.system(size: 30, weight: .black))
                        .foregroundStyle(WidgetPalette.paper50)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    
                    if s.spokenHangul != s.hangul {
                        Text("[\(s.spokenHangul)]")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(WidgetPalette.volt400)
                    }
                }
                
                Text(s.meaningId)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(WidgetPalette.slate300)
                    .lineLimit(2)
                
                Spacer(minLength: 2)
                
                HStack(spacing: 5) {
                    Text("\(s.streakDays)d")
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .foregroundStyle(WidgetPalette.onyx800)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(s.freezeNewCards ? WidgetPalette.popSky : WidgetPalette.volt500)
                        .clipShape(Capsule())
                    
                    Text("\(s.averageMasteryPct)%")
                        .font(.system(size: 9, weight: .heavy, design: .monospaced))
                        .foregroundStyle(WidgetPalette.paper50)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(WidgetPalette.onyx700)
                        .clipShape(Capsule())
                }
            }
            .padding(12)
        }
        .background(WidgetPalette.onyx800)
    }
    
    
    // MARK: - Home Screen Medium
    
    private var mediumView: some View {
        let s = entry.snapshot
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("#\(s.tagKey)")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(WidgetPalette.volt400)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(WidgetPalette.onyx800)
                    .clipShape(Capsule())
                
                Spacer(minLength: 0)
                
                Text(s.hangul)
                    .font(.system(size: 36, weight: .black))
                    .foregroundStyle(WidgetPalette.onyx800)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                
                if s.spokenHangul != s.hangul {
                    Text("[\(s.spokenHangul)]")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(WidgetPalette.onyx800.opacity(0.85))
                } else if !s.noRomanizationActive {
                    Text(s.romanization)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(WidgetPalette.onyx800.opacity(0.75))
                }
            }
            .frame(width: 118, alignment: .leading)
            .padding(12)
            .background(WidgetPalette.volt500)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(WidgetPalette.onyx700, lineWidth: 1.5)
            )
            
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Text("FSRS-6")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(WidgetPalette.volt400)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(WidgetPalette.volt500.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    
                    if s.freezeNewCards {
                        Text("FROZEN")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundStyle(WidgetPalette.onyx800)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(WidgetPalette.popSky)
                            .clipShape(Capsule())
                    }
                    
                    Spacer()
                    
                    Text("\(s.dueCount) due")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(WidgetPalette.paper50)
                }
                
                Text(s.meaningId)
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(WidgetPalette.paper50)
                    .lineLimit(2)
                
                Text(s.batchimBreakdown)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(WidgetPalette.slate300)
                    .lineLimit(2)
                
                Spacer(minLength: 0)
                
                HStack(spacing: 6) {
                    Text("Streak \(s.streakDays)d")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(WidgetPalette.onyx800)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(WidgetPalette.volt500)
                        .clipShape(Capsule())
                    
                    Text("Mastery \(s.averageMasteryPct)%")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(WidgetPalette.paper50)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(WidgetPalette.popViolet.opacity(0.9))
                        .clipShape(Capsule())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(WidgetPalette.onyx800)
    }
    
    // MARK: - Lock Screen Rectangular
    
    private var lockScreenRectangularView: some View {
        let s = entry.snapshot
        return VStack(alignment: .leading, spacing: 2) {
            Text("한글GO! · \(s.dueCount) due")
                .font(.system(size: 10, weight: .heavy, design: .monospaced))
                .foregroundStyle(.secondary)
            
            Text("\(s.hangul) — \(s.meaningId)")
                .font(.system(size: 13, weight: .bold))
                .lineLimit(1)
            
            if s.spokenHangul != s.hangul {
                Text("[\(s.spokenHangul)] · \(s.streakDays)d streak")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            } else {
                Text("\(s.romanization) · \(s.streakDays)d streak")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct HangulGOWidget: Widget {
    let kind: String = WidgetSnapshotStore.widgetKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: HangulGOWidgetProvider()) { entry in
            HangulGOWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("한글GO! FSRS-6")
        .description("Pantau antrean ulasan FSRS-6, streak, dan istilah FinTech Korea harian.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
        .contentMarginsDisabled()
    }
}
