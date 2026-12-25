import SwiftUI

struct WorkspaceDropdown: View {
    @ObservedObject var workspaceManager: WorkspaceManager
    let viewModel: CardViewModel
    @State private var showingNewWorkspaceAlert = false
    @State private var newWorkspaceName = ""
    @StateObject private var themeManager = ThemeManager.shared

    init(viewModel: CardViewModel) {
        self.viewModel = viewModel
        _workspaceManager = ObservedObject(wrappedValue: viewModel.workspaceManager)
    }

    var body: some View {
        Menu {
            // Workspace list
            ForEach(workspaceManager.workspaces) { workspace in
                Button {
                    workspaceManager.switchToWorkspace(workspace)
                } label: {
                    HStack {
                        if workspace.id == workspaceManager.currentWorkspaceID {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.accentColor)
                                .font(.caption)
                        }
                        Text(workspace.name)
                            .foregroundStyle(themeManager.textColor)
                            .font(.body)
                        Spacer()
                        // Delete button (only if not the last workspace)
                        if workspaceManager.workspaces.count > 1 {
                            Button {
                                workspaceManager.deleteWorkspace(workspace)
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                            .help("Delete workspace")
                        }
                    }
                }
            }

            Divider()

            // New workspace button
            Button {
                showingNewWorkspaceAlert = true
            } label: {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("New workspace")
                }
            }

            Divider()

            Button("Export Workspaces…") {
                WorkspaceTransfer.presentExport(viewModel: viewModel)
            }
            Button("Import Workspaces…") {
                WorkspaceTransfer.presentImport(viewModel: viewModel)
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "folder.grid")
                    .font(.body)
                    .foregroundStyle(themeManager.secondaryTextColor)
                Text(workspaceManager.currentWorkspaceName)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(themeManager.textColor)
                Image(systemName: "chevron.down")
                    .font(.caption2)
                    .foregroundStyle(themeManager.secondaryTextColor)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                themeManager.searchBackgroundColor,
                in: RoundedRectangle(cornerRadius: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(themeManager.dividerColor, lineWidth: 1)
            )
        }
        .menuStyle(.borderlessButton)
        .help("Switch workspace")
        .alert("New Workspace", isPresented: $showingNewWorkspaceAlert) {
            TextField("Workspace name", text: $newWorkspaceName)
            Button("Cancel", role: .cancel) {
                newWorkspaceName = ""
            }
            Button("Create") {
                createNewWorkspace()
            }
            .disabled(newWorkspaceName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        } message: {
            Text("Enter a name for the new workspace")
        }
    }

    private func createNewWorkspace() {
        let trimmedName = newWorkspaceName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }

        workspaceManager.createWorkspace(name: trimmedName)
        newWorkspaceName = ""
    }
}
