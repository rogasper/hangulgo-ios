import Foundation

enum ReviewRating: Int, CaseIterable, Sendable {
    case again = 1
    case hard = 2
    case good = 3
    case easy = 4
}

enum FSRSState: String, Codable, Sendable {
    case new = "NEW"
    case learning = "LEARNING"
    case review = "REVIEW"
    case relearning = "RELEARNING"
}

struct FSRSSnapshot: Equatable, Sendable {
    var stability: Double
    var difficulty: Double
    var elapsedDays: Int
    var scheduledDays: Int
    var reps: Int
    var lapses: Int
    var state: FSRSState
    var dueTimestamp: Int64
    var lastReviewTimestamp: Int64

    static let initial = FSRSSnapshot(
        stability: 0.0,
        difficulty: 5.0,
        elapsedDays: 0,
        scheduledDays: 0,
        reps: 0,
        lapses: 0,
        state: .new,
        dueTimestamp: 0,
        lastReviewTimestamp: 0
    )
}

struct FSRSQueueItem: Identifiable, Equatable, Sendable {
    let id: String
    let snapshot: FSRSSnapshot
}

/// Offline-first FSRS-6 spaced repetition scheduler with anti-backlog freeze support.
struct FSRS6Scheduler: Sendable {
    static let defaultWeights: [Double] = [
        0.212, 1.2931, 2.3065, 8.2956, 6.4133, 0.8334, 3.0194,
        0.001, 1.8722, 0.1666, 0.796, 1.4835, 0.0614, 0.2629,
        1.6483, 0.6014, 1.8729, 0.5425, 0.0912, 0.0658, 0.1542
    ]

    let weights: [Double]
    let desiredRetention: Double
    let maximumIntervalDays: Int

    init(
        weights: [Double] = FSRS6Scheduler.defaultWeights,
        desiredRetention: Double = 0.9,
        maximumIntervalDays: Int = 36500
    ) {
        self.weights = weights.count == 21 ? weights : FSRS6Scheduler.defaultWeights
        self.desiredRetention = min(max(desiredRetention, 0.7), 0.99)
        self.maximumIntervalDays = max(1, maximumIntervalDays)
    }

    func retrievability(stability: Double, elapsedDays: Double) -> Double {
        guard stability > 0 else { return 0.0 }
        let elapsed = max(0.0, elapsedDays)
        let decay = max(0.01, weights[20])
        let factor = pow(0.9, -1.0 / decay) - 1.0
        return pow(1.0 + factor * (elapsed / stability), -decay)
    }

    func nextIntervalDays(stability: Double) -> Int {
        let decay = max(0.01, weights[20])
        let factor = pow(0.9, -1.0 / decay) - 1.0
        let rawInterval = (max(0.1, stability) / factor) * (pow(desiredRetention, -1.0 / decay) - 1.0)
        return min(maximumIntervalDays, max(1, Int(rawInterval.rounded())))
    }

    func review(snapshot: FSRSSnapshot, rating: ReviewRating, now: Date = Date()) -> FSRSSnapshot {
        let nowUnix = Int64(now.timeIntervalSince1970)
        let elapsedDays: Int
        if snapshot.lastReviewTimestamp > 0 {
            elapsedDays = max(0, Int((nowUnix - snapshot.lastReviewTimestamp) / 86_400))
        } else {
            elapsedDays = 0
        }

        let newStability: Double
        let newDifficulty: Double
        let nextState: FSRSState
        var newLapses = snapshot.lapses
        let newReps = snapshot.reps + 1

        if snapshot.state == .new || snapshot.reps == 0 {
            newStability = max(0.1, initStability(rating: rating))
            newDifficulty = clampDifficulty(initDifficulty(rating: rating))
            switch rating {
            case .again:
                nextState = .learning
                newLapses += 1
            case .hard:
                nextState = .learning
            case .good, .easy:
                nextState = .review
            }
        } else {
            newDifficulty = nextDifficulty(current: snapshot.difficulty, rating: rating)
            if elapsedDays < 1 {
                newStability = max(0.1, shortTermStability(stability: snapshot.stability, rating: rating))
            } else {
                let r = retrievability(stability: snapshot.stability, elapsedDays: Double(elapsedDays))
                if rating == .again {
                    newStability = max(0.1, forgetStability(difficulty: newDifficulty, stability: snapshot.stability, retrievability: r))
                } else {
                    newStability = max(0.1, recallStability(difficulty: newDifficulty, stability: snapshot.stability, retrievability: r, rating: rating))
                }
            }

            if rating == .again {
                nextState = .relearning
                newLapses += 1
            } else {
                nextState = .review
            }
        }

        let scheduledDays: Int
        let dueTimestamp: Int64
        if rating == .again && (nextState == .learning || nextState == .relearning) {
            scheduledDays = 0
            dueTimestamp = nowUnix + 600
        } else {
            scheduledDays = nextIntervalDays(stability: newStability)
            dueTimestamp = nowUnix + Int64(scheduledDays) * 86_400
        }

        return FSRSSnapshot(
            stability: newStability,
            difficulty: newDifficulty,
            elapsedDays: elapsedDays,
            scheduledDays: scheduledDays,
            reps: newReps,
            lapses: newLapses,
            state: nextState,
            dueTimestamp: dueTimestamp,
            lastReviewTimestamp: nowUnix
        )
    }

    /// Orders due reviews by highest forgetting risk (lowest retrievability) first.
    /// When `freezeNewCards` is enabled, `.new` cards are excluded from the queue.
    func buildDueQueue(
        items: [FSRSQueueItem],
        freezeNewCards: Bool,
        now: Date = Date()
    ) -> [FSRSQueueItem] {
        let nowUnix = Int64(now.timeIntervalSince1970)

        let eligible = items.filter { item in
            if freezeNewCards && item.snapshot.state == .new {
                return false
            }
            return item.snapshot.state == .new || item.snapshot.dueTimestamp <= nowUnix
        }

        return eligible.sorted { lhs, rhs in
            let lhsIsNew = lhs.snapshot.state == .new
            let rhsIsNew = rhs.snapshot.state == .new
            if lhsIsNew != rhsIsNew {
                return !lhsIsNew
            }
            if lhsIsNew && rhsIsNew {
                return lhs.id < rhs.id
            }
            let lhsElapsed = lhs.snapshot.lastReviewTimestamp > 0
                ? Double(max(0, nowUnix - lhs.snapshot.lastReviewTimestamp)) / 86_400.0
                : 0.0
            let rhsElapsed = rhs.snapshot.lastReviewTimestamp > 0
                ? Double(max(0, nowUnix - rhs.snapshot.lastReviewTimestamp)) / 86_400.0
                : 0.0
            let lhsR = retrievability(stability: lhs.snapshot.stability, elapsedDays: lhsElapsed)
            let rhsR = retrievability(stability: rhs.snapshot.stability, elapsedDays: rhsElapsed)
            if abs(lhsR - rhsR) > 1e-6 {
                return lhsR < rhsR
            }
            return lhs.snapshot.dueTimestamp < rhs.snapshot.dueTimestamp
        }
    }
    
    /// Computes human-readable Indonesian interval labels for each rating button.
    func previewIntervals(snapshot: FSRSSnapshot, now: Date = Date()) -> [ ReviewRating: String ] {
        var result: [ReviewRating: String] = [:]
        for rating in ReviewRating.allCases {
            let simulated = review(snapshot: snapshot, rating: rating, now: now)
            let days = simulated.scheduledDays
            if days == 0 {
                result[rating] = "10m"
            } else if days == 1 {
                result[rating] = "1 hr"
            } else if days < 30 {
                result[rating] = "\(days) hr"
            } else if days < 365 {
                let months = max(1, Int((Double(days) / 30.0).rounded()))
                result[rating] = "\(months) bln"
            } else {
                result[rating] = String(format: "%.1f thn", Double(days) / 365.0)
            }
        }
        return result
    }

    // MARK: - FSRS-6 Core Equations

    private func initStability(rating: ReviewRating) -> Double {
        weights[rating.rawValue - 1]
    }

    private func initDifficulty(rating: ReviewRating) -> Double {
        weights[4] - exp(weights[5] * Double(rating.rawValue - 1)) + 1.0
    }

    private func clampDifficulty(_ d: Double) -> Double {
        min(10.0, max(1.0, d))
    }

    private func linearDamping(delta: Double, oldDifficulty: Double) -> Double {
        delta * (10.0 - oldDifficulty) / 9.0
    }

    private func meanReversion(initialD: Double, currentD: Double) -> Double {
        weights[7] * initialD + (1.0 - weights[7]) * currentD
    }

    private func nextDifficulty(current: Double, rating: ReviewRating) -> Double {
        let delta = -weights[6] * Double(rating.rawValue - 3)
        let updated = current + linearDamping(delta: delta, oldDifficulty: current)
        return clampDifficulty(meanReversion(initialD: initDifficulty(rating: .easy), currentD: updated))
    }

    private func shortTermStability(stability: Double, rating: ReviewRating) -> Double {
        let sync = exp(weights[17] * (Double(rating.rawValue - 3) + weights[18])) * pow(max(0.1, stability), -weights[19])
        return stability * (rating == .again || rating == .hard ? min(1.0, sync) : max(1.0, sync))
    }

    private func recallStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double,
        rating: ReviewRating
    ) -> Double {
        let hardPenalty = rating == .hard ? weights[15] : 1.0
        let easyBonus = rating == .easy ? weights[16] : 1.0
        let factor = exp(weights[8])
            * (11.0 - difficulty)
            * pow(max(0.1, stability), -weights[9])
            * (exp((1.0 - retrievability) * weights[10]) - 1.0)
            * hardPenalty
            * easyBonus
        return stability * (1.0 + factor)
    }

    private func forgetStability(
        difficulty: Double,
        stability: Double,
        retrievability: Double
    ) -> Double {
        let newS = weights[11]
            * pow(difficulty, -weights[12])
            * (pow(max(0.1, stability) + 1.0, weights[13]) - 1.0)
            * exp((1.0 - retrievability) * weights[14])
        return min(stability, newS)
    }
}
