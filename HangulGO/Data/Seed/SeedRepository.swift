import Foundation
import SwiftData

enum SeedRepositoryError: Error, LocalizedError {
    case seedFileNotFound(String)

    var errorDescription: String? {
        switch self {
        case .seedFileNotFound(let name):
            return "Seed file '\(name).json' was not found in bundle."
        }
    }
}

struct SeedRepository: Sendable {
    static func loadPayload(
        from bundle: Bundle = .main,
        resourceName: String = "fintech_korean_seed"
    ) throws -> SeedPayload {
        guard let url = bundle.url(forResource: resourceName, withExtension: "json") else {
            throw SeedRepositoryError.seedFileNotFound(resourceName)
        }
        let data = try Data(contentsOf: url)
        return try parsePayload(from: data)
    }

    static func parsePayload(from data: Data) throws -> SeedPayload {
        try JSONDecoder().decode(SeedPayload.self, from: data)
    }

    @MainActor
    @discardableResult
    static func seedIfNeeded(
        into context: ModelContext,
        bundle: Bundle = .main
    ) throws -> SeedPayload {
        let payload = try loadPayload(from: bundle)

        let existingCardIds = Set(try context.fetch(FetchDescriptor<VocabCardEntity>()).map(\.cardId))
        for (index, card) in payload.cards.enumerated() where !existingCardIds.contains(card.id) {
            let entity = VocabCardEntity(
                cardId: card.id,
                domain: card.domain,
                tagKey: card.tagKey,
                hangul: card.hangul,
                spokenHangul: card.spokenHangul,
                romanization: card.romanization,
                meaningId: card.meaningId,
                batchimRule: card.batchimRule,
                batchimBreakdown: card.batchimBreakdown,
                inSRSDeck: card.inDefaultDeck,
                sortOrder: index,
                stability: card.fsrs.stability,
                difficulty: card.fsrs.difficulty,
                elapsedDays: card.fsrs.elapsedDays,
                scheduledDays: card.fsrs.scheduledDays,
                reps: card.fsrs.reps,
                lapses: card.fsrs.lapses,
                stateRaw: card.fsrs.state,
                dueTimestamp: card.fsrs.dueTimestamp,
                lastReviewTimestamp: 0
            )
            context.insert(entity)
        }

        let existingGlyphs = Set(try context.fetch(FetchDescriptor<MasteryMetricEntity>()).map(\.glyph))
        for (index, metric) in payload.heatmapItems.enumerated() where !existingGlyphs.contains(metric.glyph) {
            let entity = MasteryMetricEntity(
                glyph: metric.glyph,
                category: metric.category,
                accuracyPct: metric.initialAccuracyPct,
                sortOrder: index
            )
            context.insert(entity)
        }

        let existingTaskIds = Set(try context.fetch(FetchDescriptor<DailyTaskEntity>()).map(\.taskId))
        for (index, task) in payload.dailyTasks.enumerated() where !existingTaskIds.contains(task.id) {
            let entity = DailyTaskEntity(
                taskId: task.id,
                title: task.title,
                subtitle: task.subtitle,
                rewardXP: task.rewardXp,
                targetMode: task.targetMode,
                statusRaw: task.initialStatus,
                sortOrder: index
            )
            context.insert(entity)
        }

        let existingProfiles = try context.fetch(FetchDescriptor<UserProfileEntity>())
        if existingProfiles.isEmpty {
            context.insert(UserProfileEntity())
        }

        if context.hasChanges {
            try context.save()
        }

        return payload
    }
}
