import XCTest
@testable import North_Entry_Point

final class WorkspaceManagerTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suiteName = "NorthEntryPoint.tests.\(UUID().uuidString)"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testFreshManagerCreatesDefaultWorkspace() {
        let manager = WorkspaceManager(userDefaults: defaults)
        XCTAssertEqual(manager.workspaces.map(\.name), ["Default"])
        XCTAssertEqual(manager.currentWorkspaceID, manager.workspaces.first?.id)
    }

    func testLastWorkspaceCannotBeDeleted() {
        let manager = WorkspaceManager(userDefaults: defaults)
        manager.deleteWorkspace(manager.workspaces[0])
        XCTAssertEqual(manager.workspaces.count, 1)
    }

    func testDeletingCurrentWorkspaceMovesItsPinsToRemainingWorkspace() {
        let manager = WorkspaceManager(userDefaults: defaults)
        let original = manager.workspaces[0]
        manager.createWorkspace(name: "Work")
        let work = manager.workspaces[1]
        manager.switchToWorkspace(work)

        let pinID = UUID()
        manager.addPinnedItemID(pinID, to: work)
        manager.deleteWorkspace(work)

        XCTAssertEqual(manager.workspaces.count, 1)
        XCTAssertEqual(manager.currentWorkspaceID, original.id)
        XCTAssertTrue(manager.workspaces[0].pinnedItemIDs.contains(pinID))
    }

    func testWorkspacesPersistAcrossInstances() {
        let first = WorkspaceManager(userDefaults: defaults)
        first.createWorkspace(name: "Side project")

        let second = WorkspaceManager(userDefaults: defaults)
        XCTAssertEqual(second.workspaces.map(\.name), ["Default", "Side project"])
    }
}
