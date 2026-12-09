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
