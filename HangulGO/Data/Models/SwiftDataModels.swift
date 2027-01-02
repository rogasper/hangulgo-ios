import Foundation
import SwiftData

@Model
final class VocabCardEntity {
    @Attribute(.unique) var cardId: String
    var domain: String
    var tagKey: String
    var hangul: String
    var spokenHangul: String
    var romanization: String
    var meaningId: String
    var batchimRule: String
    var batchimBreakdown: String
    var inSRSDeck: Bool
    var sortOrder: Int

    // FSRS-6 persisted state
    var stability: Double
    var difficulty: Double
    var elapsedDays: Int
    var scheduledDays: Int
    var reps: Int
    var lapses: Int
    var stateRaw: String
    var dueTimestamp: Int64
    var lastReviewTimestamp: Int64

    init(
        cardId: String,
        domain: String,
        tagKey: String,
        hangul: String,
        spokenHangul: String,
        romanization: String,
        meaningId: String,
        batchimRule: String,
        batchimBreakdown: String,
        inSRSDeck: Bool,
        sortOrder: Int,
        stability: Double = 0.0,
        difficulty: Double = 5.0,
        elapsedDays: Int = 0,
        scheduledDays: Int = 0,
        reps: Int = 0,
        lapses: Int = 0,
        stateRaw: String = FSRSState.new.rawValue,
        dueTimestamp: Int64 = 0,
        lastReviewTimestamp: Int64 = 0
    ) {
        self.cardId = cardId
        self.domain = domain
        self.tagKey = tagKey
        self.hangul = hangul
        self.spokenHangul = spokenHangul
        self.romanization = romanization
        self.meaningId = meaningId
        self.batchimRule = batchimRule
        self.batchimBreakdown = batchimBreakdown
        self.inSRSDeck = inSRSDeck
        self.sortOrder = sortOrder
        self.stability = stability
        self.difficulty = difficulty
        self.elapsedDays = elapsedDays
        self.scheduledDays = scheduledDays
        self.reps = reps
        self.lapses = lapses
        self.stateRaw = stateRaw
        self.dueTimestamp = dueTimestamp
        self.lastReviewTimestamp = lastReviewTimestamp
    }

    var fsrsSnapshot: FSRSSnapshot {
        FSRSSnapshot(
            stability: stability,
            difficulty: difficulty,
            elapsedDays: elapsedDays,
            scheduledDays: scheduledDays,
            reps: reps,
            lapses: lapses,
            state: FSRSState(rawValue: stateRaw) ?? .new,
            dueTimestamp: dueTimestamp,
            lastReviewTimestamp: lastReviewTimestamp
        )
    }

    func apply(snapshot: FSRSSnapshot) {
        stability = snapshot.stability
        difficulty = snapshot.difficulty
        elapsedDays = snapshot.elapsedDays
        scheduledDays = snapshot.scheduledDays
        reps = snapshot.reps
        lapses = snapshot.lapses
        stateRaw = snapshot.state.rawValue
        dueTimestamp = snapshot.dueTimestamp
        lastReviewTimestamp = snapshot.lastReviewTimestamp
    }
}

@Model
final class MasteryMetricEntity {
    @Attribute(.unique) var glyph: String
    var category: String
    var accuracyPct: Int
    var attempts: Int
    var correctCount: Int
    var sortOrder: Int

    init(
        glyph: String,
        category: String,
        accuracyPct: Int,
        attempts: Int = 0,
        correctCount: Int = 0,
        sortOrder: Int
    ) {
        self.glyph = glyph
        self.category = category
        self.accuracyPct = accuracyPct
        self.attempts = attempts
        self.correctCount = correctCount > 0
            ? correctCount
            : (attempts > 0 ? Int((Double(attempts) * Double(accuracyPct) / 100.0).rounded()) : 0)
        self.sortOrder = sortOrder
    }
}

@Model
final class DailyTaskEntity {
    @Attribute(.unique) var taskId: String
    var title: String
    var subtitle: String
    var rewardXP: Int
    var targetMode: Int
    var statusRaw: String
    var sortOrder: Int

    init(
        taskId: String,
        title: String,
        subtitle: String,
        rewardXP: Int,
        targetMode: Int,
        statusRaw: String,
        sortOrder: Int
    ) {
        self.taskId = taskId
        self.title = title
        self.subtitle = subtitle
        self.rewardXP = rewardXP
        self.targetMode = targetMode
        self.statusRaw = statusRaw
        self.sortOrder = sortOrder
    }
}

@Model
final class WritingProgressEntity {
    @Attribute(.unique) var glyph: String
    var repCount: Int
    var rewarded: Bool

    init(
        glyph: String,
        repCount: Int = 0,
        rewarded: Bool = false
    ) {
        self.glyph = glyph
        self.repCount = repCount
        self.rewarded = rewarded
    }
}

@Model
final class UserProfileEntity {
    @Attribute(.unique) var profileKey: String
    var displayName: String = "Learner"
    var xp: Int
    var streakDays: Int
    var lastStudyTimestamp: Int64
    var freezeNewCards: Bool
    var manualNoRomanizationOverride: Bool?
    var reminderEnabled: Bool = false
    var reminderHour: Int = 19
    var reminderMinute: Int = 0

    init(
        profileKey: String = "default",
        displayName: String = "Learner",
        xp: Int = 0,
        streakDays: Int = 0,
        lastStudyTimestamp: Int64 = 0,
        freezeNewCards: Bool = false,
        manualNoRomanizationOverride: Bool? = nil,
        reminderEnabled: Bool = false,
        reminderHour: Int = 19,
        reminderMinute: Int = 0
    ) {
        self.profileKey = profileKey
        self.displayName = displayName
        self.xp = xp
        self.streakDays = streakDays
        self.lastStudyTimestamp = lastStudyTimestamp
        self.freezeNewCards = freezeNewCards
        self.manualNoRomanizationOverride = manualNoRomanizationOverride
        self.reminderEnabled = reminderEnabled
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }

    /// Automatic mastery threshold >= 85% unless manually overridden by the learner.
    func isNoRomanizationActive(averageMasteryPct: Int) -> Bool {
        if let override = manualNoRomanizationOverride {
            return override
        }
        return averageMasteryPct >= 85
    }
}

enum HangulGOSchema {
    static let models: [any PersistentModel.Type] = [
        VocabCardEntity.self,
        MasteryMetricEntity.self,
        DailyTaskEntity.self,
        WritingProgressEntity.self,
        UserProfileEntity.self
    ]
}
