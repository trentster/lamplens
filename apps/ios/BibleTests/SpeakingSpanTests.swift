import XCTest

/// Where the Read Aloud margin bar is allowed to appear.
///
/// The reader keeps more than one chapter on screen, and the bar is drawn per chapter. Before this
/// was compared whole-chapter, the bar was drawn on the verse *number* alone, so with Psalm 23 and
/// Psalm 24 both on the page it stood beside Psalm 23:1 and Psalm 24:1 at once.
final class SpeakingSpanTests: XCTestCase {
    /// Psalm 23 and Psalm 24, adjacent chapters in the whole-Bible index.
    private let psalm23 = 500
    private let psalm24 = 501

    func testTheBarMarksOnlyTheChapterBeingRead() {
        let span = SpeakingSpan(chapter: psalm23, verses: 1...1)
        XCTAssertEqual(span.verses(inChapter: psalm23), 1...1, "the verse being read is not marked")
        XCTAssertNil(
            span.verses(inChapter: psalm24),
            "the next chapter's verse of the same number was marked too")
    }

    func testNeitherAdjacentChapterIsMarked() {
        let span = SpeakingSpan(chapter: psalm23, verses: 2...2)
        XCTAssertNil(span.verses(inChapter: psalm23 - 1), "Psalm 22:2 was marked")
        XCTAssertNil(span.verses(inChapter: psalm24), "Psalm 24:2 was marked")
    }

    /// A verse that ends in a comma is spoken on into the next, and the mark covers both — inside
    /// the chapter being read, and only there.
    func testASentenceSpanCoversBothVersesAndStaysInItsChapter() {
        let span = SpeakingSpan(chapter: psalm23, verses: 1...2)
        XCTAssertEqual(span.verses(inChapter: psalm23), 1...2)
        XCTAssertNil(span.verses(inChapter: psalm24))
    }
}
