# Installation and distribution

## Current package: 0.1.0, personal development

Run `bash scripts/package-local.sh` at repository root with Xcode 27.2 and working development signing. The script creates a universal Apple Silicon/Intel Release ZIP under `build/packages`, with a portable SHA-256 checksum. It verifies signatures, bundle IDs, minimum macOS 15, sandbox permissions, hardened runtime, image-only activation and icon resources. It rejects debug permissions or unexpected entitlements. No upload, system setting changes or signing material export occurs.

The script uses explicit generated sandbox entitlements and disables development entitlement injection only for its Release command. Debug builds retain normal Xcode debugging. The package retains the existing Personal Team and bundle IDs; it is not Developer ID-signed or notarized. Gatekeeper rejected the assessed package. Another-Mac installation and Intel/macOS 15 runtime behaviour remain unverified.

The ZIP is for local development use. It is not ready to publish as a general-user installer. A valid development signature or a checksum does not establish notarization, safety, or portability to other Macs.

## Install on this development Mac

1. Quit WhatsShare and close any active sharing panel. Expand the ZIP and move WhatsShare.app to `~/Applications` or `/Applications` using Finder. Keep one installed copy where practical, to avoid confusing extension registration.
2. Open WhatsShare once. macOS registers the embedded extension; if necessary enable its **WhatsApp** entry under General → Login Items & Extensions → Sharing. macOS 15 may present the settings differently; that version has not been tested.
3. Install the official WhatsApp Desktop app and sign in yourself. Open a test chat and share a disposable still photo from Photos. Check the preview, then cancel it.

Do not remove quarantine, disable Gatekeeper/SIP, or grant Full Disk Access to force installation. A blocked downloaded development build is a distribution limitation, not a request for more permissions.

## Another Mac today

Download the source, open `WhatsShare/WhatsShare.xcodeproj` in Xcode 27.2, and select a working development team for **both** production targets under Signing & Capabilities. Keep their bundle IDs and sandboxing. Build and run the WhatsShare scheme, then follow the setup above. The recipient Mac needs compatible macOS and WhatsApp; a phone/iPad cannot run this macOS extension. Do not assume copying the current developer-signed ZIP to another Mac works.

## Updating and uninstalling

For a local update, quit WhatsShare, finish/cancel active shares, and replace the existing app at the same location. Keep the bundle IDs stable, launch once and repeat the disposable-photo check. Replacement and extension refresh after update are not yet manually verified. If the old label/icon remains, quit and reopen Photos and recheck Sharing settings; macOS can cache extension metadata.

To uninstall, quit the app and remove WhatsShare.app in Finder; its embedded extension is removed with it, though cached menu entries may persist until the source app restarts. Uninstalling does not promise immediate deletion of sandbox caches. Prepared JPEGs live in the extension container's `Library/Caches/WhatsShareAttachments`; delete only this app-owned folder after closing previews if manual cache removal is required. No global cleanup or privileged uninstall script is supplied.

## Future GitHub Release

GitHub can host a ZIP or DMG and checksums; it does not sign, notarize or approve an app. A normal external download should use Developer ID Application signing for the app and extension, hardened runtime, Apple notarization and a stapled ticket. Developer ID certificates require Apple Developer Program membership. See [Apple's Developer ID guidance](https://developer.apple.com/developer-id/) and [notarization requirements](https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution).

Before public publication: obtain approval for any paid membership, decide the software licence, resolve redistribution/brand-use rights for the WhatsApp extension icon, validate the new automatic handoff and clean-Mac installation, sign/notarize, and test the downloaded quarantined artifact under Gatekeeper. Then prepare a GitHub prerelease with supported types, macOS minimum, known limitations, setup/privacy instructions and checksum. No paid membership, public binary release or final licence is created by the local packaging script.
