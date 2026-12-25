import XCTest
@testable import North_Entry_Point

final class FuzzyMatcherTests: XCTestCase {
    func testEmptyQueryMatchesEverything() {
        XCTAssertTrue(FuzzyMatcher.matches("", "Safari"))
    }

    func testSubsequenceMatches() {
        XCTAssertTrue(FuzzyMatcher.matches("ff", "Firefox"))
    }

    func testMissingCharacterDoesNotMatch() {
        XCTAssertFalse(FuzzyMatcher.matches("xyz", "Safari"))
    }

    func testMatchIsCaseInsensitive() {
        XCTAssertTrue(FuzzyMatcher.matches("SAF", "safari"))
    }

    func testOrderMatters() {
        XCTAssertFalse(FuzzyMatcher.matches("ria", "Safari"))
    }

    func testBoundaryAndConsecutiveMatchesScoreHigher() {
        let prefix = FuzzyMatcher.score(query: "ram", candidate: "Ramp")
        let buried = FuzzyMatcher.score(query: "ram", candidate: "Program")
        XCTAssertNotNil(prefix)
        XCTAssertNotNil(buried)
        XCTAssertGreaterThan(prefix!, buried!)
    }
}
