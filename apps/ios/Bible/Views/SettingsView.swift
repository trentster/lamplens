import SwiftUI

/// The Mac's Settings, in the Mac's order: Reading, Read aloud, Appearance, Translations, Data,
/// About. Shortcuts is the one tab the phone leaves out, because there is no keyboard to shortcut
/// on and nothing else would be reached from it.
///
/// The labels and section names are the Mac's; the wording that has been polished on the phone is
/// left exactly as it was.
struct SettingsView: View {
    @Environment(Store.self) private var store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    /// Settings is where the theme is chosen, so the palette is resolved here rather than handed
    /// in: a palette captured when the sheet opened left the sheet on its old colours while the page
    /// behind it changed.
    private var theme: Theme { Theme.named(store.settings.appearance.resolved(scheme)) }

    /// True while any Reading setting differs from a fresh reader's, so Reset appears only when there
    /// is something to put back.
    private var readingDiffers: Bool {
        let fresh = ReaderSettings()
        let now = store.settings
        return now.textSize != fresh.textSize || now.lineSpacing != fresh.lineSpacing
            || now.redLetters != fresh.redLetters || now.verseNumbers != fresh.verseNumbers
            || now.versePerLine != fresh.versePerLine || now.headings != fresh.headings
    }
    /// Send feedback: the mail screen while it is open, or the note for a phone with no Mail account.
    @State private var mailing = false
    @State private var noMail = false

    var body: some View {
        @Bindable var store = store
        NavigationStack {
            Form {
                Section {
                    LabelledSlider(
                        title: "Text size",
                        value: $store.settings.textSize,
                        range: ReaderSettings.textSizes,
                        step: 1,
                        defaultValue: ReaderSettings().textSize,
                        shown: { "\(Int($0)) pt" },
                        spoken: { "\(Int($0)) points" })
                    LabelledSlider(
                        title: "Line spacing",
                        value: $store.settings.lineSpacing,
                        range: ReaderSettings.lineSpacings,
                        step: 0.1,
                        defaultValue: ReaderSettings().lineSpacing,
                        shown: { $0.formatted(.number.precision(.fractionLength(1))) + "×" },
                        spoken: { $0.formatted(.number.precision(.fractionLength(1))) + " times" })
                    Toggle(isOn: $store.settings.redLetters) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Red letters")
                            Text("The words Jesus spoke are shown in red.")
                                .font(.caption)
                                .foregroundStyle(Color(theme.ink2))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Toggle("Verse numbers", isOn: $store.settings.verseNumbers)
                    Toggle("One verse per line", isOn: $store.settings.versePerLine)
                    Toggle("Section headings", isOn: $store.settings.headings)
                } header: {
                    HStack {
                        Text("Reading")
                        Spacer(minLength: 8)
                        if readingDiffers {
                            Button("Reset") { store.resetReadingSettings() }
                                .font(.footnote)
                                .textCase(nil)
                                .accessibilityLabel("Reset the Reading settings")
                        }
                    }
                }
                .listRowBackground(Color(theme.fillStrong))

                Section {
                    Toggle("Whole words only", isOn: $store.settings.wholeWords)
                } header: {
                    Text("Search")
                } footer: {
                    Text("“love” won’t match “beloved”.")
                }
                .listRowBackground(Color(theme.fillStrong))

                Section("Read aloud") {
                    NavigationLink {
                        ReadAloudSettings()
                    } label: {
                        LabeledContent("Voice", value: store.speaker.voice)
                    }
                }
                .listRowBackground(Color(theme.fillStrong))

                Section("Appearance") {
                    HStack(spacing: 12) {
                        ForEach(Appearance.allCases) { appearance in
                            ThemeSwatch(
                                appearance: appearance, selected: store.settings.appearance == appearance, accent: theme
                            ) {
                                store.settings.appearance = appearance
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
                .listRowBackground(Color(theme.fillStrong))

                Section("Translations") {
                    ForEach(store.translations, id: \.id) { t in
                        Button {
                            store.settings.translation = t.id
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("\(t.abbrev) — \(t.name)")
                                        .foregroundStyle(Color(theme.ink))
                                        .fixedSize(horizontal: false, vertical: true)
                                    if let blurb = TranslationBlurb.of(t.id) {
                                        Text(blurb)
                                            .font(.caption)
                                            .foregroundStyle(Color(theme.ink2))
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                                Spacer(minLength: 0)
                                if store.settings.translation == t.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Color(theme.accent))
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityValue(store.settings.translation == t.id ? "Selected" : "")
                    }
                }
                .listRowBackground(Color(theme.fillStrong))

                Section {
                    ExportButton(
                        title: "Export as text (Markdown)", format: .markdown, file: "Lamplens notes.md")
                    ExportButton(
                        title: "Export for other apps (JSON)", format: .json, file: "Lamplens notes.json")
                } header: {
                    Text("Your notes")
                } footer: {
                    Text("Includes highlights, notes and bookmarks.")
                }
                .listRowBackground(Color(theme.fillStrong))

                Section("Lamplens") {
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About and licences", systemImage: "info.circle")
                    }
                    // The one way to reach the developer from inside the app (App Review 1.5). It
                    // looks like the row above it: a row that goes somewhere, not a tinted button.
                    Button {
                        if Feedback.canCompose { mailing = true } else { noMail = true }
                    } label: {
                        HStack {
                            Label {
                                Text("Send feedback").foregroundStyle(Color(theme.ink))
                            } icon: {
                                Image(systemName: "envelope")
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(Color(theme.ink3))
                        }
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("sendFeedback")
                }
                .listRowBackground(Color(theme.fillStrong))
            }
            .paperList(theme)
            .sheet(isPresented: $mailing) {
                FeedbackMail(isPresented: $mailing).ignoresSafeArea()
            }
            .alert("No email account on this iPhone", isPresented: $noMail) {
                Button("Copy address") { UIPasteboard.general.string = Feedback.address }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Write to \(Feedback.address) from any email app.")
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(Color(theme.accent))
        .preferredColorScheme(store.settings.appearance.resolved(scheme) == .dark ? .dark : .light)
        .presentationDetents([.medium, .large])
        .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        .presentationBackground(Color(theme.paper))
    }

    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }
}

/// Settings → Read aloud: the Mac's tab, which is the voice list and the sample buttons.
struct ReadAloudSettings: View {
    @Environment(Store.self) private var store
    @Environment(\.colorScheme) private var scheme

    private var theme: Theme { Theme.named(store.settings.appearance.resolved(scheme)) }

    private var speaker: Speaker { store.speaker }

    var body: some View {
        List {
            // The Mac's Read aloud tab opens with this switch; it will say these words once the Mac
            // follows. The bar in the margin is what shows where the voice is; "highlight" belongs
            // to the reader's own colour highlights, not to this.
            Section {
                Toggle(
                    "Margin marker",
                    isOn: Binding(
                        get: { store.settings.highlightSentence },
                        set: { store.settings.highlightSentence = $0 }))
                    .accessibilityIdentifier("highlightSentence")
            } footer: {
                Text("Marks the verse being read.")
            }
            .listRowBackground(Color(theme.fillStrong))
            // Settings are for choosing, not doing. The Mac's Read aloud tab has no Start button,
            // and since Read opens paused this one only opened a paused bar behind the sheet.
            VoiceList()
        }
        .paperList(theme)
        .navigationTitle("Read aloud")
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear { speaker.stopAudition() }
    }
}

private struct ThemeSwatch: View {
    let appearance: Appearance
    let selected: Bool
    let accent: Theme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                ZStack {
                    if appearance == .system {
                        HStack(spacing: 0) {
                            Color(Theme.light.paper)
                            Color(Theme.dark.paper)
                        }
                    } else {
                        Color(Theme.named(appearance.resolved(.light)).paper)
                    }
                    Text("Aa")
                        .font(.reading(17))
                        .foregroundStyle(appearance == .system ? Color.gray : Color(Theme.named(appearance.resolved(.light)).ink))
                }
                .frame(height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(selected ? Color(accent.accent) : Color(accent.border), lineWidth: selected ? 2.5 : 1)
                }
                Text(appearance.label)
                    .font(.caption.weight(selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Color(accent.accent) : Color(accent.ink2))
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(appearance.label) theme")
        .accessibilityIdentifier("\(appearance.label) theme")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Writes the export to a file and offers it to share or save. A write that fails says so: a row that
/// only greyed out left the reader with nothing to act on.
private struct ExportButton: View {
    @Environment(Store.self) private var store
    let title: String
    let format: ExportFormat
    let file: String
    @State private var url: URL?
    @State private var failed = false

    var body: some View {
        Group {
            if let url {
                ShareLink(item: url) { Label(title, systemImage: "square.and.arrow.up") }
            } else {
                Label(title, systemImage: "square.and.arrow.up").foregroundStyle(.secondary)
            }
        }
        .task {
            guard let text = store.export(format) else {
                failed = true
                return
            }
            let target = FileManager.default.temporaryDirectory.appendingPathComponent(file)
            do {
                try text.write(to: target, atomically: true, encoding: .utf8)
                url = target
            } catch {
                failed = true
            }
        }
        .alert("Couldn’t export", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Try again.")
        }
    }
}

/// A slider with its name and its value in view, a tick at the value a fresh reader starts with, and a
/// light catch at that value so it can be found without reading the number.
private struct LabelledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let defaultValue: Double
    /// How the value is written, and how it is said: "24 pt" and "24 points".
    let shown: (Double) -> String
    let spoken: (Double) -> String

    private var fraction: CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > 0 else { return 0 }
        return CGFloat((defaultValue - range.lowerBound) / span)
    }

    /// Catches at the default: a value within half a step of it lands on it, with a tap you can feel.
    /// Dragged past, the thumb carries on as it likes.
    private var caught: Binding<Double> {
        Binding(
            get: { value },
            set: { incoming in
                let near = abs(incoming - defaultValue) <= step / 2
                let target = near ? defaultValue : incoming
                guard target != value else { return }
                value = target
                if target == defaultValue {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                }
            })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(title)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Text(shown(value))
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            Slider(value: caught, in: range, step: step)
                .accessibilityLabel(title)
                .accessibilityValue(spoken(value))
                .overlay(alignment: .leading) {
                    // 15 pt at each end of the track is the thumb: the tick marks where the thumb
                    // sits at the default, not where a bare fraction of the width would land.
                    GeometryReader { geo in
                        Capsule()
                            .fill(Color.secondary.opacity(0.55))
                            .frame(width: 2, height: 8)
                            .offset(
                                x: 15 + max(0, geo.size.width - 30) * fraction - 1,
                                y: (geo.size.height - 8) / 2)
                    }
                    .allowsHitTesting(false)
                }
        }
        .padding(.vertical, 2)
    }
}

/// What each translation is, in the phone's words. Kept here rather than in the core: the Mac prints
/// that line its own way, prefixing the year, and would read "1901 · Close to the original wording,
/// 1901". The Mac's wording is not this batch's to change.
enum TranslationBlurb {
    static func of(_ id: String) -> String? {
        switch id {
        case "kjv": "Classic English · red-letter edition"
        case "web": "Modern English · red-letter edition"
        case "bsb": "Easy to read · section headings"
        case "asv": "Close to the original wording · 1901"
        case "ylt": "Word for word · 1898"
        case "dby": "Close to the original wording · 1890"
        case "wbs": "The KJV with updated words · 1833"
        default: nil
        }
    }
}
