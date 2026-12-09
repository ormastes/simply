# Caret tool route on Simply

Firefox captured the Simply tool page at 1280×900 and 320×900 in both themes.
All four PNGs matched the independent replay byte for byte. The embedded
dark Caret Workbench image comes from the native fixture's returned HTML in
Simple PR 15698. Both the fixture and the site page leave hosted and installed
Caret execution unverified.

The route-specific accessibility probe ran twice at 1440 and 320 CSS pixels.
The runs produced byte-identical raw results for four layout checks, 24 sampled
keyboard-focus observations and four sampled contrast checks. The retained raw
files are `/home/yoon/dev/simply-caret-a11y-20261209/results.json` and
`/home/yoon/dev/simply-caret-a11y-replay-20261209/results.json`.

The coverage index now binds 390 image hashes to 182 desktop routes and 13
representative mobile routes. Only the Caret route's rows changed.
