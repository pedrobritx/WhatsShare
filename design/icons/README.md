# Official WhatsShare icons

Approved artwork: 2026.12.10 (Brasília time). Figma is the source of truth.

- [WhatsShare application icon — official](https://www.figma.com/design/D0dxkmpNsrv1A2Mu3EKaiW?node-id=1-2): the original rounded green tile, white speech bubble and share arrow **with the lower tray**.
- [WhatsApp share extension icon — official](https://www.figma.com/design/D0dxkmpNsrv1A2Mu3EKaiW?node-id=1-8): the matching handset.
- [Archived arrow-only alternative](https://www.figma.com/design/D0dxkmpNsrv1A2Mu3EKaiW?node-id=12-2): retained before restoration. The Figma named-version API was unavailable, so this separate archived artboard preserves the alternative.

The SVG and 1024-pixel PNG masters in this directory are exports of the approved Figma artboards. The ten app icon catalog entries are Figma renders at each required pixel size (16–1024), including @2x. The extension icon.icns contains PNG representations at the corresponding resolutions. PNG dimensions and RGBA format were checked before committing; the ICNS chunk lengths were checked during assembly. A macOS build, native iconutil inspection, and visual installation smoke test remain required.

For changes, update Figma first, preserve timestamped history, and export the approved artwork again. Do not substitute a hand-drawn or generated approximation. The optional local Swift script regenerates both asset sets by downsampling the master PNGs using macOS tools; it is not a substitute for a new Figma approval and may differ slightly from individually rendered sizes.

Before public distribution, review WhatsApp brand usage and the independent-app disclaimer.
