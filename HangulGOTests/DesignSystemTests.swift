import SwiftUI
import XCTest
@testable import HangulGO

final class DesignSystemTests: XCTestCase {

    func testAllTwentyVectorIconsProduceNonEmptyPaths() {
        XCTAssertEqual(HangulGOIconKind.allCases.count, 20)

        let canvas = CGRect(x: 0, y: 0, width: 24, height: 24)
        for kind in HangulGOIconKind.allCases {
            let path = HangulGOIconShape(kind: kind).path(in: canvas)
            XCTAssertFalse(path.isEmpty, "Icon path should not be empty for \(kind.rawValue)")
        }
    }
}
