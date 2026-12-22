# Linux x86-64 SDK download: merged plan

22 December 2026 KST. This repository's part of the Simple release 1.0.0 merged plan
(`ormastes/simple` PR #19513, `doc/03_plan/release/1.0.0/merged_session_plan_2026-12-22.md`;
SimpleOS part: `ormastes/simple-os` `doc/03_plan/os/display_scanout_merged_plan_2026-12-22.md`).

## State

- #23 is merged. The SPM command generated for a qualified SDK now includes the release channel.
- No Linux x86-64 SDK release is published yet, so the downloads page has no qualified Linux row.

## Next

1. Wait for the Simple SDK lane to publish a qualified, attested `linux-x86_64` SDK
   (`assemble-sdk-spk.shs` + `qualify-sdk-install.shs --require-standalone-spm`, then owner-approved promotion).
2. Run or confirm `daily-update.yml` and check that the public downloads page shows the qualified Linux row.
3. In a fresh prefix, run the pinned command the page displays:
   `spm simple install --profile=sdk --channel=rc --tag=<published-sdk-tag> --platform=linux-x86_64 --abi=gnu`.
   This is done when the public download and a standalone SPM install of the same release both succeed.
