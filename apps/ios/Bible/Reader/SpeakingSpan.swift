import Foundation

/// The verses Read Aloud is saying, and the chapter it is saying them in.
///
/// A span has to name its chapter. The reader keeps more than one chapter on screen at a time, and
/// matched on verse numbers alone the margin bar appeared beside Psalm 23:1 *and* Psalm 24:1 — every
/// chapter on the page has a verse 1.
struct SpeakingSpan: Equatable {
    /// The whole-Bible chapter index the voice is in.
    let chapter: Int
    /// The verses being said: one, or two when the core reads a verse on into the next.
    let verses: ClosedRange<Int>

    /// The verses to mark in `chapter`, or `nil` when this span belongs to a different chapter.
    func verses(inChapter other: Int) -> ClosedRange<Int>? {
        chapter == other ? verses : nil
    }
}
