# Tool observation captures

An observation capture is independent of release-qualified tool installation and
product proofs. The optional receipt records the exact observed producer, fixture
revision, evidence revision, stylesheet revision/hash, workflow transcript,
rendered screenshot and capture template. The renderer checks the local asset
hashes; it does not establish upstream execution truth or a verified SDK/package.

The first observation is `cli-orchestrator`: three actual standalone
`simple-orchestrator validate` responses retained in Simple PR 15719, including
one schema-valid outcome and two refusals. Command paths are normalized to
`<fixture>`; the response text and exit statuses are retained. The dark themed
PNG is a Firefox rendering of this stdout transcript, **not a live PTY capture,
installed `simple orchestrator` invocation, or container workflow**. The evidence
revision and fixture pin differ from the source catalog pin; each retains its
own meaning. The standalone binary has unverified source/SDK/package lineage.
The site keeps the existing installed qualification and installation refusal.

The `devhub` observation is a different capture kind: an actual Firefox screen
of the native local loopback fixture from Simple PR 15605. A fresh synthetic
workspace and configuration paths were used. The browser selected Tasks and
observed `Tasks selected` plus the exact command preview; no command or tracker
request was executed. The PNG is an actual 1280×900 CSS-pixel browser capture,
not a reconstruction. The retained DOM-as-text and its extracted composed CSS
identify the product's Fluid OS light theme from the fixture source revision.
The prior build receipt identifies the compiler and producer. This does not
qualify the DevHub installed wrapper, authenticated team server or SPM package.

The `cli-caret` capture shows the Caret Workbench trace page for a synthetic
snapshot. In Simple PR 15698 a debugger saved the complete HTML returned by
the native fixture. Firefox opened that file locally. The shipped PNG and
HTML-as-text are exact copies for the admitted case, and `theme.css` contains
the embedded stylesheet bytes. The original receipt records the source,
compiler, fixture executable, browser and both admitted and refused outputs.
The capture timestamp uses the retained PNG's modification time. The receipt
provides no evidence of a hosted query, authenticated interaction or installed
`simple caret` execution.

The compiler observation ran the documented `targets` and `linkers` commands
in an empty private workspace using the admitted Stage 2 executable. Each
command returned exit 0 and empty stderr. The two stdout files retain all bytes
including the compile examples printed by the executable. Firefox rendered
these bytes with command and exit labels. The linker statuses describe this
host. Neither compile examples nor cross-target builds were executed.

The source revision identifies the checkout. The admission excerpt also binds
the exact build input snapshot and the complete original admission receipt by
digest. The linked historical startup receipt independently identifies the
producer, while this observation supplies the command results.

The SPM observation uses the frozen package graph and signed registry metadata retained in Simple PR 15745.
The local native fixture and SPM registry install dispatch both call
`run_registry_install_command`. The fixture also invokes the production managed
verification handler. The frozen install activated a four-package graph. A subsequent install
using the same lock without the frozen flag reported `already_active`. Its separate checker parsed the verification JSON from
stdout and confirmed exact member bytes. The verifier and older-generation
log files retain stdout followed by stderr as written by the original checker.

The screenshot renders excerpts of these logs. The page also links the full
frozen harness output, exact verification and refusal logs, upstream execution
receipt, native entry, SPM dispatch source and checker commands. The full
package dispatcher failed to link in this run. No installed SPM invocation,
network registry fetch or payload rollback was observed.

The MCP server observation ran the standalone Linux executable
`bin/release/x86_64-unknown-linux-gnu/simple_mcp_server` once. Its local
SHA-256 sidecar matched the executable. The referenced native-smoke source
provides the input frames, not the build lineage. The [selectable protocol summary](../../docs/media/tool-captures/mcp-server/1f24b72c2c55b7c64288eb8f8fb3a5b821e716bc/workflow.txt)
retains the Bubblewrap argument vector transcribed from the original invocation.
Only the host checkout prefix is normalized. The flags request isolated
namespaces, a cleared child environment, read-only executable and system
mounts, and an empty private working directory and home. This is launch
configuration evidence. No namespace inspection or MCP tool call was recorded.

The two wire files retain the exact 345 request bytes and 9,720 response
bytes, including framing. The server returned two correlated JSON-RPC
responses and one list-changed notification. It advertised 20 tools with
input schemas. The figure displays decoded fields and the first six tool names
in response order. Server identity and version are self-reported.

The `lsp-mcp-server` receipt records a standalone local LSP MCP initialization and exact tool-discovery frames; the checksum sidecar matched, no tool was invoked. The launcher requested private network/namespace isolation and a cleared environment. The retained source link is a protocol context, not evidence of the binary build lineage.

The `cli-scv` receipt renders the actual A11 signed checkpoint preparation fixture, upstream receipt, exact stdout and preserved private ACTIVE sentinel. It is read-only in-memory preparation; the final retained outer archive was a rejected control. Not the installed CLI, restore effect or remote publication.
