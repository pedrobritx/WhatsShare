# WhatsShare

WhatsShare is an unofficial, local macOS utility by BRITX Studio. The current proof of concept accepts one photo and requests that WhatsApp Desktop open a prepared JPEG. End-to-end attachment delivery remains subject to the manual validation in [Testing](docs/Testing.md). You choose the recipient, review the attachment and press **Send** yourself.

## Build and run

1. Open `WhatsShare/WhatsShare.xcodeproj` in Xcode 27.2 or later. Choose your free Apple Developer Personal Team under Signing & Capabilities for the app and the Share Extension. The checked-in team already works on the original development Mac.
2. Build and run the **WhatsShare** scheme once to register the embedded extension. Install and link the official WhatsApp Desktop app.
3. If needed, enable **WhatsShare** in System Settings → General → Login Items & Extensions → Sharing.

## Try the handoff

Open the intended chat in WhatsApp. In Apple Photos, select one locally available still photo, then choose **Share → WhatsShare → Open in WhatsApp**. Review the attachment preview in WhatsApp. For a smoke test, use a disposable image and cancel the preview after confirming it appears.

The extension produces an orientation-correct JPEG (up to 4,096 pixels on the longest edge) without copying source metadata. It hands the file to the official WhatsApp app through macOS Launch Services. The original stays in Photos. WhatsShare processes the image locally and uses no network, clipboard, or Accessibility access. A successful handoff leaves the JPEG in the extension’s local cache so WhatsApp can read it. Subsequent shares remove copies older than 24 hours.

## Checks

```sh
xcodebuild -project WhatsShare/WhatsShare.xcodeproj -scheme WhatsShare \
  -destination 'platform=macOS' -derivedDataPath build/DerivedData build
xcodebuild -project WhatsShare/WhatsShare.xcodeproj -scheme WhatsShare \
  -destination 'platform=macOS' -derivedDataPath build/DerivedData \
  -parallel-testing-enabled NO test
```

The automated tests cover photo preparation. Use the Photos smoke test to verify the handoff against the installed WhatsApp version.

## Project status

Version 0.1.0 is a proof of concept, not a release. Original-quality transfer, multiple attachments and other content types are not implemented. The current JPEG conversion can reduce quality and removes source metadata. Cleanup runs on subsequent shares; copies can remain longer than 24 hours if no further share occurs.

See [Roadmap](docs/Roadmap.md), [Architecture](docs/Architecture.md), [Decisions](docs/Decisions.md) and [Testing](docs/Testing.md) for continuation details. Licence remains undecided; no public binary release is approved.
