# Decisions

## Provisional image handoff

Retain the existing NSWorkspace file-opening proof of concept until its real behaviour is validated. Discover only `net.whatsapp.WhatsApp`; ask Launch Services to open a prepared local JPEG. Apple documents this as opening URLs in an app, not confirmation that WhatsApp has attached the image. Never treat completion as delivery or sending.

The installed WhatsApp version inspected on 2026-12-09 is 26.47.73. Its presence is not an integration test. No documented WhatsApp attachment API has been established in this audit. URL schemes, clipboard, Apple Events and Accessibility are not implemented or validated alternatives. Do not add speculative automation while the existing candidate awaits testing.

## Signing and process boundaries

Preserve the existing Personal Team configuration and sandbox. The successful local build establishes the current configuration works on this machine, not that paid distribution capabilities are available. No App Groups, new entitlements or privileged helper are required by this candidate. Distribution and licence decisions remain deferred.

## Image preparation and retention

Existing preparation converts to orientation-correct JPEG at quality 0.92, capped at 4096 pixels. This is a compatibility experiment, not original-quality support. Original bytes and filename are not preserved. Resolve this gap after establishing the handoff baseline.

Provider temporary files are consumed inside their callback. Prepared UUID-named files stay in the extension cache after a successful opening request so WhatsApp can read them asynchronously. Failed preparation/opening removes its output. Later shares opportunistically remove files older than 24 hours; inactivity and extension termination can prolong retention. This does not yet satisfy final release cleanup requirements.

No clipboard writes, network calls, Accessibility, recipient discovery or Send automation are used. User review stays in WhatsApp.
