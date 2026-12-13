import SwiftUI

/// The way back after a jump from Related, a search hit or a mark: one tap returns to exactly where
/// the reader was. It goes once they read on in the new place, because then the place left behind is
/// the place they were going anyway. One level only; there is no stack behind it.
struct BackPill: View {
    @Environment(Store.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let theme: Theme

    private var label: String {
        guard let back = store.cameFrom else { return "" }
        return "← Back to \(chapterLabel(index: UInt16(clamping: back.chapter)))"
    }

    /// A short slide up with a fade, so it is noticed without moving the page. With Reduce Motion
    /// it only fades.
    private var appearing: AnyTransition {
        reduceMotion
            ? .opacity
            : .asymmetric(
                insertion: .offset(y: 10).combined(with: .opacity),
                removal: .opacity)
    }

    var body: some View {
        if store.cameFrom != nil {
            Button {
                store.returnToCameFrom()
            } label: {
                Text(label)
                    .font(.subheadline.weight(.semibold))
                    // `onAccent`, not white: the accent is a light blue in the dark theme, and white
                    // on it was the weakest text on the screen. This is the pair the listening bar's
                    // play button already uses.
                    .foregroundStyle(Color(theme.onAccent))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 11)
                    // Solid accent with white text, the strongest thing on the page while it is up:
                    // a card in the page's own colours was too easy to miss.
                    .background(Color(theme.accent), in: Capsule())
                    .shadow(color: .black.opacity(0.18), radius: 10, x: 0, y: 5)
            }
            .accessibilityIdentifier("backToCameFrom")
            .transition(appearing)
        }
    }
}
