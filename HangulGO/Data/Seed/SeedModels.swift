import Foundation

struct SeedPayload: Codable, Equatable, Sendable {
    let schemaVersion: String
    let domains: [DomainSeed]
    let cards: [VocabCardSeed]
    let specSentences: [SpecSentenceSeed]
    let soundShiftCards: [SoundShiftCardSeed]
    let hvptProfiles: [HvptProfileSeed]
    let minimalPairDrills: [MinimalPairDrillSeed]
    let dictationItems: [DictationItemSeed]
    let heatmapItems: [HeatmapItemSeed]
    let dailyTasks: [DailyTaskSeed]

    enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case domains
        case cards
        case specSentences = "spec_sentences"
        case soundShiftCards = "sound_shift_cards"
        case hvptProfiles = "hvpt_profiles"
        case minimalPairDrills = "minimal_pair_drills"
        case dictationItems = "dictation_items"
        case heatmapItems = "heatmap_items"
        case dailyTasks = "daily_tasks"
    }
}

struct DomainSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let tagKey: String
    let chipLabel: String
    let title: String

    enum CodingKeys: String, CodingKey {
        case id
        case tagKey = "tag_key"
        case chipLabel = "chip_label"
        case title
    }
}

struct VocabCardSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let domain: String
    let tagKey: String
    let hangul: String
    let spokenHangul: String
    let romanization: String
    let meaningId: String
    let batchimRule: String
    let batchimBreakdown: String
    let inDefaultDeck: Bool
    let fsrs: FsrsSeedState

    enum CodingKeys: String, CodingKey {
        case id
        case domain
        case tagKey = "tag_key"
        case hangul
        case spokenHangul = "spoken_hangul"
        case romanization
        case meaningId = "meaning_id"
        case batchimRule = "batchim_rule"
        case batchimBreakdown = "batchim_breakdown"
        case inDefaultDeck = "in_default_deck"
        case fsrs
    }
}

struct FsrsSeedState: Codable, Equatable, Sendable {
    let stability: Double
    let difficulty: Double
    let elapsedDays: Int
    let scheduledDays: Int
    let reps: Int
    let lapses: Int
    let state: String
    let dueTimestamp: Int64

    enum CodingKeys: String, CodingKey {
        case stability
        case difficulty
        case elapsedDays = "elapsed_days"
        case scheduledDays = "scheduled_days"
        case reps
        case lapses
        case state
        case dueTimestamp = "due_timestamp"
    }
}

struct SpecSentenceSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let endpoint: String
    let coveragePct: Int
    let clozeIdx: Int
    let clozeOptions: [String]
    let translationId: String
    let chunks: [SpecChunkSeed]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case endpoint
        case coveragePct = "coverage_pct"
        case clozeIdx = "cloze_idx"
        case clozeOptions = "cloze_options"
        case translationId = "translation_id"
        case chunks
    }
}

struct SpecChunkSeed: Codable, Equatable, Sendable {
    let ko: String
    let rom: String
    let role: String
    let roleLabel: String
    let particleRule: String
    let batchimNote: String
    let meaningId: String

    enum CodingKeys: String, CodingKey {
        case ko
        case rom
        case role
        case roleLabel = "role_label"
        case particleRule = "particle_rule"
        case batchimNote = "batchim_note"
        case meaningId = "meaning_id"
    }
}

struct SoundShiftCardSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let written: String
    let spoken: String
    let romWritten: String
    let romSpoken: String
    let rule: String
    let ruleType: String
    let meaningId: String
    let arrowDesc: String
    let quizChoices: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case written
        case spoken
        case romWritten = "rom_written"
        case romSpoken = "rom_spoken"
        case rule
        case ruleType = "rule_type"
        case meaningId = "meaning_id"
        case arrowDesc = "arrow_desc"
        case quizChoices = "quiz_choices"
    }
}

struct HvptProfileSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let label: String
    let shortLabel: String
    let pitch: Double
    let rate: Double

    enum CodingKeys: String, CodingKey {
        case id
        case label
        case shortLabel = "short_label"
        case pitch
        case rate
    }
}

struct MinimalPairDrillSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let category: String
    let audioWord: String
    let prompt: String
    let options: [MinimalPairOptionSeed]

    enum CodingKeys: String, CodingKey {
        case id
        case category
        case audioWord = "audio_word"
        case prompt
        case options
    }
}

struct MinimalPairOptionSeed: Codable, Equatable, Sendable {
    let hangul: String
    let rom: String
    let correct: Bool
    let articulation: String
}

struct DictationItemSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let domainBlock: String
    let targetWord: String
    let meaningId: String
    let hint: String
    let jamoPool: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case domainBlock = "domain_block"
        case targetWord = "target_word"
        case meaningId = "meaning_id"
        case hint
        case jamoPool = "jamo_pool"
    }
}

struct HeatmapItemSeed: Codable, Equatable, Sendable {
    let glyph: String
    let initialAccuracyPct: Int
    let category: String

    enum CodingKeys: String, CodingKey {
        case glyph
        case initialAccuracyPct = "initial_accuracy_pct"
        case category
    }
}

struct DailyTaskSeed: Codable, Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let rewardXp: Int
    let targetMode: Int
    let initialStatus: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case rewardXp = "reward_xp"
        case targetMode = "target_mode"
        case initialStatus = "initial_status"
    }
}
