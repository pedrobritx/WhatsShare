# Roadmap

This is the authoritative implementation status. Do not infer completion from planned features.

| Phase | Status and next gate |
| --- | --- |
| 0 — Baseline | Xcode 27.2 reads existing format; Debug build and seven tests pass. Universal local Release, signature, sandbox and package checks pass. |
| 1 — Single image, 0.1.0 | User confirmed original Photos handoff. WhatsApp label/icon and automatic start implemented; new UI smoke test and closed/logged-out/cancellation matrix remain. Original-quality preparation remains a gap. |
| 2 — MVP, 0.2.0 | Deferred until single-image handoff is repeatable. Add each content type separately with tests; advertise only validated types. |
| 3 — UX, 0.3.0 | Deferred. Minimal companion setup, diagnostics and accessibility; no messaging UI. |
| 4 — Advanced, 0.4.0 | Deferred. Optional processing, cleanup improvements and English/pt-BR. |
| 5 — Privacy/reliability, 0.5.0 | Deferred dedicated review; local processing and no automatic Send remain invariants now. |
| 6 — QA, 0.9.0 | Baseline automated checks only. Expand failure, content and OS coverage after integration gate. |
| 7 — Release, 1.0.0 | Local 0.1.0 universal package and install/update/uninstall guidance prepared. Gatekeeper rejects development-signed package. Developer ID/notarization, clean-Mac validation, licence/brand review and public-release approval remain. |

Next: complete the new automatic Photos flow in Testing.md, then test local installation and the remaining WhatsApp states. Do not advertise other content types or a public-ready installer based only on build/package success.
