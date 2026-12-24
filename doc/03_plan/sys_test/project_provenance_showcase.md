# Project Provenance Showcase Test Plan

| Requirement | Evidence |
|---|---|
| REQ-PPS-001–003 | valid receipt binds project and Simple checkout identity, tracked runtime binary, explicit expiry, immutable links, and baseline line |
| REQ-PPS-004 | simulator fixtures cover valid/invalid, expired, boundary, and symlink receipt states |
| REQ-PPS-005 | generator runs offline and fails closed |
| REQ-PPS-006 | isolated Git repos test strict/pre-commit guards and workflow isolation from stale receipts |
| REQ-PPS-007 | generated page labels `rc-1.0.0-rc.84` as a release candidate |
| Catalog completeness | live public repository set matches one observation per catalog row; private revisions are withheld |

Run the four portable tests named in the generated manual. CI checks out the
exact pinned commit and attempts the mirrored SSpec contract over all four.
`rc-1.0.0-rc.84` tracks no `bin/simple_native` and ships no test runner, so the spec
cannot run yet; CI labels it blocked rather than proven.
