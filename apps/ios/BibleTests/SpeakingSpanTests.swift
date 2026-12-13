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

    /// Across a book boundary, not just a chapter one: Genesis has fifty chapters, so Genesis 50 is
    /// index 49 and Exodus 1 is index 50. The two indices are one apart and belong to different
    /// books, which is the case a within-book test cannot speak for.
    func testASpanStopsAtABookBoundary() {
        let genesis50 = 49
        let exodus1 = 50
        let span = SpeakingSpan(chapter: exodus1, verses: 1...1)
        XCTAssertEqual(span.verses(inChapter: exodus1), 1...1)
        XCTAssertNil(
            span.verses(inChapter: genesis50),
            "Genesis 50:1 was marked while Exodus 1 was being read")
    }
}
