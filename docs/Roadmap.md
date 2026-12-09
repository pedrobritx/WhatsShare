# Roadmap

This is the authoritative implementation status. Do not infer completion from planned features.

| Phase | Status and next gate |
| --- | --- |
| 0 — Baseline | Xcode 27.2 parses the existing format; Debug build and seven tests pass. Development signing, embedded-binary validation and signature verification pass. Configuration and documentation inspected. Release validation remains. |
| 1 — Single image, 0.1.0 | Existing provider loader, one-image activation and Launch Services candidate implemented. Photos registration, attachment preview, closed/running/logged-out states and cancellation require manual evidence. Original-quality preparation remains a gap. |
| 2 — MVP, 0.2.0 | Deferred until single-image handoff is repeatable. Add each content type separately with tests; advertise only validated types. |
| 3 — UX, 0.3.0 | Deferred. Minimal companion setup, diagnostics and accessibility; no messaging UI. |
| 4 — Advanced, 0.4.0 | Deferred. Optional processing, cleanup improvements and English/pt-BR. |
| 5 — Privacy/reliability, 0.5.0 | Deferred dedicated review; local processing and no automatic Send remain invariants now. |
| 6 — QA, 0.9.0 | Baseline automated checks only. Expand failure, content and OS coverage after integration gate. |
| 7 — Release, 1.0.0 | Deferred. Release build, install/update/uninstall documentation, licence approval and distribution investigation required. No public binary publication authorised. |

Next: complete the disposable Photos test in Testing.md. If Launch Services fails, record the observed state and evaluate a user-operated clipboard or file-export fallback before adding capabilities. Do not move into interface polish or multi-attachment architecture first.
