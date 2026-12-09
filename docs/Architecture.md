# Architecture

The SwiftUI companion app registers an embedded AppKit Share Extension. The extension hosts a minimal SwiftUI panel and performs the handoff itself; there is no extension-to-app IPC.

- `WhatsShare/PhotoTransfer/PhotoAttachment.swift`: NSItemProvider file, data and legacy URL loading; ImageIO orientation and JPEG preparation. Compiled into extension and unit tests.
- `WhatsShare/WhatsShareExtension/ShareViewController.swift`: input count validation, WhatsApp discovery, cache retention, cancellation, UI and Launch Services request.
- `WhatsShare/WhatsShareExtension/Info.plist`: image activation rule, maximum count one. Runtime validation also rejects multiple attachments.
- `WhatsShare/WhatsShare`: companion app. It does not implement messaging.

Both production targets retain automatic signing, sandboxing, hardened runtime and macOS 15.0 deployment. Bundle identifiers are `studio.britx.WhatsShare` and `studio.britx.WhatsShare.WhatsShareExtension`. No source entitlement files or App Group communication are used. Build settings generate signing entitlements; `REGISTER_APP_GROUPS` alone does not establish an App Group capability.

Xcode 27.2 reads this repository's `project.xcproj` format successfully. Do not replace it with an assumed `project.pbxproj` or recreate targets. Shared schemes are WhatsShare and WhatsShareExtension.
