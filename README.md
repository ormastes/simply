<p align="center"><img src="https://raw.githubusercontent.com/ormastes/simple/release/1.0.0/assets/brand/simple-iceman.svg" width="72" alt="Simple"></p>

# simply

Showcase, capability registry and example corpus for implementing the world's major software classes in the [Simple](https://github.com/ormastes/simple) language.

**Site:** https://ormastes.github.io/simply/

`simply` is the umbrella repository of the Simple ecosystem. The language and toolchain live in [ormastes/simple](https://github.com/ormastes/simple); sibling repositories are referenced by URL only and are never vendored here (`scripts/update_site.sh` fails on any nested checkout).

[Consumer tools](doc/plan/consumer_tools.md) · [Linux x86-64 preview](https://github.com/ormastes/simply/releases/tag/tools-v0.1.0-alpha.1) · Install the Linux monitor, recovery tools, remote workspace and shared Browser download queue through SPM.

## Contents

| Path | What it is |
|------|------------|
| `data/registry.sdn` | Capability registry: each row is scored for feature, usability and performance, with a done % and an SSpec test link |
| `data/project_groups.sdn` | Assigns every catalog project to one group (Language & SDK, Developer Tools, Systems & Hardware, Applications, Libraries & Examples) |
| `data/project_observations.sdn` | Last-observed default-branch commit and selected tag per public project (observed, not proof) |
| `data/project_repositories.sdn` | Repository, id, visibility and branches of each project, and whether its CI is read |
| `data/project_ci_checks.sdn` | The CI jobs that count for a connected project, and what each one shows |
| `data/downloads_manifest.sdn`, `data/split_packages.sdn` | Download channels for Simple releases and the split ecosystem packages |
| `doc/plan/implementation_map.md` | Implementation map: infrastructure and application-domain catalogs, scoring model, dependency map and wave plan |
| `data/software_catalog_seed.sql` | SQLite seed for library subjects, software kinds and named software products |
| `data/software_delivery_plan.sdn` | Software delivery work states, scoped evidence grades, ownership and next verification events |
| `doc/plan/world_software_delivery_plan.md` | Reviewed platform, product and specialized delivery plan |
| [Software application portfolio](doc/plan/software_application_portfolio_plan.md) | Application features, Simply counterparts, repository plans, repository groups and names, and shared logic |
| [Embedded, firmware and chip gap index](doc/plan/embedded_firmware_and_chip_gap_index.md) | Each gap with its owning repository and tracking ID |
| `doc/plan/design.md` | Design of this repository (registry format, dashboard, theme, recursion prevention) |
| `doc/plan/split_ecosystem_downloads.md` | Download-channel matrix for the split repositories |
| `docs/` | Generated dashboard site served by GitHub Pages (`projects.html`, `projects/<id>/`, `tools/<id>/`, `downloads/`) |
| `examples/` | Simple example corpus |
| `scripts/` | Site generation, project proof and maintenance scripts |
| `test/` | Checks and visual baselines for the site |

See the [userland feature and quality matrix](doc/plan/userland_feature_and_quality_matrix.md) for planned Ubuntu and common-tool coverage, open-source provider choices, and scoped evidence.

## Ecosystem packages

The split ecosystem repositories (`simple-restaurant`, `simple-payment`, `simple.nvim`, `simple-erp`, `simple-browser`, `simple-caret-suite`, `simple-ide`, `simple-os`, `simple-media-editor`) are installable with `spm install <name>`, from a published release or from Git source. Release and public-registry channels are tracked on the site's downloads page.

## Maintenance

```sh
sh scripts/update_site.sh            # regenerate the site from the registry (also run daily by CI)
sh scripts/project_proof.sh          # regenerate the projects page; fails unless each catalog project is covered exactly once
sh scripts/check_worktree_clean.sh   # run before recording evidence
sh scripts/install_hooks.sh          # install the pre-commit guard
```

## CI status

`sh scripts/update_ci_status.sh <directory>` reads the listed jobs at the current head of each connected project and writes `ci-status.json` and `ci-status.html`. It needs `gh` and `jq`. Private repositories are never read. When GitHub cannot be read, the last result stays with its date and is marked stale after an hour.

The `ci-status` workflow runs it by hand and keeps the snapshot as an artifact. The site does not show it yet. A passed job is not a proof receipt and changes no grade.

## Project proof receipts

A receipt records that a project's test ran against a pinned Simple release-candidate checkout. Create one from a clean sibling checkout:

```sh
valid_until=$(date -u -d '+7 days' '+%Y-%m-%dT%H:%M:%SZ')
sh scripts/collect_project_proof.sh PROJECT PROJECT_CHECKOUT test/path/proof_spec.spl \
  --simple-checkout SIMPLE_CHECKOUT --valid-until "$valid_until" \
  --output /tmp/PROJECT.sdn --log /tmp/PROJECT.log -- \
  simple test test/path/proof_spec.spl
```

`SIMPLE_CHECKOUT` must be a clean checkout at the pinned tag and commit with its tracked production `bin/simple_native`. The collector uses that exact binary and rejects PATH substitutes, seed/debug binaries, mutated checkouts and output paths inside either checkout. The `project-proof` GitHub Actions workflow runs the same operation manually and uploads the receipt and raw test log.

Known issue: the baseline is `rc-1.0.0-rc.84`. It ships its compiler as a release asset, tracks no `bin/simple_native` and ships no test runner, so the collector cannot produce a receipt against it. CI runs the portable behavior gates and attempts the SSpec, but labels that step blocked rather than presenting it as proof.

## License

[Apache License 2.0](LICENSE), the same license as [Simple](https://github.com/ormastes/simple).
