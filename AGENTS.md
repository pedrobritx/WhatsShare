# WhatsShare

- Keep app and extension compatible with macOS 15 and Apple Developer Personal Team signing. Preserve the existing target IDs and sandboxing.
- Phase 1 accepts one still image through the Share Extension and hands a local file to WhatsApp Desktop (`net.whatsapp.WhatsApp`). Use Swift, SwiftUI and AppKit.
- Keep the workflow local. Leave recipient choice and Send to WhatsApp. Avoid network integrations, UI automation in the product, and logging photo data or paths.
- Put provider handling and image preparation in `WhatsShare/PhotoTransfer` and extension UI and handoff in `WhatsShare/WhatsShareExtension`.
- Run the build and tests in the README. For transfer changes, verify with a disposable photo in Apple Photos and cancel the unsent WhatsApp preview.
- Build/test commands are maintained in README.md; run them from repository root or use equivalent Xcode Build/Test on the WhatsShare scheme. Use Swift Testing for unit tests and XCUIAutomation for UI tests.
- docs/Roadmap.md is the authoritative status; record integration decisions in docs/Decisions.md and actual results in docs/Testing.md. Never equate an opening request with a delivered attachment.
- Preserve the Xcode 27.2 project.xcproj format, target membership and shared schemes. Do not add dependencies or capabilities speculatively.
- Work in scoped branches, commit validated milestones and push development changes. Do not publish binaries, select a licence or merge unfinished work into main without approval.
- Keep inspection targeted, reuse these documents for continuity, and avoid repeated builds or UI polish before the handoff gate. Done means automated checks pass and relevant manual outcomes are recorded honestly.
