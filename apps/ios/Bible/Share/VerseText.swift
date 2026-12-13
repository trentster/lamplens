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
        /// True for the tail of a small-caps word — the Lord's name, which the core sends as "L"
        /// followed by an upper-case "ORD". It continues the run before it, so the two are never
        /// separated; a space there would share "L ORD".
        var joinsPrevious: Bool = false
    }

    /// One line per verse, in the order asked for. `nil` if any verse is missing its words: a share
    /// with a verse quietly dropped is worse than no share, because nothing says it is incomplete.
    static func assemble(_ runs: [Run], verses: [UInt8]) -> String? {
        guard !verses.isEmpty else { return nil }
        var pieces: [UInt8: [Run]] = [:]
        for run in runs where !run.isNumber {
            pieces[run.verse, default: []].append(run)
        }
        var lines: [String] = []
        for verse in verses {
            // Poetry arrives as one run per printed line, and those runs do not carry the space
            // between them: joined bare, "…at all times;" and "and a brother…" became
            // "…at all times;and a brother…". Join with a space — except where a run continues the
            // word before it, as the tail of the Lord's name does.
            var raw = ""
            for piece in pieces[verse] ?? [] {
                if raw.isEmpty {
                    raw = piece.text
                } else if piece.joinsPrevious {
                    raw += piece.text
                } else {
                    raw += " " + piece.text
                }
            }
            let line = normalised(raw)
            guard !line.isEmpty else { return nil }
            lines.append(line)
        }
        return lines.joined(separator: "\n")
    }

    /// One readable line: every line break and doubled space becomes a single space, and no space is
    /// left hanging before closing punctuation or just inside an opening one.
    static func normalised(_ raw: String) -> String {
        var text = raw
        text = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        text = text.replacingOccurrences(of: " +([,.;:!?)\\]}»”’])", with: "$1", options: .regularExpression)
        text = text.replacingOccurrences(of: "([({\\[«“‘]) +", with: "$1", options: .regularExpression)
        return text.trimmingCharacters(in: .whitespaces)
    }
}
