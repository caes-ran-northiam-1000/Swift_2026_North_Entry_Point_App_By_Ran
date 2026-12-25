import Foundation

/// Subsequence matcher: every character of the query must appear in order.
/// Scores reward consecutive characters and matches at word boundaries.
enum FuzzyMatcher {
    static func matches(_ query: String, _ candidate: String) -> Bool {
        score(query: query, candidate: candidate) != nil
    }

    static func score(query: String, candidate: String) -> Int? {
        let needle = query.lowercased().filter { !$0.isWhitespace }
        guard !needle.isEmpty else { return 0 }

        let haystack = Array(candidate.lowercased())
        var score = 0
        var position = 0
        var lastMatch = -2

        for char in needle {
            var found = false
            while position < haystack.count {
                let index = position
                position += 1
                guard haystack[index] == char else { continue }

                score += 1
                if index == lastMatch + 1 { score += 4 }
                let atBoundary = index == 0
                    || !(haystack[index - 1].isLetter || haystack[index - 1].isNumber)
                if atBoundary { score += 3 }

                lastMatch = index
                found = true
                break
            }
            if !found { return nil }
        }
        return score
    }
}
