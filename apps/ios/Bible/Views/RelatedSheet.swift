import SwiftUI

/// The verses the reading tradition links to this one, best-voted first, with the data's credit at
/// the foot — the same order and the same credit as the card on the Mac. Tapping one shows it where
/// it is; only "Go to verse" leaves the sheet, so a tap can never lose the reader's place by accident.
struct RelatedSheet: View {
    @Environment(Store.self) private var store
    @Environment(\.dismiss) private var dismiss
    let ref: VerseRef
    let theme: Theme
    /// Which verse is showing its words. One at a time, so the list stays a list.
    @State private var expanded: Int?

    var body: some View {
        let links = store.related(ref)
        NavigationStack {
            Group {
                if links.isEmpty {
                    ContentUnavailableView {
                        Label("No related verses", systemImage: "link")
                    } description: {
                        Text("The tradition links nothing to \(label).")
                    }
                } else {
                    List {
                        Section {
                            ForEach(Array(links.enumerated()), id: \.offset) { index, link in
                                VStack(alignment: .leading, spacing: 8) {
                                    Button {
                                        expanded = expanded == index ? nil : index
                                    } label: {
                                        row(link)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityHint(
                                        expanded == index ? "Hides the verse" : "Shows the verse here")
                                    if expanded == index {
                                        Text(words(of: link))
                                            .font(.reading(16))
                                            .foregroundStyle(Color(theme.ink))
                                            .fixedSize(horizontal: false, vertical: true)
                                        Button("Go to verse") { jump(to: link) }
                                            .font(.footnote.weight(.semibold))
                                            .buttonStyle(.borderless)
                                            .accessibilityIdentifier("goToVerse")
                                    }
                                }
                            }
                        } footer: {
                            Text(store.relatedCreditLine)
                                .font(.caption)
                                .foregroundStyle(Color(theme.ink3))
                        }
                        .listRowBackground(Color(theme.fillStrong))
                    }
                    .listStyle(.insetGrouped)
                    .paperList(theme)
                }
            }
            .navigationTitle("Related to \(label)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var label: String { rangeLabel(from: ref, to: ref) }

    private func row(_ link: RelatedLink) -> some View {
        HStack(spacing: 10) {
            Text(link.label)
                .font(.body.weight(.medium))
                .foregroundStyle(Color(theme.ink))
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color(theme.ink3))
        }
        .contentShape(Rectangle())
    }

    /// The chapter's index in the canon, or nil if this translation has no such chapter.
    private func index(of link: RelatedLink) -> Int? {
        store.chapterIndex(book: link.book, chapter: link.chapter)
    }

    private func words(of link: RelatedLink) -> String {
        guard let index = index(of: link) else { return "" }
        return store.verseWords(chapter: index, verse: Int(link.verse))
    }

    private func jump(to link: RelatedLink) {
        if let index = index(of: link) {
            store.go(to: index, verse: Int(link.verse), flash: true, origin: .related)
        }
        dismiss()
    }
}
