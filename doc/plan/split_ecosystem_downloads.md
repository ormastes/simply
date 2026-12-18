# Split Ecosystem Package Catalog & Download Status

Every split ecosystem project below lives in its canonical `ormastes/<repo>` repository with a root `package.sdn` manifest and `.github/workflows/ci.yml`.

## Distribution Channel Distinction

- **Git source (available today):** Installable from the canonical `ormastes/<repo>` repository (`main` branch) via `spm install <name>`, as exercised by `scripts/check_spm_and_ci.sh` and `ormastes/simple`'s round-robin CI precheck.
- **Binary `.spk` / `.tar.gz` release (pending tag):** No binary `.spk` or `.tar.gz` release archive is published on GitHub Releases for any of the 8 split packages yet (`simple.nvim` has source tag `v0.1.0-alpha.1` with no release assets; the other 7 have no release tags yet).
- **`@ormastes/*` public registry (pending admission):** `ormastes/simple_registry` remains in `status: development` with `public_install_enabled: false` and `signed_snapshot: false`. Public registry installation awaits the offline signing root key ceremony, Linux native `simple pkg review-submission` CLI pin, and `@ormastes/*` admission starting with `@ormastes/simple-payment` (see [`simple_registry/docs/public_registry_enablement.md`](https://github.com/ormastes/simple_registry/blob/main/docs/public_registry_enablement.md)).

## Split Ecosystem Projects

| Project | Canonical Repository | Git Source Install (`available` today) | Binary `.spk`/`.tar.gz` Release | `@ormastes/*` Public Registry |
|---|---|---|---|---|
| `simple-restaurant` | https://github.com/ormastes/simple-restaurant | `spm install simple-restaurant` | pending tag (no release yet) | `@ormastes/simple-restaurant` — pending admission |
| `simple-payment` | https://github.com/ormastes/simple-payment | `spm install simple-payment` | pending tag (no release yet) | `@ormastes/simple-payment` — pending admission (pilot) |
| `simple.nvim` | https://github.com/ormastes/simple.nvim | `spm install simple.nvim` | pending release assets (`v0.1.0-alpha.1` source tag only) | `@ormastes/simple.nvim` — pending admission |
| `simple-erp` | https://github.com/ormastes/simple-erp | `spm install simple-erp` | pending tag (no release yet) | `@ormastes/simple-erp` — pending admission |
| `simple-browser` | https://github.com/ormastes/simple-browser | `spm install simple-browser` | pending tag (no release yet) | `@ormastes/simple-browser` — pending admission |
| `simple-caret-suite` | https://github.com/ormastes/simple-caret-suite | `spm install simple-caret-suite` | pending tag (no release yet) | `@ormastes/simple-caret-suite` — pending admission |
| `simple-ide` | https://github.com/ormastes/simple-ide | `spm install simple-ide` | pending tag (no release yet) | `@ormastes/simple-ide` — pending admission |
| `simple-os` | https://github.com/ormastes/simple-os | `spm install simple-os` | pending tag (no release yet) | `@ormastes/simple-os` — pending admission |

Source of truth: [`data/split_packages.sdn`](../../data/split_packages.sdn), rendered onto [`docs/projects.html`](../../docs/projects.html), [`docs/projects/<id>/`](../../docs/projects/), and [`docs/downloads/index.html`](../../docs/downloads/index.html).
