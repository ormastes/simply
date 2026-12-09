# Obsidian note lookup qualification — blocked

- Project pin: [simple_obsidian_tools `835d9073a113`](https://github.com/ormastes/simple_obsidian_tools/tree/835d9073a113b6fd12334ccd7c7ba4c0ca0b231e).
- Producer: admitted pure-Simple Stage2 CLI SHA-256 `11634635f66634cc8f8f56a6a5667d63ddc17f98282b99c747e570e225c53464`; not an installed Obsidian bundle or a release-qualified SDK.
- Scope: private offline Linux checkout, committed seven-note sample vault, documented `run src/main.spl` entry and a synthetic JSON-RPC `read_note` request for `projects/project-alpha.md`.
- Actual outcome: process exit 1, zero JSON-RPC replies; frontend parse diagnostics before tool execution. No lookup, indexing, rendered product or native compile was observed.
- First diagnostics: `src/core/graph.spl:226–227` rejects fields in function-local `ScoredNote`; other files report slash-token syntax errors. This does not establish whether the project syntax or the reviewed compiler is at fault.
- Next: qualify a compatible packaged Obsidian executable/SDK or resolve the syntax differences in the appropriate owner, then repeat the actual note operation. Keep the project page unqualified and without a themed capture until that happens.

Raw command, frames, exit and producer output are retained under `test/project_qualification_2026-12-09/obsidian/`. This is a failed qualification observation, not a successful project capture or install receipt.
