# Security and packaging review — 0.1.0

Review scope: current source, build configuration, Release app and its embedded extension. This is a focused review, not a penetration test or a security certification.

- Provider input is limited to one image at activation and checked again at runtime. ImageIO validates the representation before JPEG encoding. Legacy URL handling reads only file URLs with balanced security-scoped access. No untrusted shell commands are executed by the product.
- File output uses random UUID names inside the extension's sandbox cache. Provider temporary files are read during their valid callback. The cache never stores user-provided filenames. Retention limitations are described in Privacy.md.
- WhatsApp discovery targets `net.whatsapp.WhatsApp`. The product uses NSWorkspace to request opening a local file and disables Recent Items addition. No messaging protocol, network entitlement, contacts access, clipboard write, Accessibility, recipient selection or Send automation is present.
- The Share menu selection now starts preparation. A per-view start guard prevents automatic resubmission when the panel reappears. Cancel remains during preparation; Retry appears only on failure. Final review/Send still happens in WhatsApp. No automatic sending or undo-send guarantee is introduced.
- Debug build and seven existing tests passed. Release builds include arm64 and x86_64; runtime validation on Intel/macOS 15 and another Mac is still pending.
- Default Apple Development signing initially injected `get-task-allow` into Release. The packaging command now disables base-entitlement injection and explicitly supplies only App Sandbox and user-selected read-only file access. The verifier requires sandboxing and rejects every unexpected entitlement, including debugger, network and temporary-root-access grants. Debug configuration is preserved.
- Release signatures, hardened runtime, bundle IDs, minimum OS, extension activation and icon resources passed checks for both production bundles. An extracted ZIP passed the same checks. No private signing material, test photos, build artifacts or personal recipient data are committed.
- Gatekeeper rejected this development-signed, non-notarized app in a read-only assessment. No security mechanism was disabled. This blocks treating the ZIP as a public installer; Developer ID/notarization and downloaded-artifact testing remain release gates.

The extension uses the WhatsApp icon from the official locally installed desktop application solely to identify its destination. The companion uses original WhatsShare artwork and an unofficial-integration notice. Public redistribution/brand-use rights and the project's final software licence remain unresolved and must be reviewed before publishing binaries.

Remaining reliability limits: provider loads may finish after cancellation; process termination may defer cleanup; large-file, animated-image, concurrent-share, logged-out and missing-app scenarios lack complete manual coverage. Only one still photo is advertised. The new automatic-start UI still needs its own Photos smoke test, separate from the user-confirmed earlier handoff.
