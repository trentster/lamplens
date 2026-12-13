import SwiftUI

/// The way back after a jump from Related, a search hit or a mark: one tap returns to exactly where
/// the reader was. It goes once they read on in the new place, because then the place left behind is
/// the place they were going anyway. One level only; there is no stack behind it.
struct BackPill: View {
    @Environment(Store.self) private var store
    let theme: Theme

    private var label: String {
        guard let back = store.cameFrom else { return "" }
        return "← Back to \(chapterLabel(index: UInt16(clamping: back.chapter)))"
    }

    var body: some View {
        if store.cameFrom != nil {
            Button {
                store.returnToCameFrom()
            } label: {
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color(theme.ink))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .solidCard(in: Capsule(), theme: theme)
            }
            .accessibilityIdentifier("backToCameFrom")
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
