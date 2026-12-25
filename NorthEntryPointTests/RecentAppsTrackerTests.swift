import XCTest
@testable import North_Entry_Point

final class RecentAppsTrackerTests: XCTestCase {
    func testMostRecentComesFirst() {
        let tracker = RecentAppsTracker(limit: 5, observe: false)
        tracker.record(URL(fileURLWithPath: "/Applications/A.app"))
        tracker.record(URL(fileURLWithPath: "/Applications/B.app"))
        XCTAssertEqual(tracker.urls.first?.lastPathComponent, "B.app")
    }

    func testRecordingAgainMovesToFrontWithoutDuplicating() {
        let tracker = RecentAppsTracker(limit: 5, observe: false)
        let a = URL(fileURLWithPath: "/Applications/A.app")
        let b = URL(fileURLWithPath: "/Applications/B.app")
        tracker.record(a)
        tracker.record(b)
        tracker.record(a)
        XCTAssertEqual(tracker.urls, [a, b])
    }

    func testLimitIsEnforced() {
        let tracker = RecentAppsTracker(limit: 2, observe: false)
        for name in ["A", "B", "C"] {
            tracker.record(URL(fileURLWithPath: "/Applications/\(name).app"))
        }
        XCTAssertEqual(tracker.urls.count, 2)
        XCTAssertEqual(tracker.urls.first?.lastPathComponent, "C.app")
    }
}
