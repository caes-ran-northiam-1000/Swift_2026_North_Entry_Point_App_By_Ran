import XCTest
@testable import North_Entry_Point

final class PinnedStoreTests: XCTestCase {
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

    func testPinIgnoresDuplicates() {
        let store = PinnedStore(fileURL: fileURL)
        let url = URL(fileURLWithPath: "/Applications/Safari.app")
        store.pin([url, url])
        XCTAssertEqual(store.items.count, 1)
    }

    func testMovePlacesItemBeforeTarget() {
        let store = PinnedStore(fileURL: fileURL)
        store.pin([
            URL(fileURLWithPath: "/tmp/a"),
            URL(fileURLWithPath: "/tmp/b"),
            URL(fileURLWithPath: "/tmp/c")
        ])
        let names = store.items.map(\.name)
        XCTAssertEqual(names, ["a", "b", "c"])

        store.move(store.items[2].id, before: store.items[0].id)
        XCTAssertEqual(store.items.map(\.name), ["c", "a", "b"])
    }

    func testRemoveDeletesItem() {
        let store = PinnedStore(fileURL: fileURL)
        store.pin([URL(fileURLWithPath: "/tmp/a")])
        store.remove(store.items[0].id)
        XCTAssertTrue(store.items.isEmpty)
    }

    func testOrderPersistsAcrossInstances() {
        let first = PinnedStore(fileURL: fileURL)
        first.pin([URL(fileURLWithPath: "/tmp/a"), URL(fileURLWithPath: "/tmp/b")])

        let second = PinnedStore(fileURL: fileURL)
        XCTAssertEqual(second.items.map(\.name), ["a", "b"])
    }
}
