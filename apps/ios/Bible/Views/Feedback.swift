import MessageUI
import SwiftUI
import UIKit

/// Settings → About → Send feedback: an email to the developer, written in Apple's own mail screen
/// and sent from the reader's own Mail. The app itself sends nothing and opens no connection, so
/// "never goes online" stays true. App Review guideline 1.5 asks for an easy way to make contact
/// from inside the app as well as from the support page; this is it, and it is the only one.
enum Feedback {
    static let address = "support@lamplens.app"
    static let subject = "Lamplens feedback"

    /// The message the reader starts from: a line saying what to write, room under it, then the
    /// three facts that answer "which build is this?" without a reply having to ask. The reader sees
    /// all of it before sending and can delete any of it.
    static var body: String {
        let device = UIDevice.current
        return """
        Tell us what happened, or what you’d like to see:



        Lamplens \(SettingsView.version) · \(modelName) · \(device.systemName) \(device.systemVersion)
        """
    }

    /// The name a reader recognises, from Apple's identifier: "iPhone 13 mini". Unknown phones fall
    /// back to the identifier, so a new model still says something useful rather than nothing.
    static var modelName: String { names[model] ?? model }

    /// Apple's identifiers from the iPhone XS on, which is as far back as iOS 17 reaches. Network
    /// variants are folded into their model: nobody's phone is called the GSM one.
    private static let names: [String: String] = [
        "iPhone11,2": "iPhone XS",
        "iPhone11,4": "iPhone XS Max",
        "iPhone11,6": "iPhone XS Max",
        "iPhone11,8": "iPhone XR",
        "iPhone12,1": "iPhone 11",
        "iPhone12,3": "iPhone 11 Pro",
        "iPhone12,5": "iPhone 11 Pro Max",
        "iPhone12,8": "iPhone SE (2020)",
        "iPhone13,1": "iPhone 12 mini",
        "iPhone13,2": "iPhone 12",
        "iPhone13,3": "iPhone 12 Pro",
        "iPhone13,4": "iPhone 12 Pro Max",
        "iPhone14,2": "iPhone 13 Pro",
        "iPhone14,3": "iPhone 13 Pro Max",
        "iPhone14,4": "iPhone 13 mini",
        "iPhone14,5": "iPhone 13",
        "iPhone14,6": "iPhone SE (3rd generation)",
        "iPhone14,7": "iPhone 14",
        "iPhone14,8": "iPhone 14 Plus",
        "iPhone15,2": "iPhone 14 Pro",
        "iPhone15,3": "iPhone 14 Pro Max",
        "iPhone15,4": "iPhone 15",
        "iPhone15,5": "iPhone 15 Plus",
        "iPhone16,1": "iPhone 15 Pro",
        "iPhone16,2": "iPhone 15 Pro Max",
        "iPhone17,1": "iPhone 16 Pro",
        "iPhone17,2": "iPhone 16 Pro Max",
        "iPhone17,3": "iPhone 16",
        "iPhone17,4": "iPhone 16 Plus",
        "iPhone17,5": "iPhone 16e",
        "iPhone18,1": "iPhone 17 Pro",
        "iPhone18,2": "iPhone 17 Pro Max",
        "iPhone18,3": "iPhone 17",
        "iPhone18,4": "iPhone Air",
        "iPhone18,5": "iPhone 17e",
        "iPhone19,2": "iPhone 18 Pro",
        "iPhone19,3": "iPhone 18 Pro Max",
        "iPhone19,7": "iPhone 18 Pro Max",
    ]

    /// Apple's own identifier for the model, such as "iPhone16,1", for when a name is not known.
    static var model: String {
        if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] {
            return simulated
        }
        var info = utsname()
        uname(&info)
        return withUnsafeBytes(of: &info.machine) { raw in
            String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self)
        }
    }

    /// False when this phone has no Mail account set up: then the row offers the address to copy.
    static var canCompose: Bool { MFMailComposeViewController.canSendMail() }
}

/// Apple's mail screen, addressed and filled in. Sending, saving a draft or cancelling all close it.
struct FeedbackMail: UIViewControllerRepresentable {
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.mailComposeDelegate = context.coordinator
        mail.setToRecipients([Feedback.address])
        mail.setSubject(Feedback.subject)
        mail.setMessageBody(Feedback.body, isHTML: false)
        return mail
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        @Binding var isPresented: Bool

        init(isPresented: Binding<Bool>) { _isPresented = isPresented }

        func mailComposeController(
            _ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult,
            error: Error?
        ) {
            isPresented = false
        }
    }
}
