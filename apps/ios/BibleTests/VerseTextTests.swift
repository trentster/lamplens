import XCTest

/// The words a shared verse carries. These are plain values, so nothing here needs the Rust
/// framework or a simulator: the bug that shipped shared Genesis 18:17 for Proverbs 17:17 came from
/// the store reading a book-local chapter number as a whole-Bible index, and the assembly step is
/// what the store then leans on.
final class VerseTextTests: XCTestCase {
    private func runs(_ pairs: [(UInt8, String)], numbers: [(UInt8, String)] = []) -> [VerseText.Run] {
        pairs.map { VerseText.Run(verse: $0.0, text: $0.1, isNumber: false) }
            + numbers.map { VerseText.Run(verse: $0.0, text: $0.1, isNumber: true) }
    }

    func testOneVerseIsItsOwnLine() {
        let chapter = runs([(17, "A friend loveth at all times, "), (17, "and a brother is born for adversity.")])
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [17]),
            "A friend loveth at all times, and a brother is born for adversity.")
    }

    func testARangeKeepsVerseOrderAndOneLineEach() {
        let chapter = runs([(1, "In the beginning "), (2, "And the earth was without form, "), (3, "And God said, ")])
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [1, 2]),
            "In the beginning\nAnd the earth was without form,")
        // Asked for out of order, it still answers in the order asked for, so the caller controls it.
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [3, 1]),
            "And God said,\nIn the beginning")
    }

    /// The inline verse number is drawn as its own run; a share must not begin "17 A friend loveth".
    func testTheInlineVerseNumberIsLeftOut() {
        let chapter = runs([(17, "A friend loveth at all times.")], numbers: [(17, "17 ")])
        XCTAssertEqual(VerseText.assemble(chapter, verses: [17]), "A friend loveth at all times.")
    }

    /// A verse with no words at all is a failure, not a gap: half a quotation, silently, is worse
    /// than none.
    func testAMissingVerseFailsTheWholeShare() {
        let chapter = runs([(1, "In the beginning ")])
        XCTAssertNil(VerseText.assemble(chapter, verses: [1, 2]))
        XCTAssertNil(VerseText.assemble([], verses: [1]))
        XCTAssertNil(VerseText.assemble(runs([(1, "x")]), verses: []))
    }

    /// Whitespace-only runs count as missing, and each line is trimmed of the layout's spacing.
    func testWhitespaceIsNotWords() {
        XCTAssertNil(VerseText.assemble(runs([(1, "   ")]), verses: [1]))
        XCTAssertEqual(VerseText.assemble(runs([(1, "  In the beginning  ")]), verses: [1]), "In the beginning")
    }

    /// Two chapters' worth of the same verse numbers must never be confused: the caller passes
    /// the runs of one chapter, and only those verses are answered.
    func testOnlyTheAskedVersesAppear() {
        let chapter = runs([(16, "For God so loved the world, "), (17, "For God sent not his Son ")])
        let text = VerseText.assemble(chapter, verses: [16, 17])
        XCTAssertEqual(text, "For God so loved the world,\nFor God sent not his Son")
        XCTAssertFalse(text!.contains("18"))
    }

    // MARK: Poetry

    /// A poetry line is its own run and carries no trailing space, so joining the runs bare glued
    /// the words together: this is the exact text Mark saw shared from Proverbs 17:17 in WEB.
    func testPoetryLinesKeepTheSpaceBetweenThem() {
        let chapter = runs([
            (17, "A friend loves at all times;"),
            (17, "and a brother is born for adversity."),
        ])
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [17]),
            "A friend loves at all times; and a brother is born for adversity.")
    }

    /// Line breaks inside one run are breaks too: they become a space rather than vanishing.
    func testLineBreaksInsideARunBecomeSpaces() {
        let chapter = runs([(1, "Yahweh is my shepherd;\nI shall lack nothing.")])
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [1]), "Yahweh is my shepherd; I shall lack nothing.")
    }

    /// Doubled spaces collapse, and no space is left hanging before punctuation.
    func testSpacingIsTidied() {
        XCTAssertEqual(VerseText.normalised("a  b   c"), "a b c")
        XCTAssertEqual(VerseText.normalised("still waters ."), "still waters.")
        XCTAssertEqual(VerseText.normalised("green pastures ;  he leads me"), "green pastures; he leads me")
        XCTAssertEqual(VerseText.normalised("( a quote )"), "(a quote)")
        XCTAssertEqual(VerseText.normalised("he said , “ come ”"), "he said, “come”")
    }

    /// The reported case, as a range: two verses, one line each, the poetry inside each verse spaced.
    func testAPoeticRangeKeepsOneLinePerVerse() {
        let chapter = runs([
            (1, "Yahweh is my shepherd;"),
            (1, "I shall lack nothing."),
            (2, "He makes me lie down in green pastures."),
            (2, "He leads me beside still waters."),
        ])
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [1, 2]),
            """
            Yahweh is my shepherd; I shall lack nothing.
            He makes me lie down in green pastures. He leads me beside still waters.
            """)
    }

    /// The Lord's name arrives as "L" plus an upper-case "ORD" run. Joining those with a space would
    /// share "The L ORD is my shepherd", so a small-caps run continues the word before it.
    func testTheLordsNameIsNotSplit() {
        let chapter = [
            VerseText.Run(verse: 1, text: "The L", isNumber: false),
            VerseText.Run(verse: 1, text: "ORD is my shepherd;", isNumber: false, joinsPrevious: true),
            VerseText.Run(verse: 1, text: " I shall not want.", isNumber: false),
        ]
        XCTAssertEqual(
            VerseText.assemble(chapter, verses: [1]),
            "The LORD is my shepherd; I shall not want.")

        // The same, in the middle of a sentence, with the tail flagged as the core flags it.
        let flagged = [
            VerseText.Run(verse: 2, text: "He maketh me to lie down", isNumber: false),
            VerseText.Run(verse: 2, text: " in green pastures:", isNumber: false),
            VerseText.Run(verse: 2, text: " the L", isNumber: false),
            VerseText.Run(verse: 2, text: "ORD is there.", isNumber: false, joinsPrevious: true),
        ]
        XCTAssertEqual(
            VerseText.assemble(flagged, verses: [2]),
            "He maketh me to lie down in green pastures: the LORD is there.")
    }
}
