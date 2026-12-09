# Decisions

## Provisional image handoff

Use the existing NSWorkspace file-opening handoff for the single-photo proof of concept. The user confirmed the original Photos workflow worked. Discover only `net.whatsapp.WhatsApp`; ask Launch Services to open a prepared local JPEG. Apple documents this as opening URLs in an app, not confirmation that WhatsApp has attached the image. Never treat completion as delivery or sending, and do not extend that manual result to untested states or Macs.

The installed WhatsApp version inspected on 2026-12-09 is 26.47.73. Its presence is not an integration test. No documented WhatsApp attachment API has been established in this audit. URL schemes, clipboard, Apple Events and Accessibility are not implemented or validated alternatives. Do not add speculative automation while the existing candidate awaits testing.

## Signing and process boundaries

Preserve the existing Personal Team configuration and sandbox. The successful local build establishes the current configuration works on this machine, not that paid distribution capabilities are available. No App Groups, new entitlements or privileged helper are required by this candidate. Distribution and licence decisions remain deferred.

## Image preparation and retention

Existing preparation converts to orientation-correct JPEG at quality 0.92, capped at 4096 pixels. This is a compatibility experiment, not original-quality support. Original bytes and filename are not preserved. Resolve this gap after establishing the handoff baseline.

Provider temporary files are consumed inside their callback. Prepared UUID-named files stay in the extension cache after a successful opening request so WhatsApp can read them asynchronously. Failed preparation/opening removes its output. Later shares opportunistically remove files older than 24 hours; inactivity and extension termination can prolong retention. This does not yet satisfy final release cleanup requirements.

No clipboard writes, network calls, Accessibility, recipient discovery or Send automation are used. User review stays in WhatsApp.

## Streamlined action and local packaging

The user requested the Share menu label “WhatsApp,” destination icon and removal of WhatsShare's pre-handoff confirmation. Start preparation once on panel appearance; retain failure guidance, retry and preparation cancellation. Keep the main app named WhatsShare, use distinct original artwork, and disclose the unofficial integration. A new manual smoke test is required for this behaviour.

Prepare a 0.1.0 local universal Release ZIP without changing target IDs or normal Debug signing. The packaging command supplies explicit sandbox/read-only entitlements and suppresses development entitlement injection, since the default development-signed Release carried `get-task-allow`. Reject unexpected entitlements before archiving. Keep generated entitlements and packages under ignored build/; do not depend on project edits through tooling that coincided with IDE interruptions.

The ZIP passes signature and resource checks but Gatekeeper rejects it. Public GitHub binary distribution remains deferred until Developer ID signing/notarization, clean-machine validation, licence and brand-use review are resolved. See Distribution.md for the installation path and release gates.
