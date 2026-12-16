# Two-Phase Repository Split — Phase 1 Caret Suite Record (2026-12-16)

Records Phase 1 handoff for `simple-caret-suite` (`llm_caret`, `scv` gateway, `orchestrator`, `devhub`, `dev_server`) from `ormastes/simple` (`release/1.0.0` @ `8e3dd3504bc1cf4c263bd4ae5073d56bcc874e1e`):

| Project | Canonical Repository | Phase 1 Destination Commit | In-Tree Paths (`ormastes/simple`, Phase 1 frozen) | Phase 1 Verification (`rc-1.0.0-rc.74` `linux-aarch64`) |
|---|---|---|---|---|
| `simple-caret-suite` | https://github.com/ormastes/simple-caret-suite | `7ede189701aeff7482726d25ad558dedd13d9767` | `src/app/llm_caret`, `src/app/scv`, `src/app/orchestrator`, `src/app/devhub`, `src/app/dev_server` | `compile tests/standalone_suite_check.spl --format=smf` PASS (`exit 0`, `sha256: 0e3c7932ec44a871864060f21c01db56794245fb9f1a91381d15aadb29e24991`), 5 per-app leaf SMF compiles PASS (`exit 0`), deliberate arity error `exit 1` |

## Notes & Boundaries

- Compiler-side SCV (`src/compiler/80.driver/scv/`, 191 files) stays owned in `ormastes/simple`.
- Shared SDK contract seams (`version_manifest.spl`, `email_config_sdn.spl`, `distributed_grant_verification_v2.spl`, `multimodal_*`, and `compiler.driver.scv.*` boundaries) remain coupled during Phase 1 and must be extracted/resolved before Phase 2 deletion in `ormastes/simple`.
- Canonical split plan and handoff ledger live in `ormastes/simple` under `doc/03_plan/infra/ecosystem_presentation/repo_split_caret_cohort_handoff_2026-12-16.sdn`.
