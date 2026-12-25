import Foundation

/// Keys the card handles itself. Everything else (typing) goes to the search field.
enum NavigationKey {
    case up
    case down
    case submit
    case escape

    init?(keyCode: UInt16) {
        switch keyCode {
        case 126: self = .up
        case 125: self = .down
        case 36, 76: self = .submit    // Return and keypad Enter
        case 53: self = .escape
        default: return nil
        }
    }
}
