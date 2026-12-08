# Simply project-route visual evidence — 2026-12-08

The actual Firefox 162.0 headless site render was captured from source
revision 5a646fc and the generated static site bytes identified by
[test/site_visual_baseline_2026-12-08/site-visual-receipt.sdn](../../test/site_visual_baseline_2026-12-08/site-visual-receipt.sdn).
Noto Sans system-ui font identity was observed on the capture host. The
runner uses separate profiles and light/dark GTK/system preferences.
The first explicit dark preference alone produced a light screenshot;
the verified dark run uses the system-dark preference and GTK dark theme.

- Desktop 1280×900: home, aggregate projects, all 21 project details in
  light and dark (46 captures).
- Mobile 320×900: home, aggregate, Simple, IDE and private LLM CLI tools in
  light and dark (10 captures).
- All 56 images' PNG dimensions, media digests, corresponding HTML digests
  and distinct paired theme outputs were checked. Representative detail
  views were visually inspected at mobile and desktop widths.

These are **site** baseline screenshots, not actual themed product workflow
captures, and do not certify installation, application behavior, keyboard
navigation, full-page overflow, WCAG contrast or every viewport. Keep the
separate installed tool inventory and product-receipt acceptance gates open.
The snapshots are outside docs so they cannot appear as verified product
media. The comparison workflow still needs a pinned browser/font environment
and a reviewed image-diff policy before P4 is complete.
