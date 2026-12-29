import Foundation
import Observation

enum AppTab: String, CaseIterable, Sendable {
    case beranda
    case modul
    case glossary
    case progres
}

@MainActor
@Observable
final class AppSessionState {
    var activeTab: AppTab = .beranda
    var studyModeOpen: Bool = false
    var fsrsReviewOpen: Bool = false
    var studyModeIndex: Int = 1
    var activeDomainTag: String = "ALL"
    var searchQuery: String = ""
    var seedPayload: SeedPayload? = nil

    func openStudy(mode: Int) {
        fsrsReviewOpen = false
        studyModeIndex = min(max(mode, 1), 4)
        studyModeOpen = true
    }

    func closeStudy() {
        studyModeOpen = false
    }
    
    func openFSRSReview() {
        studyModeOpen = false
        fsrsReviewOpen = true
    }
    
    func closeFSRSReview() {
        fsrsReviewOpen = false
    }
}
