import Foundation

extension URL {
    var isApplicationBundle: Bool {
        pathExtension.lowercased() == "app"
    }

    var displayName: String {
        isApplicationBundle ? deletingPathExtension().lastPathComponent : lastPathComponent
    }
}
