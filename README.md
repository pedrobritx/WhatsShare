# WhatsShare

WhatsShare is an unofficial, local macOS utility by BRITX Studio. Version 0.1.0 accepts one photo and opens a prepared JPEG in WhatsApp Desktop. The original handoff was confirmed by the developer's manual Photos test; see [Testing](docs/Testing.md) for the remaining checks. You choose the recipient, review the attachment and press **Send** yourself.

## Build and run

1. Open `WhatsShare/WhatsShare.xcodeproj` in Xcode 27.2 or later. Choose your free Apple Developer Personal Team under Signing & Capabilities for the app and the Share Extension. The checked-in team already works on the original development Mac.
2. Build and run the **WhatsShare** scheme once to register the embedded extension. Install and link the official WhatsApp Desktop app.
3. If needed, enable the **WhatsApp** sharing action supplied by WhatsShare in System Settings → General → Login Items & Extensions → Sharing. The companion application remains named WhatsShare.

## Try the handoff

Open the intended chat in WhatsApp. In Apple Photos, select one locally available still photo, then choose **Share → WhatsApp**. Preparation starts immediately; no extra confirmation is required in WhatsShare. Review the attachment preview in WhatsApp. For a smoke test, use a disposable image and cancel the preview after confirming it appears. Never rely on an undo-send feature: WhatsShare leaves the final Send action to you.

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

Version 0.1.0 is available as a local development package, not a notarized public installer. Original-quality transfer, multiple attachments and other content types are not implemented. The current JPEG conversion can reduce quality and removes source metadata. Cleanup runs on subsequent shares; copies can remain longer than 24 hours if no further share occurs.

See [Roadmap](docs/Roadmap.md), [Architecture](docs/Architecture.md), [Decisions](docs/Decisions.md) and [Testing](docs/Testing.md) for continuation details. Licence remains undecided; no public binary release is approved.

## Package and install

Run `bash scripts/package-local.sh` from the repository root. This builds a universal Release app, verifies its sandbox and signatures, then creates `build/packages/WhatsShare-0.1.0-local-universal.zip` and its SHA-256 checksum. It does not upload anything. Build outputs stay ignored by Git.

The free Personal Team package is development-signed and not notarized. Gatekeeper rejected the assessed build on this Mac, so it is not a general-user download. For another Mac, build from source with Xcode and that Mac's configured development signing. See [Distribution](docs/Distribution.md) for installation, updates, uninstalling and the requirements for a future GitHub Release. [Security review](docs/Security.md) and [Privacy](docs/Privacy.md) describe the current checks and limits.
