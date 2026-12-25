# Split Ecosystem Package Catalog & Download Status

Every split ecosystem project below lives in its canonical `ormastes/<repo>` repository with a root `package.sdn` manifest and `.github/workflows/ci.yml`.

## Distribution Channel Distinction

- **Git source (available today):** `spm install <name>` installs from the `main` branch of `ormastes/<repo>` when `spm` finds no stable release archive it accepts; `--source` forces it. `scripts/check_spm_and_ci.sh` and `ormastes/simple`'s round-robin CI precheck exercise these installs.
- **Binary `.spk` release:** `simple-restaurant`, `simple-payment`, `simple-erp` and `simple-ide` have `v0.1.0` noarch `.spk` releases; `simple-os`, `simple-browser` and `simple-media-editor` have `v0.1.1`, which differs from `v0.1.0` only in its licence text and version number. They contain source packages, not native applications; `simple-os` also publishes a target kit archive. `spm install <name>` from tools rc.82 uses the `.spk` for `simple-restaurant`, `simple-payment`, `simple-erp` and `simple-os`; for `simple-browser`, `simple-ide` and `simple-media-editor` it still installs from Git source, until an `spm` build that includes [ormastes/simple#20598](https://github.com/ormastes/simple/pull/20598). `simple.nvim` has only the prerelease `v0.1.0-alpha.2`; prereleases are excluded by default, so it installs from Git source. `simple-caret-suite` has no release. `scripts/sync_downloads.sh` syncs published releases into `data/split_packages.sdn`, which feeds `docs/downloads/index.html` and `docs/projects/<id>/`.
- **`@ormastes/*` public registry (pending admission):** `ormastes/simple_registry` remains in `status: development` with `public_install_enabled: false` and `signed_snapshot: false`. Public registry installation awaits the offline signing root key ceremony, Linux native `simple pkg review-submission` CLI pin, and `@ormastes/*` admission starting with `@ormastes/simple-payment` (see [`simple_registry/docs/public_registry_enablement.md`](https://github.com/ormastes/simple_registry/blob/main/docs/public_registry_enablement.md)).

## Getting `spm` Today (checked 2026-12-25)

- **Download:** `simple-tools-1.0.0-rc.82-<platform>.tar.gz` and its `.sha256` from the prerelease [`tools-1.0.0-rc.82`](https://github.com/ormastes/simple/releases/tag/tools-1.0.0-rc.82), for `linux-x86_64`, `linux-aarch64` or `windows-x86_64`. There is no macOS archive. Verify the checksum, extract, and run `bin/spm` (`bin/spm.exe` on Windows). The rc.82 Linux archives lost the execute bit, so run `chmod +x bin/spm bin/simple_build_runner` first.
- **Tested:** on Windows x86_64, `spm install <name>` returned 0 and left a `package.sdn` for all nine packages on 2026-12-24: three from `.spk`, six from Git source. On 2026-12-25, after the new releases, `simple-os` installed from its `.spk`. The same nine passed on Linux x86_64 (Ubuntu 24.04) in [run 51484286496](https://github.com/ormastes/simply/actions/runs/51484286496), which restored the execute bit itself and used a GitHub token. Linux aarch64 and running the installed packages are not verified.
- **Compiler:** [`rc-1.0.0-rc.82`](https://github.com/ormastes/simple/releases/tag/rc-1.0.0-rc.82) has bootstrap `.spk` files for `linux-x86_64`, `linux-aarch64`, `linux-riscv64` and `freebsd-x86_64`, none for Windows or macOS. The prerelease SDK [`sdk-1.0.0-rc.1`](https://github.com/ormastes/simple/releases/tag/sdk-1.0.0-rc.1) is Linux x86_64 only and also contains `spm`; its release notes list known limits. It was not tested here.

## Split Ecosystem Projects

| Project | Canonical Repository | Install Command (available today) | Binary `.spk`/`.tar.gz` Release | `@ormastes/*` Public Registry |
|---|---|---|---|---|
| `simple-restaurant` | https://github.com/ormastes/simple-restaurant | `spm install simple-restaurant` | `v0.1.0` (published `.spk`) | `@ormastes/simple-restaurant` — pending admission |
| `simple-payment` | https://github.com/ormastes/simple-payment | `spm install simple-payment` | `v0.1.0` (published `.spk`) | `@ormastes/simple-payment` — pending admission (pilot) |
| `simple.nvim` | https://github.com/ormastes/simple.nvim | `spm install simple.nvim` | `v0.1.0-alpha.2` (prerelease `.spk`, not installed by default) | `@ormastes/simple.nvim` — pending admission |
| `simple-erp` | https://github.com/ormastes/simple-erp | `spm install simple-erp` | `v0.1.0` (published `.spk`) | `@ormastes/simple-erp` — pending admission |
| `simple-browser` | https://github.com/ormastes/simple-browser | `spm install simple-browser` | `v0.1.1` (published `.spk`; `spm` rc.82 installs from Git source) | `@ormastes/simple-browser` — pending admission |
| `simple-caret-suite` | https://github.com/ormastes/simple-caret-suite | `spm install simple-caret-suite` | none (installs from Git source) | `@ormastes/simple-caret-suite` — pending admission |
| `simple-ide` | https://github.com/ormastes/simple-ide | `spm install simple-ide` | `v0.1.0` (published `.spk`; `spm` rc.82 installs from Git source) | `@ormastes/simple-ide` — pending admission |
| `simple-os` | https://github.com/ormastes/simple-os | `spm install simple-os` | `v0.1.1` (published `.spk`) | `@ormastes/simple-os` — pending admission |
| `simple-media-editor` | https://github.com/ormastes/simple-media-editor | `spm install simple-media-editor` | `v0.1.1` (published `.spk`; `spm` rc.82 installs from Git source) | `@ormastes/simple-media-editor` — pending admission |

Source of truth: [`data/split_packages.sdn`](../../data/split_packages.sdn), rendered onto [`docs/projects.html`](../../docs/projects.html), [`docs/projects/<id>/`](../../docs/projects/), and [`docs/downloads/index.html`](../../docs/downloads/index.html).
