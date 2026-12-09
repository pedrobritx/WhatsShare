# Testing

## Baseline — 2026-12-09

Environment: Xcode 27.2 (27B52), macOS 27.2.1 (26B131), installed WhatsApp Desktop 26.47.73. Existing baseline commit: `6c17eb8`; initial commit: `870943d`.

- Xcode BuildProject: passed, no reported errors; app and embedded extension built.
- Build log confirms Apple Development signing and embedded-binary validation. After tests, `codesign --verify --deep --strict` passed. Both inspected binaries contain sandbox and user-selected read-only entitlements, plus debug/test allowances (including temporary root read access and testmanager Mach services). These test products do not establish Release entitlements; inspect a fresh Release build before distribution.
- Xcode RunAllTests, WhatsShare scheme: 7 passed, 0 failed or skipped. Five Swift Testing checks cover file/data/legacy URL input, orientation and invalid input cleanup. Two template UI checks cover launch and launch measurement; they do not validate sharing.
- `xcodebuild -list` parsed targets and both shared schemes. The restricted command environment emitted simulator-service diagnostics; IDE build and test operations succeeded.
- macOS 15 runtime and Intel compatibility: unverified. Deployment setting alone is not runtime validation.

Use README commands from repository root for command-line builds and tests, or the equivalent Build/Test actions on the WhatsShare scheme in Xcode.

## Required manual integration gate

Use a disposable still photo, never personal data in test fixtures. Run the main app once, enable its WhatsApp action in Sharing settings if necessary, and authenticate WhatsApp yourself. Open an intended test chat. From Photos choose Share → WhatsApp. Verify the correct image appears in an unsent attachment preview without an extra WhatsShare confirmation, then cancel that preview. Do not press Send.

Record date, macOS and WhatsApp versions, source, WhatsApp initial state, visible outcome and cancellation result. Do not record recipients, message contents or photo paths.

| Scenario | Result |
| --- | --- |
| Original WhatsShare entry and one-image handoff | User reported “it worked” on the original confirmation-based build; exact app state/cancellation not separately recorded |
| New WhatsApp label/icon and automatic handoff | Build/resource checks pass; new Photos UI smoke test pending |
| WhatsApp initially closed | Awaiting manual test |
| No conversation selected / existing conversation | Awaiting manual test |
| Logged out | Awaiting manual test |
| Missing WhatsApp / permissions | Awaiting manual test; error branch exists for missing app |
| Cancel during preparation / cancel preview | Awaiting manual test |
| Large, unsupported, animated and repeated inputs | Awaiting validation; not advertised |

No end-to-end scenario is marked passed based on unit tests or an NSWorkspace success response. User recipient selection and confirmation are required to complete this gate.

## Package validation — 2026-12-09

- Updated Debug build: passed through Xcode BuildProject after the IDE reopened. Seven tests also passed earlier on the same updated Swift source; packaging-only edits do not change that source.
- Universal Release: passed via `scripts/package-local.sh`; both app and extension contain arm64/x86_64, stable IDs, macOS 15 minimum, hardened runtime and valid deep/strict signatures.
- Release entitlement allowlist: passed. Sandbox and user-selected read-only permissions remain; no debugger, temporary root access, network or automation grant is included.
- ZIP extraction and re-verification: passed, including both icon resources, WhatsApp extension display name and single-image activation. Portable SHA-256 manifest generated.
- Gatekeeper assessment: rejected outside the command sandbox. This is not a notarized distributable. The first restricted assessment returned a Code Signing subsystem error and is not the recorded result.
- Local installation, actual new Share menu appearance/automatic start, downloaded-package acceptance, other Macs and Intel/macOS 15 runtime: not claimed as tested.
