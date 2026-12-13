import SwiftUI
#if canImport(MessageUI)
import MessageUI
#endif

struct ReportProblemView: View {
    @Environment(FeedbackStore.self) private var feedback
    @Environment(\.openURL) private var openURL

    @State private var isComposing = false
    @State private var didSend = false

    var body: some View {
        @Bindable var feedback = feedback

        Form {
            Section("What Kind of Problem?") {
                Picker("Category", selection: $feedback.report.category) {
                    ForEach(ProblemReport.Category.allCases) { category in
                        Label {
                            Text(category.title)
                        } icon: {
                            Image(systemName: category.systemImage)
                        }
                        .tag(category)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section {
                TextEditor(text: $feedback.report.message)
                    .frame(minHeight: 150)
                    .overlay(alignment: .topLeading) {
                        if feedback.report.message.isEmpty {
                            Text("What happened, and what did you expect instead?\n\nFor example: I tapped an actor in Dune and their page stayed empty.")
                                .foregroundStyle(.tertiary)
                                .padding(.top, 8)
                                .padding(.leading, 5)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .accessibilityLabel("Description")
                    .accessibilityHint("Describe what happened and what you expected")
                    .accessibilityIdentifier("report.message")
            } header: {
                Text("Description")
            }

            if let screenshot = feedback.screenshot, let image = Image(data: screenshot) {
                Section {
                    Toggle("Attach Screenshot", isOn: $feedback.report.includesScreenshot)
                        .accessibilityIdentifier("report.screenshotToggle")
                    if feedback.report.includesScreenshot {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)
                            .clipShape(.rect(cornerRadius: 12))
                            .frame(maxWidth: .infinity)
                            .accessibilityLabel("Screenshot of the screen you were on")
                    }
                } footer: {
                    Text("A picture of the screen you were on before you opened this page.")
                }
            }

            Section {
                ForEach(feedback.diagnostics.rows, id: \.value) { row in
                    LabeledContent {
                        Text(verbatim: row.value)
                    } label: {
                        Text(row.label)
                    }
                }
            } header: {
                Text("Included Automatically")
            } footer: {
                Text("This helps track down the problem faster. Your API key and favorites are never included.")
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Report a Problem")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Open Mail", systemImage: "envelope", action: send)
                    .disabled(!feedback.report.canSend)
                    .accessibilityIdentifier("report.openMail")
            }
        }
        #if canImport(MessageUI)
        .sheet(isPresented: $isComposing) {
            MailComposeView(
                recipient: feedback.recipient,
                subject: feedback.report.subject(),
                body: feedback.report.body(diagnostics: feedback.diagnostics),
                attachment: feedback.attachment
            ) { result in
                isComposing = false
                if result == .sent {
                    feedback.didSend()
                    didSend = true
                }
            }
            .ignoresSafeArea()
        }
        #endif
        .alert("Thanks for the Report", isPresented: $didSend) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your message is on its way.")
        }
    }

    private func send() {
        #if canImport(MessageUI)
        if MFMailComposeViewController.canSendMail() {
            isComposing = true
            return
        }
        #elseif os(macOS)
        if MacMailComposer.compose(
            to: feedback.recipient,
            subject: feedback.report.subject(),
            body: feedback.report.body(diagnostics: feedback.diagnostics),
            attachment: feedback.attachment
        ) {
            return
        }
        #endif
        if let url = feedback.mailtoURL {
            openURL(url)
        }
    }
}

#if canImport(MessageUI)
struct MailComposeView: UIViewControllerRepresentable {
    let recipient: String
    let subject: String
    let body: String
    let attachment: Data?
    let onFinish: (MFMailComposeResult) -> Void

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controller = MFMailComposeViewController()
        controller.mailComposeDelegate = context.coordinator
        controller.setToRecipients([recipient])
        controller.setSubject(subject)
        controller.setMessageBody(body, isHTML: false)
        if let attachment {
            controller.addAttachmentData(attachment, mimeType: "image/jpeg", fileName: "Screenshot.jpg")
        }
        return controller
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFinish: onFinish)
    }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let onFinish: (MFMailComposeResult) -> Void

        init(onFinish: @escaping (MFMailComposeResult) -> Void) {
            self.onFinish = onFinish
        }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: (any Error)?) {
            onFinish(result)
        }
    }
}
#endif

#if os(macOS)
enum MacMailComposer {
    static func compose(to recipient: String, subject: String, body: String, attachment: Data?) -> Bool {
        guard let service = NSSharingService(named: .composeEmail) else { return false }
        service.recipients = [recipient]
        service.subject = subject
        var items: [Any] = [body]
        if let attachment {
            let url = FileManager.default.temporaryDirectory.appending(path: "Screenshot.jpg")
            if (try? attachment.write(to: url)) != nil {
                items.append(url)
            }
        }
        guard service.canPerform(withItems: items) else { return false }
        service.perform(withItems: items)
        return true
    }
}
#endif

extension Image {
    init?(data: Data) {
        #if canImport(UIKit)
        guard let image = UIImage(data: data) else { return nil }
        self.init(uiImage: image)
        #elseif canImport(AppKit)
        guard let image = NSImage(data: data) else { return nil }
        self.init(nsImage: image)
        #else
        return nil
        #endif
    }
}

#Preview(traits: .mockData) {
    NavigationStack {
        ReportProblemView()
    }
}
