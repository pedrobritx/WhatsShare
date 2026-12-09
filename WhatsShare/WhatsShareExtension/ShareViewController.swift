import AppKit
import SwiftUI

final class ShareViewController: NSViewController {
    override func loadView() {
        let host = NSHostingView(rootView: SharePanel(context: { [weak self] in self?.extensionContext }))
        host.frame.size = host.fittingSize
        preferredContentSize = host.fittingSize
        view = host
    }
}

private struct SharePanel: View {
    private enum Stage: Equatable {
        case preparing
        case opening
        case failed(String)

        var message: String {
            switch self {
            case .preparing: "Preparing the photo…"
            case .opening: "Opening WhatsApp…"
            case .failed(let message): message
            }
        }
    }

    let context: () -> NSExtensionContext?
    @State private var stage = Stage.preparing
    @State private var hasStarted = false
    @State private var transfer: Task<Void, Never>?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                if let icon = Bundle.main.image(forResource: "icon") {
                    Image(nsImage: icon)
                        .resizable()
                        .frame(width: 24, height: 24)
                        .accessibilityHidden(true)
                }
                Text("WhatsApp").font(.headline)
            }
            Text(stage.message).fixedSize(horizontal: false, vertical: true)
            HStack {
                Spacer()
                Button("Cancel", role: .cancel, action: cancel)
                    .keyboardShortcut(.cancelAction)
                    .disabled(stage == .opening)
                if case .failed = stage {
                    Button("Try Again", action: startTransfer)
                        .keyboardShortcut(.defaultAction)
                        .disabled(transfer != nil)
                }
            }
        }
        .padding(20)
        .frame(width: 360)
        .frame(minHeight: 128)
        .onAppear {
            // A view can reappear during one request; never hand off the same photo twice.
            guard !hasStarted else { return }
            hasStarted = true
            startTransfer()
        }
        .onDisappear { transfer?.cancel() }
    }

    private func startTransfer() {
        guard transfer == nil, let context = context() else { return }
        let attachments = context.inputItems
            .compactMap { $0 as? NSExtensionItem }
            .flatMap { $0.attachments ?? [] }
        guard attachments.count == 1, let provider = attachments.first else {
            stage = .failed("Select one photo in Photos and try again.")
            return
        }

        let workspace = NSWorkspace.shared
        guard let whatsapp = workspace.urlForApplication(withBundleIdentifier: "net.whatsapp.WhatsApp") else {
            stage = .failed("Install WhatsApp Desktop, then try again.")
            return
        }

        stage = .preparing
        transfer = Task {
            defer { transfer = nil }
            var file: URL?
            do {
                let prepared = try await PhotoAttachment.prepare(from: provider, in: attachmentDirectory())
                file = prepared
                try Task.checkCancellation()
                stage = .opening

                let configuration = NSWorkspace.OpenConfiguration()
                configuration.addsToRecentItems = false
                configuration.promptsUserIfNeeded = false
                try await workspace.open([prepared], withApplicationAt: whatsapp, configuration: configuration)
                context.completeRequest(returningItems: [], completionHandler: nil)
            } catch {
                if let file { try? FileManager.default.removeItem(at: file) }
                guard !Task.isCancelled else { return }
                if let photoError = error as? PhotoAttachment.PhotoError {
                    stage = .failed(photoError.localizedDescription)
                } else {
                    stage = .failed("Couldn’t open the photo in WhatsApp. Try again.")
                }
            }
        }
    }

    private func cancel() {
        transfer?.cancel()
        context()?.cancelRequest(withError: CocoaError(.userCancelled))
    }

    private func attachmentDirectory() throws -> URL {
        let directory = URL.cachesDirectory.appendingPathComponent("WhatsShareAttachments", isDirectory: true)
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)

        // Launch Services can deliver the file asynchronously. Keep recent handoffs available.
        let cutoff = Date.now.addingTimeInterval(-24 * 60 * 60)
        let previous = (try? files.contentsOfDirectory(
            at: directory, includingPropertiesForKeys: [.contentModificationDateKey]
        )) ?? []
        for file in previous {
            if let date = try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate,
               date < cutoff {
                try? files.removeItem(at: file)
            }
        }
        return directory
    }
}
