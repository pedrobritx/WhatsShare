# WhatsShare

WhatsShare adds a Share action to Apple Photos on macOS 15 or later. It opens one photo as an attachment in WhatsApp Desktop. You review it and press **Send** in WhatsApp when ready.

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
