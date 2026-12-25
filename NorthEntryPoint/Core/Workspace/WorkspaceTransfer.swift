import AppKit
import Foundation
import UniformTypeIdentifiers

/// One workspace in an export file. Pins are stored as paths so the file
/// still works on another Mac, as long as those paths exist there.
struct WorkspaceSnapshot: Codable, Equatable {
    var name: String
    var paths: [String]
}

struct WorkspaceExport: Codable, Equatable {
    static let currentVersion = 1

    var version: Int = WorkspaceExport.currentVersion
    var workspaces: [WorkspaceSnapshot]
}

enum WorkspaceTransferError: LocalizedError {
    case unsupportedVersion(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedVersion(let version):
            return "This file uses format version \(version), which this version of NorthEntryPoint cannot read."
        }
    }
}

enum WorkspaceTransfer {
    static func makeExport(workspaces: [Workspace], pins: [PinnedItem]) -> WorkspaceExport {
        let snapshots = workspaces.map { workspace in
            WorkspaceSnapshot(
                name: workspace.name,
                paths: workspace.pinnedItemIDs.compactMap { id in pins.first { $0.id == id }?.path }
            )
        }
        return WorkspaceExport(workspaces: snapshots)
    }

    static func encode(_ export: WorkspaceExport) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(export)
    }

    static func decode(_ data: Data) throws -> WorkspaceExport {
        let export = try JSONDecoder().decode(WorkspaceExport.self, from: data)
        guard export.version == WorkspaceExport.currentVersion else {
            throw WorkspaceTransferError.unsupportedVersion(export.version)
        }
        return export
    }

    @MainActor
    static func presentExport(viewModel: CardViewModel) {
        let export = makeExport(
            workspaces: viewModel.workspaceManager.workspaces,
            pins: viewModel.pinnedStore.items
        )
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "NorthEntryPoint Workspaces.json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try encode(export).write(to: url, options: .atomic)
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    @MainActor
    static func presentImport(viewModel: CardViewModel) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.allowsMultipleSelection = false
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let export = try decode(Data(contentsOf: url))
            viewModel.importWorkspaces(export)
        } catch {
            NSAlert(error: error).runModal()
        }
    }
}
