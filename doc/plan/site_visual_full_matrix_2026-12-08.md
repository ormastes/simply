# Full source-catalog site visual matrix

Captured with actual Firefox 162.0 from revision 4dc00d8fdeae4044bfb162fd8bab87ddc80a21d5.
The full [receipt](../../test/site_visual_baseline_2026-12-08_full/site-visual-receipt.sdn)
binds the exact stylesheet and system font bytes and the HTML and PNG digest
of every screenshot. All PNGs are retained outside the served docs directory.

- 182 desktop pages × 2 themes = 364 captures.
- 9 representative mobile pages × 2 themes = 18 captures.
- Total 382. Every actual PNG dimension and hash matched the receipt; all
  corresponding HTML hashes matched the captured source, and each paired
  light/dark image digest was distinct. The representative mobile tool
  detail was visually inspected and displays the source-only status.

The new comparator accepts equivalent captures only with the same browser,
font, stylesheet, route, viewport, HTML and image identities. A changed
input or pixel result requires explicit review. Portable negative tests
check byte corruption, duplicate receipt rows and environment mismatch.
The independent full Firefox replay ran on revision 3918b2bde89567a327a261a542dcd55db1d31cd0.
Its [replay receipt](../../test/site_visual_baseline_2026-12-08_full/replay-receipt.sdn)
records a distinct capture time; the corresponding image bytes matched the saved
baseline in every row. Comparator exit 0:
`PASS: 382 equivalent site captures match exact baseline bytes`.
The identical media is represented by the original baseline files rather
than duplicated. This proves repeatability for the observed pinned browser,
font and page inputs, not other browser/OS configurations.

Pinned CI provisioning, full-page WCAG/keyboard/overflow and real product
captures remain open. No runtime or install qualification is inferred.
