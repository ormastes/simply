# Two-Phase Repository Split — Phase 1 Remaining Cohorts Record (2026-12-16)

Records the completion of all remaining Phase 1 repository reconciliations from `ormastes/simple` (`release/1.0.0` @ `e4b3a8fa0fbc2dae61c081ce1db44860a0d17571`):

| Project | Canonical Repository | Phase 1 Destination Commit | In-Tree Path(s) (`ormastes/simple`, Phase 1 frozen) | Phase 1 Verification (`rc-1.0.0-rc.74` `linux-aarch64`) |
|---|---|---|---|---|
| `simple.nvim` | https://github.com/ormastes/simple.nvim | `786d8cc7eebb3bf4262662abfd5c734fe9eb8295` | `src/app/nvim_plugin` | 3 in-tree-only Lua modules + shared Lua/query updates reconciled (`luac`/`nvim` absent on host; LSP `simple lsp` dispatch intact) |
| `simple-erp` | https://github.com/ormastes/simple-erp | `6f3c1915cf5697823d01245a35ac19ddc8c4ff21` | `examples/12_business/simple_erp` | All 13 lanes + 28 specs reconciled; `compile src/dimensions/approval.spl --format=smf` PASS (`exit 0`, `sha256: dc748c18236590ee3db680af402152516f721a69d067682776c875f29b3b31d9`) |
| `simple-browser` | https://github.com/ormastes/simple-browser | `10438938c024a7fb29e8e825e5398376ef708a52` | `src/app/browser` | 38 `src/app/browser` files adopted; `compile src/app/browser/browser_types.spl --format=smf` PASS (`exit 0`, `sha256: 7abf723d679af9b091503034213e5158440e3abfdc21b8460816d081de641af2`) |
| `simple-ide` (IDE + Office) | https://github.com/ormastes/simple-ide | `251a6fc17ef83616a23db2617ae95b09c1250937` | `src/app/ide`, `src/app/office` | IDE (`capabilities.spl` -> `e751d81a...`) & Office (`counter.spl` -> `9a9b20f3...`) SMF compiles PASS (`exit 0`) |
| `simple-os` | https://github.com/ormastes/simple-os | `6058f1ef9e01d8d7655c14099f15d067ac6d551b` | `src/os`, `examples/09_embedded/simple_os` | `compile apps/archive_manager/archive_model.spl --format=smf` PASS (`exit 0`, `sha256: cfad49fafce06d795bdbfe8e0ab1acb26aa30bd91dfd72768d0bb36d3efb4056`); QEMU boot/guest workload stays gated for Phase 2 |

Deliberate failing probe (`deliberate_fail.spl`, missing `b` arg in `mul_pair(7)`): `exit 1` (HIR lowering error). Also refreshed `simple-caret-suite` (`03b2560d229`), `simple-restaurant` (`a2eee8c28e8`), and `simple-payment` (`b422fc96b55`) observations to include explicit `package.name` manifest PRs.

Owner decision, 2026-12-25: `simple-mllvm-qemu-rtl`, `simple-qemu`, `simple-riscv` and `simple_obsidian_tools` stay without package files and CI.
