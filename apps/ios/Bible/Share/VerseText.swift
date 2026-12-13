import Foundation

/// The verses' own words, assembled for sharing.
///
/// Kept away from the store and the Rust framework so it can be tested on plain values: a run of a
/// chapter is just its text, the verse it belongs to, and whether it is nothing but the inline verse
/// number (which a shared verse leaves out — the reader is told the reference separately).
enum VerseText {
    struct Run {
        let verse: UInt8
        let text: String
        /// True for the inline verse number a chapter layout draws before the words.
        let isNumber: Bool
    }

    /// One line per verse, in the order asked for. `nil` if any verse is missing its words: a share
    /// with a verse quietly dropped is worse than no share, because nothing says it is incomplete.
    static func assemble(_ runs: [Run], verses: [UInt8]) -> String? {
        guard !verses.isEmpty else { return nil }
        var words: [UInt8: String] = [:]
        for run in runs where !run.isNumber {
            words[run.verse, default: ""] += run.text
        }
        var lines: [String] = []
        for verse in verses {
            let line = words[verse]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !line.isEmpty else { return nil }
            lines.append(line)
        }
        return lines.joined(separator: "\n")
    }
}
