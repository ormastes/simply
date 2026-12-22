# Split Ecosystem Package Catalog & Download Status

Every split ecosystem project below lives in its canonical `ormastes/<repo>` repository with a root `package.sdn` manifest and `.github/workflows/ci.yml`.

## Distribution Channel Distinction

- **Git source (available today):** Installable from the canonical `ormastes/<repo>` repository (`main` branch) via `spm install <name>`, as exercised by `scripts/check_spm_and_ci.sh` and `ormastes/simple`'s round-robin CI precheck.
- **Binary `.spk` / `.tar.gz` release:** Published GitHub Releases are synced automatically into `data/split_packages.sdn` by `scripts/sync_downloads.sh` and linked directly from `docs/downloads/index.html` and `docs/projects/<id>/`. (`simple-restaurant`, `simple-payment`, `simple.nvim`, and `simple-erp` have published `.spk` releases; Group-B repos publish automatically once a `simple` Linux RC is live.)
- **`@ormastes/*` public registry (pending admission):** `ormastes/simple_registry` remains in `status: development` with `public_install_enabled: false` and `signed_snapshot: false`. Public registry installation awaits the offline signing root key ceremony, Linux native `simple pkg review-submission` CLI pin, and `@ormastes/*` admission starting with `@ormastes/simple-payment` (see [`simple_registry/docs/public_registry_enablement.md`](https://github.com/ormastes/simple_registry/blob/main/docs/public_registry_enablement.md)).

## Split Ecosystem Projects

| Project | Canonical Repository | Git Source Install (`available` today) | Binary `.spk`/`.tar.gz` Release | `@ormastes/*` Public Registry |
|---|---|---|---|---|
| `simple-restaurant` | https://github.com/ormastes/simple-restaurant | `spm install simple-restaurant` | `v0.1.0` (published `.spk`) | `@ormastes/simple-restaurant` — pending admission |
| `simple-payment` | https://github.com/ormastes/simple-payment | `spm install simple-payment` | `v0.1.0` (published `.spk`) | `@ormastes/simple-payment` — pending admission (pilot) |
| `simple.nvim` | https://github.com/ormastes/simple.nvim | `spm install simple.nvim` | `v0.1.0-alpha.2` (published `.spk`) | `@ormastes/simple.nvim` — pending admission |
| `simple-erp` | https://github.com/ormastes/simple-erp | `spm install simple-erp` | `v0.1.0` (published `.spk`) | `@ormastes/simple-erp` — pending admission |
| `simple-browser` | https://github.com/ormastes/simple-browser | `spm install simple-browser` | pending tag (no release yet) | `@ormastes/simple-browser` — pending admission |
| `simple-caret-suite` | https://github.com/ormastes/simple-caret-suite | `spm install simple-caret-suite` | pending tag (no release yet) | `@ormastes/simple-caret-suite` — pending admission |
| `simple-ide` | https://github.com/ormastes/simple-ide | `spm install simple-ide` | pending tag (no release yet) | `@ormastes/simple-ide` — pending admission |
| `simple-os` | https://github.com/ormastes/simple-os | `spm install simple-os` | pending tag (no release yet) | `@ormastes/simple-os` — pending admission |
| `simple-media-editor` | https://github.com/ormastes/simple-media-editor | `spm install simple-media-editor` | pending tag (no release yet) | `@ormastes/simple-media-editor` — pending admission |

Source of truth: [`data/split_packages.sdn`](../../data/split_packages.sdn), rendered onto [`docs/projects.html`](../../docs/projects.html), [`docs/projects/<id>/`](../../docs/projects/), and [`docs/downloads/index.html`](../../docs/downloads/index.html).
