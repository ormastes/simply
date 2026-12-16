# Two-Phase Repository Split — Phase 1 Cohort 1 Record (2026-12-16)

Records Cohort 1 Phase 1 handoffs from `ormastes/simple` (`release/1.0.0` @ `3b2f68390a7fe343dfd8b7dcce7f36a4a206ac4a`):

| Project | Canonical Repository | Phase 1 Destination Commit | In-Tree Path (`ormastes/simple`) | Phase 1 Verification (`rc-1.0.0-rc.74` `linux-aarch64`) |
|---|---|---|---|---|
| `simple-restaurant` | https://github.com/ormastes/simple-restaurant | `da1942b09f5044949f03b03fb06253f28d5972ab` | `examples/06_io/restaurant_webapp` (Phase 1 frozen) | `compile tests/standalone_workflow_check.spl --format=smf` PASS (`exit 0`, `sha256: 0d251a44912942f4ee3ac0e103c71288a873f796239717fee99a119e9399133b`) + deliberate-fail `exit 1` |
| `simple-payment` | https://github.com/ormastes/simple-payment | `7f940336ff89058b9eb324b6380150c294c9f294` | `src/lib/nogc_async_mut/payment` (Phase 1 frozen) | `compile src/card/card_validator.spl --format=smf` PASS (`exit 0`) + separate external consumer `compile` PASS (`exit 0`) + deliberate-fail `exit 1` |
| `simple.nvim` | https://github.com/ormastes/simple.nvim | `8c79c19bc34c6f9832621a479cc4ab2118f73132` (`v0.1.0-alpha.1`) | `src/app/nvim_plugin` (under separate embedded review) | Pointer doc + LSP command (`simple lsp`) compatibility verified; existing PTY capture receipt retained |

## Notes & Constraints

- `simple-restaurant` and `simple-payment` are installable from source checkout; SPM registry installation awaits public `simple_registry` index/install endpoints and Stage-4 `simple spm` deployment.
- Canonical split plan and handoff ledger live in `ormastes/simple` under `doc/03_plan/infra/ecosystem_presentation/`.
