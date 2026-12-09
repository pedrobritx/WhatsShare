# WhatsShare

- Keep app and extension compatible with macOS 15 and Apple Developer Personal Team signing. Preserve the existing target IDs and sandboxing.
- Phase 1 accepts one still image through the Share Extension and hands a local file to WhatsApp Desktop (`net.whatsapp.WhatsApp`). Use Swift, SwiftUI and AppKit.
- Keep the workflow local. Leave recipient choice and Send to WhatsApp. Avoid network integrations, UI automation in the product, and logging photo data or paths.
- Put provider handling and image preparation in `WhatsShare/PhotoTransfer` and extension UI and handoff in `WhatsShare/WhatsShareExtension`.
- Run the build and tests in the README. For transfer changes, verify with a disposable photo in Apple Photos and cancel the unsent WhatsApp preview.
