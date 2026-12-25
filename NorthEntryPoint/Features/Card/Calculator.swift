import Foundation

/// Evaluates arithmetic and simple unit conversions typed into the search field.
/// Returns nil for anything that is not clearly a calculation, so ordinary searches are unaffected.
enum Calculator {
    static func evaluate(_ query: String) -> String? {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }

        if let conversion = convert(text) {
            return conversion
        }

        // Require an operator and a digit so plain words and numbers are not treated as math.
        guard text.contains(where: { "+-*/^".contains($0) }),
              text.contains(where: { $0.isASCII && $0.isNumber }) else {
            return nil
        }
        var parser = ExpressionParser(text)
        guard let value = parser.parse(), value.isFinite else { return nil }
        return format(value)
    }

    /// Handles queries such as "5 km in mi" or "100 c to f".
    static func convert(_ text: String) -> String? {
        let lower = text.lowercased()
        let separators = [" in ", " to "].compactMap { lower.range(of: $0) }
        guard let separator = separators.min(by: { $0.lowerBound < $1.lowerBound }) else { return nil }

        let left = lower[..<separator.lowerBound].trimmingCharacters(in: .whitespaces)
        let target = lower[separator.upperBound...].trimmingCharacters(in: .whitespaces)
        let numberText = left.prefix { $0.isNumber || $0 == "." || $0 == "-" }
        let unit = left.dropFirst(numberText.count).trimmingCharacters(in: .whitespaces)
        guard let value = Double(numberText), !unit.isEmpty, !target.isEmpty else { return nil }

        let result: Double
        if temperatureUnits.contains(unit) && temperatureUnits.contains(target) {
            result = convertTemperature(value, from: unit, to: target)
        } else if let from = lengthInMeters[unit], let to = lengthInMeters[target] {
            result = value * from / to
        } else if let from = massInKilograms[unit], let to = massInKilograms[target] {
            result = value * from / to
        } else {
            return nil
        }
        guard result.isFinite else { return nil }
        return "\(format(result)) \(target)"
    }

    static func format(_ value: Double) -> String {
        if value == value.rounded(), abs(value) < 1e15 {
            return String(Int(value))
        }
        var text = String(format: "%.6f", value)
        while text.contains("."), text.hasSuffix("0") || text.hasSuffix(".") {
            text.removeLast()
        }
        return text
    }

    private static let lengthInMeters: [String: Double] = [
        "m": 1, "km": 1000, "cm": 0.01, "mm": 0.001, "mi": 1609.344, "ft": 0.3048, "yd": 0.9144
    ]
    private static let massInKilograms: [String: Double] = [
        "kg": 1, "g": 0.001, "lb": 0.45359237, "oz": 0.028349523125
    ]
    private static let temperatureUnits: Set<String> = ["c", "f", "k"]

    private static func convertTemperature(_ value: Double, from: String, to: String) -> Double {
        let celsius: Double
        switch from {
        case "f": celsius = (value - 32) * 5 / 9
        case "k": celsius = value - 273.15
        default: celsius = value
        }
        switch to {
        case "f": return celsius * 9 / 5 + 32
        case "k": return celsius + 273.15
        default: return celsius
        }
    }
}

/// Recursive-descent parser. Grammar, lowest to highest precedence:
/// expression = term (('+' | '-') term)*
/// term       = unary (('*' | '/') unary)*
/// unary      = '-' unary | power
/// power      = primary ('^' unary)?
/// primary    = number | '(' expression ')'
private struct ExpressionParser {
    private let chars: [Character]
    private var index = 0

    init(_ text: String) {
        chars = Array(text.filter { !$0.isWhitespace })
    }

    mutating func parse() -> Double? {
        guard let value = expression(), index == chars.count else { return nil }
        return value
    }

    private var current: Character? {
        index < chars.count ? chars[index] : nil
    }

    private mutating func expression() -> Double? {
        guard var value = term() else { return nil }
        while let op = current, op == "+" || op == "-" {
            index += 1
            guard let rhs = term() else { return nil }
            value = op == "+" ? value + rhs : value - rhs
        }
        return value
    }

    private mutating func term() -> Double? {
        guard var value = unary() else { return nil }
        while let op = current, op == "*" || op == "/" {
            index += 1
            guard let rhs = unary() else { return nil }
            if op == "/" {
                guard rhs != 0 else { return nil }
                value /= rhs
            } else {
                value *= rhs
            }
        }
        return value
    }

    private mutating func unary() -> Double? {
        if current == "-" {
            index += 1
            return unary().map { -$0 }
        }
        return power()
    }

    private mutating func power() -> Double? {
        guard let base = primary() else { return nil }
        if current == "^" {
            index += 1
            guard let exponent = unary() else { return nil }
            return pow(base, exponent)
        }
        return base
    }

    private mutating func primary() -> Double? {
        if current == "(" {
            index += 1
            guard let value = expression(), current == ")" else { return nil }
            index += 1
            return value
        }
        return number()
    }

    private mutating func number() -> Double? {
        let start = index
        while let c = current, c.isASCII, c.isNumber || c == "." {
            index += 1
        }
        guard index > start else { return nil }
        return Double(String(chars[start..<index]))
    }
}
