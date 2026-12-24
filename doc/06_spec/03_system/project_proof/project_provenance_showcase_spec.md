# Project provenance showcase

Source: `test/03_system/project_proof/project_provenance_showcase_spec.spl`.

The executable SSpec launches four portable simulators. Together they prove
all receipt states, explicit expiry, canonical checkout/tag/runtime binding,
anti-placeholder SSpec review, output digests, immutable non-proof
observations, private-metadata withholding, strict/pre-commit dirty-root
behavior, and per-run workflow isolation from stale receipts.
Execution at the pinned commit is blocked: `rc-1.0.0-rc.84` tracks no
`bin/simple_native` and ships no test runner. The
portable runs below do not masquerade as runtime evidence.

Run the same underlying evidence directly:

```sh
sh test/project_provenance_showcase_test.sh
sh test/collect_project_proof_test.sh
sh test/worktree_clean_guard_test.sh
sh test/workflow_project_proof_test.sh
```
