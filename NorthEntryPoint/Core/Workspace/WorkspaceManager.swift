import Foundation
import Combine

/// Represents a workspace with its own collection of pinned items
struct Workspace: Identifiable, Codable {
    let id: UUID
    var name: String
    var pinnedItemIDs: [UUID]
    var createdAt: Date

    init(id: UUID = UUID(), name: String, pinnedItemIDs: [UUID] = []) {
        self.id = id
        self.name = name
        self.pinnedItemIDs = pinnedItemIDs
        self.createdAt = Date()
    }
}

/// Manages workspaces and the current workspace selection
final class WorkspaceManager: ObservableObject {
    @Published var workspaces: [Workspace] = []
    @Published var currentWorkspaceID: UUID?

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        loadWorkspaces()
        loadCurrentWorkspace()

        // Create default workspace if none exist
        if workspaces.isEmpty {
            let defaultWorkspace = Workspace(name: "Default")
            workspaces = [defaultWorkspace]
            currentWorkspaceID = defaultWorkspace.id
            saveWorkspaces()
            saveCurrentWorkspace()
        }
    }

    // MARK: - Computed Properties

    var currentWorkspace: Workspace? {
        workspaces.first { $0.id == currentWorkspaceID }
    }

    var currentWorkspaceName: String {
        currentWorkspace?.name ?? "Default"
    }

    // MARK: - Workspace Management

    func createWorkspace(name: String) {
        let newWorkspace = Workspace(name: name)
        workspaces.append(newWorkspace)
        saveWorkspaces()
    }

    func deleteWorkspace(_ workspace: Workspace) {
        guard workspaces.count > 1 else { return } // Don't allow deleting the last workspace

        let orphanedPinIDs = workspace.pinnedItemIDs

        // If deleting current workspace, switch to another
        if workspace.id == currentWorkspaceID {
            currentWorkspaceID = workspaces.first(where: { $0.id != workspace.id })?.id
            saveCurrentWorkspace()
        }

        workspaces.removeAll { $0.id == workspace.id }

        // Keep the deleted workspace's pins reachable by moving them to the current workspace
        if let index = workspaces.firstIndex(where: { $0.id == currentWorkspaceID }) {
            for id in orphanedPinIDs where !workspaces[index].pinnedItemIDs.contains(id) {
                workspaces[index].pinnedItemIDs.append(id)
            }
        }
        saveWorkspaces()
    }

    func switchToWorkspace(_ workspace: Workspace) {
        currentWorkspaceID = workspace.id
        saveCurrentWorkspace()
    }

    func renameWorkspace(_ workspace: Workspace, to newName: String) {
        if let index = workspaces.firstIndex(where: { $0.id == workspace.id }) {
            workspaces[index].name = newName
            saveWorkspaces()
        }
    }

    // MARK: - Pinned Item Management

    func addPinnedItemID(_ itemID: UUID, to workspace: Workspace) {
        if let index = workspaces.firstIndex(where: { $0.id == workspace.id }) {
            if !workspaces[index].pinnedItemIDs.contains(itemID) {
                workspaces[index].pinnedItemIDs.append(itemID)
                saveWorkspaces()
            }
        }
    }

    func removePinnedItemID(_ itemID: UUID, from workspace: Workspace) {
        if let index = workspaces.firstIndex(where: { $0.id == workspace.id }) {
            workspaces[index].pinnedItemIDs.removeAll { $0 == itemID }
            saveWorkspaces()
        }
    }

    func movePinnedItemID(_ itemID: UUID, from source: Workspace, to target: Workspace) {
        removePinnedItemID(itemID, from: source)
        addPinnedItemID(itemID, to: target)
    }

    // MARK: - Persistence

    private func saveWorkspaces() {
        if let encoded = try? JSONEncoder().encode(workspaces) {
            userDefaults.set(encoded, forKey: Constants.DefaultsKey.workspacesData)
        }
    }

    private func loadWorkspaces() {
        if let data = userDefaults.data(forKey: Constants.DefaultsKey.workspacesData),
           let decoded = try? JSONDecoder().decode([Workspace].self, from: data) {
            workspaces = decoded
        }
    }

    private func saveCurrentWorkspace() {
        if let id = currentWorkspaceID {
            userDefaults.set(id.uuidString, forKey: Constants.DefaultsKey.currentWorkspace)
        }
    }

    private func loadCurrentWorkspace() {
        if let uuidString = userDefaults.string(forKey: Constants.DefaultsKey.currentWorkspace),
           let uuid = UUID(uuidString: uuidString) {
            currentWorkspaceID = uuid
        }
    }
}
