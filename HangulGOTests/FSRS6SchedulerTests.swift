import XCTest
@testable import HangulGO

final class FSRS6SchedulerTests: XCTestCase {
    private let scheduler = FSRS6Scheduler()
    private let baseDate = Date(timeIntervalSince1970: 1_760_000_000)

    func testInitialReviewsByRatingProduceExpectedStates() {
        let again = scheduler.review(snapshot: .initial, rating: .again, now: baseDate)
        XCTAssertEqual(again.state, .learning)
        XCTAssertEqual(again.reps, 1)
        XCTAssertEqual(again.lapses, 1)
        XCTAssertEqual(again.scheduledDays, 0)
        XCTAssertGreaterThan(again.dueTimestamp, Int64(baseDate.timeIntervalSince1970))

        let hard = scheduler.review(snapshot: .initial, rating: .hard, now: baseDate)
        XCTAssertEqual(hard.state, .learning)
        XCTAssertEqual(hard.lapses, 0)
        XCTAssertGreaterThanOrEqual(hard.scheduledDays, 1)

        let good = scheduler.review(snapshot: .initial, rating: .good, now: baseDate)
        XCTAssertEqual(good.state, .review)
        XCTAssertEqual(good.reps, 1)
        XCTAssertGreaterThan(good.stability, hard.stability)

        let easy = scheduler.review(snapshot: .initial, rating: .easy, now: baseDate)
        XCTAssertEqual(easy.state, .review)
        XCTAssertGreaterThan(easy.scheduledDays, good.scheduledDays)
    }

    func testConsecutiveGoodReviewsIncreaseIntervalAndAgainTriggersRelearning() {
        let first = scheduler.review(snapshot: .initial, rating: .good, now: baseDate)
        let afterThreeDays = baseDate.addingTimeInterval(Double(max(2, first.scheduledDays)) * 86_400)
        let second = scheduler.review(snapshot: first, rating: .good, now: afterThreeDays)

        XCTAssertEqual(second.state, .review)
        XCTAssertEqual(second.reps, 2)
        XCTAssertGreaterThan(second.stability, first.stability)
        XCTAssertGreaterThan(second.scheduledDays, first.scheduledDays)

        let afterFiveDays = afterThreeDays.addingTimeInterval(5 * 86_400)
        let lapsed = scheduler.review(snapshot: second, rating: .again, now: afterFiveDays)
        XCTAssertEqual(lapsed.state, .relearning)
        XCTAssertEqual(lapsed.lapses, 1)
        XCTAssertLessThan(lapsed.stability, second.stability)
    }

    func testBuildDueQueuePrioritizesLowestRetrievabilityAndRespectsFreezeNewCards() {
        let nowUnix = Int64(baseDate.timeIntervalSince1970)

        let lowRisk = FSRSQueueItem(
            id: "low_risk",
            snapshot: FSRSSnapshot(
                stability: 12.0,
                difficulty: 4.0,
                elapsedDays: 2,
                scheduledDays: 10,
                reps: 3,
                lapses: 0,
                state: .review,
                dueTimestamp: nowUnix - 3_600,
                lastReviewTimestamp: nowUnix - 2 * 86_400
            )
        )

        let highRisk = FSRSQueueItem(
            id: "high_risk",
            snapshot: FSRSSnapshot(
                stability: 2.0,
                difficulty: 6.5,
                elapsedDays: 8,
                scheduledDays: 2,
                reps: 2,
                lapses: 1,
                state: .review,
                dueTimestamp: nowUnix - 6 * 86_400,
                lastReviewTimestamp: nowUnix - 8 * 86_400
            )
        )

        let futureCard = FSRSQueueItem(
            id: "future",
            snapshot: FSRSSnapshot(
                stability: 5.0,
                difficulty: 5.0,
                elapsedDays: 0,
                scheduledDays: 5,
                reps: 1,
                lapses: 0,
                state: .review,
                dueTimestamp: nowUnix + 5 * 86_400,
                lastReviewTimestamp: nowUnix
            )
        )

        let newCard = FSRSQueueItem(id: "new_card", snapshot: .initial)

        let normalQueue = scheduler.buildDueQueue(
            items: [lowRisk, newCard, futureCard, highRisk],
            freezeNewCards: false,
            now: baseDate
        )
        XCTAssertEqual(normalQueue.map(\.id), ["high_risk", "low_risk", "new_card"])

        let frozenQueue = scheduler.buildDueQueue(
            items: [lowRisk, newCard, futureCard, highRisk],
            freezeNewCards: true,
            now: baseDate
        )
        XCTAssertEqual(frozenQueue.map(\.id), ["high_risk", "low_risk"])
    }
    
    func testPreviewIntervalsFormatsAllFourRatings() {
        let previews = scheduler.previewIntervals(snapshot: .initial, now: baseDate)
        XCTAssertEqual(previews.count, 4)
        XCTAssertEqual(previews[.again], "10m")
        
        let hardDays = scheduler.review(snapshot: .initial, rating: .hard, now: baseDate).scheduledDays
        let easyDays = scheduler.review(snapshot: .initial, rating: .easy, now: baseDate).scheduledDays
        XCTAssertGreaterThan(easyDays, hardDays)
        XCTAssertNotNil(previews[.hard])
        XCTAssertNotNil(previews[.good])
        XCTAssertNotNil(previews[.easy])
    }
    
    func testReviewedGoodCardLeavesDueQueue() {
        let reviewed = scheduler.review(snapshot: .initial, rating: .good, now: baseDate)
        let items = [
            FSRSQueueItem(id: "term_songgeum", snapshot: reviewed),
            FSRSQueueItem(id: "term_janaek", snapshot: .initial)
        ]
        
        let queue = scheduler.buildDueQueue(items: items, freezeNewCards: false, now: baseDate)
        XCTAssertEqual(queue.map(\.id), ["term_janaek"])
    }
}
