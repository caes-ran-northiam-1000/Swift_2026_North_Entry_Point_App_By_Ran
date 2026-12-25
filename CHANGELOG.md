# Changelog

## 1.2.0

### Added
- Calculator: type an expression such as `(2+3)*4` or a unit conversion such as `5 km in mi` or `100 c to f`. The result appears at the top of the card, and Return copies it.
- Menu bar icon with Show Card, Settings, and Quit. The app has no Dock icon, so this is how you quit it.
- ⌘1 to ⌘9 switches to the workspace in that position.
- Export and import workspaces (Workspace menu). Pins are saved as file paths, and paths missing on the other Mac are skipped on import.
- Quick actions: Pin to Card and Copy Path on recent items, and Pin to Card on running apps.
- Item counts in section headers (Pinned, Running, Recent).
- A leading accent bar marks the selected recent item.
- Tests for the calculator and workspace export/import.

### Changed
- The workspace menu now takes the view model so it can export and import.

## 1.1.0

### Fixed
- The app no longer opens a second main window with its own copy of pinned items and workspaces. The card is now the only UI.
- Pinning an item already pinned in another workspace adds it to the current workspace.
- Deleting a workspace moves its pins to the workspace that remains current.
- BUILD.md shows the bundle identifier the project actually uses.

### Added
- The card fades in when shown, skipped when Reduce Motion is on.
- A "No matches" message when a search finds nothing.
- Tests for workspace management, persistence, and pin membership.

## Notes
- Run `xcodegen generate` after updating so the new files are included in the Xcode project.
- `Shared/ContentView.swift` is no longer used and can be deleted after regenerating.
