# Executed source-example captures

The source-capture receipt is separate from release-qualified project proofs.
It points to immutable media under `docs/media/project-captures/<id>/<commit>/`
and never changes the project's proof state or installation availability.

The initial CMake example ran the repository's documented Hello World
configuration/build/executable flow from a clean Git archive. The command
exit was 0. The actual PTY transcript is retained as a readable copy after
CRLF normalization, ANSI-control removal and replacement of the local home
prefix with `<home>`. The raw digest identifies the locally retained original;
the published digest identifies the sanitized transcript. The dark themed
image is a Firefox rendering of the final contiguous 12 transcript lines,
not an image of a GUI or a release SDK. The archived HTML-as-text template
and stylesheet permit reconstruction without introducing a site route.

A successful source example can be displayed even if a package or release
proof is missing. Invalid metadata or a missing/mismatched media file rejects
the capture; no release status is promoted. The renderer verifies retained
asset digests, not the truth of the upstream execution itself.
