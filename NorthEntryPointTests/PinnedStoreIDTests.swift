import XCTest
@testable import North_Entry_Point

final class PinnedStoreIDTests: XCTestCase {
    private var fileURL: URL!

    override func setUp() {
        super.setUp()
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
            .appendingPathComponent("pinned.json")
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: fileURL.deletingLastPathComponent())
        super.tearDown()
    }

    func testPinReturnsIDForAlreadyPinnedItem() {
        let store = PinnedStore(fileURL: fileURL)
        let url = URL(fileURLWithPath: "/tmp/a")
        let firstIDs = store.pin([url])
        let secondIDs = store.pin([url])

        XCTAssertEqual(firstIDs, secondIDs)
        XCTAssertEqual(store.items.count, 1)
    }
}
