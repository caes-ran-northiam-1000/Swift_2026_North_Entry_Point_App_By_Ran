import XCTest
@testable import North_Entry_Point

final class WorkspaceTransferTests: XCTestCase {
    func testRoundTripPreservesWorkspacesAndPaths() throws {
        let safari = PinnedItem(url: URL(fileURLWithPath: "/Applications/Safari.app"))
        let notes = PinnedItem(url: URL(fileURLWithPath: "/Users/me/Notes"))
        let work = Workspace(name: "Work", pinnedItemIDs: [safari.id, notes.id])
        let export = WorkspaceTransfer.makeExport(workspaces: [work], pins: [safari, notes])

        let decoded = try WorkspaceTransfer.decode(try WorkspaceTransfer.encode(export))

        XCTAssertEqual(decoded, export)
        XCTAssertEqual(decoded.workspaces.first?.name, "Work")
        XCTAssertEqual(decoded.workspaces.first?.paths, ["/Applications/Safari.app", "/Users/me/Notes"])
    }

    func testExportSkipsPinnedIDsThatNoLongerExist() {
        let work = Workspace(name: "Work", pinnedItemIDs: [UUID()])
        let export = WorkspaceTransfer.makeExport(workspaces: [work], pins: [])
        XCTAssertEqual(export.workspaces.first?.paths, [])
    }

    func testDecodeRejectsUnknownVersion() {
        let json = Data(#"{"version":99,"workspaces":[]}"#.utf8)
        XCTAssertThrowsError(try WorkspaceTransfer.decode(json))
    }
}
