import LinkPresentation
import SwiftUI
import UIKit

/// One selection, ready for the Share sheet: the verses' own words, the reference, and the
/// translation's short name. Plain text everywhere, so it arrives as a message and not as a card.
struct SharedVerse {
    /// The verses as the page has them, one to a line, without verse numbers or quoting marks.
    let text: String
    /// "Proverbs 17:17", or "Proverbs 17:17–18" for a range.
    let reference: String
    /// "WEB", "KJV".
    let abbrev: String
    let icon: UIImage?

    /// What every destination gets: the words, then the reference under them.
    var marked: String { "\(text)\n— \(reference) (\(abbrev))" }

    /// Mail is the one place that also says which app it came from. A text message signed with a
    /// website reads like an advert; an email from a friend who mentions the app does not.
    var forMail: String { "\(marked)\n\nShared via lamplens.app" }
}

/// Hands the Share sheet a different string for Mail than for everything else, which
/// `ShareLink(item:)` cannot do.
final class VerseActivityItem: NSObject, UIActivityItemSource {
    private let verse: SharedVerse

    init(_ verse: SharedVerse) { self.verse = verse }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any {
        verse.marked
    }

    func activityViewController(
        _ controller: UIActivityViewController, itemForActivityType type: UIActivity.ActivityType?
    ) -> Any? {
        type == .mail ? verse.forMail : verse.marked
    }

    func activityViewController(
        _ controller: UIActivityViewController, subjectForActivityType type: UIActivity.ActivityType?
    ) -> String { verse.reference }

    /// The preview above the share sheet: the reference as the title, the app's own icon beside it.
    func activityViewControllerLinkMetadata(_ controller: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = verse.reference
        if let icon = verse.icon {
            metadata.iconProvider = NSItemProvider(object: icon)
        }
        return metadata
    }
}

/// The system Share sheet, with the verse in it.
struct VerseShareSheet: UIViewControllerRepresentable {
    let verse: SharedVerse

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(
            activityItems: [VerseActivityItem(verse)], applicationActivities: nil)
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
