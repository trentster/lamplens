import SwiftUI

extension View {
    /// A floating card's background: the theme's own paper, solid, so the page never shows through
    /// the words on it. A hairline border and a soft shadow do the work the material's blur used to
    /// do, standing the card off the page instead of letting the verse read through it.
    func solidCard<S: Shape>(in shape: S, theme: Theme) -> some View {
        background(Color(theme.paper), in: shape)
            .overlay(shape.stroke(Color(theme.border), lineWidth: 0.5))
            .shadow(color: .black.opacity(theme.isDark ? 0.3 : 0.08), radius: 12, y: 4)
    }

    /// The design's glass: Liquid Glass from iOS 26, the system material before it. The toolbar keeps
    /// its material — the paper drawn behind it is what stops the page showing between the buttons.
    @ViewBuilder
    func glass<S: Shape>(in shape: S, theme: Theme, interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
            if #available(iOS 26, *) {
                self.glassEffect(interactive ? .regular.interactive() : .regular, in: shape)
            } else {
                materialGlass(in: shape, theme: theme)
            }
        #else
            materialGlass(in: shape, theme: theme)
        #endif
    }

    private func materialGlass<S: Shape>(in shape: S, theme: Theme) -> some View {
        background(.regularMaterial, in: shape)
            .overlay(shape.stroke(Color(theme.border), lineWidth: 0.5))
            .shadow(color: .black.opacity(theme.isDark ? 0.3 : 0.08), radius: 12, y: 4)
    }
}

/// Sheets sit on the theme's paper in every theme, not the system's translucent background, so a
/// half-height card has an opaque page under it rather than the verse it was opened from.
struct SheetChrome: ViewModifier {
    let theme: Theme

    func body(content: Content) -> some View {
        content
            .tint(Color(theme.accent))
            .scrollContentBackground(.hidden)
            .background(Color(theme.paper))
            .presentationBackground(Color(theme.paper))
    }
}

extension View {
    func sheetChrome(_ theme: Theme) -> some View { modifier(SheetChrome(theme: theme)) }

    /// A list on the sheet's own paper. `.sheetChrome` sets the sheet's background, but a list inside
    /// the sheet's NavigationStack draws the system's grouped background over it — white in light and
    /// sepia, near-black in dark — so the hide has to happen on the list itself.
    func paperList(_ theme: Theme) -> some View { modifier(PaperList(theme: theme)) }

    /// For pushed pages whose content is a ScrollView rather than a List: same paper, same bar.
    func paperPage(_ theme: Theme) -> some View { modifier(PaperPage(theme: theme)) }
}

struct PaperPage: ViewModifier {
    let theme: Theme

    func body(content: Content) -> some View {
        content
            .background(Color(theme.paper))
            .toolbarBackground(Color(theme.paper), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

struct PaperList: ViewModifier {
    let theme: Theme

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(Color(theme.paper))
            .toolbarBackground(Color(theme.paper), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }
}

/// Literata for verse text in lists, scaled with Dynamic Type.
extension Font {
    static func reading(_ size: CGFloat, italic: Bool = false, relativeTo style: UIFont.TextStyle = .body) -> Font {
        let scaled = UIFontMetrics(forTextStyle: style).scaledValue(for: size)
        return Font(Fonts.literata(scaled, italic: italic) as CTFont)
    }
}
