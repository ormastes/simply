# Consumer tools

## Download and build on Linux x86-64

[SimpleOS consumer CLI](https://github.com/ormastes/simple-os/tree/3bbe7c725fe46e2fe00ff867cc4baef406ee7240/tools/consumer)
ships as source in the existing simple-os package. Start with SPM and a
self-hosted Simple compiler on PATH. Set SIMPLE_PROJECT_ROOT to the absolute
path of the [Simple release/1.0.0 checkout](https://github.com/ormastes/simple/tree/69a8847290c0c4dccd97c0367067a2ec9939378a).

```sh
spm install simple-os --source --install-dir="$HOME/packages"
cd "$HOME/packages/simple-os"
sh tools/consumer/build.sh
./consumer snapshot
./consumer volumes
./consumer usage .
./consumer logical .
./consumer verify FILE EXPECTED_LOWERCASE_SHA256
```

Snapshot lists processes by resident KiB. Compare logical and allocated
bytes to investigate sparse files. Usage scans stay on one filesystem.
A matching digest only establishes equality with the supplied digest.

## Scoped evidence

On 2027-01-01 KST, SPM from tools-1.0.0-rc.84.2 downloaded
[SimpleOS 3bbe7c7](https://github.com/ormastes/simple-os/pull/746) into a
fresh directory. The rc.85 compiler built the installed source using the
runtime checkout above. The resulting CLI verified its installed Simple
source against the development checkout. Local executable SHA-256 was
`36534efc79eba83a0c2df00d82078942d02808c2d3c232b5d38124b97dd63175`.
The source install follows main, so later builds can differ.

The development smoke test checked a live PID, volume output, hard links,
sparse files, digest mismatch, missing files and bad arguments. Providers
included procps-ng 4.0.4 and uutils du 0.10.0. This was a local user CLI
run with no desktop, guest, privilege escalation or performance qualification.
Keep catalog grades unchanged.

## Phases and remaining gates

| Phase | Owners and evidence still needed |
| --- | --- |
| P0 | [SDK](https://github.com/ormastes/simple/tree/release/1.0.0) and [SimpleOS](https://github.com/ormastes/simple-os) pin PTY, process identity and file actions. Boot a guest and exercise named USERLAND routes. Record package hash, commit, SDK, host, permissions, provider and result per target. |
| P1 | [Caret](https://github.com/ormastes/simple-caret-suite) reuses SSH panes for shell, exec, SHS run and smux attach. Test host-key changes, resize, Unicode, reconnect and exit status. Monitor and Explorer must revalidate handles before stopping a fixture or trashing and restoring files. SimpleOS wget and [Browser](https://github.com/ormastes/simple-browser) share one durable queue with binary HTTPS resume, validator checks and atomic publication. |
| P2 | Test capture and revocable input on named host pairs. Verify signed upstream Tor Browser launch separately. Exercise FTP, FTPS, SFTP and independent v1, v2 and hybrid torrent peers. [Collaboration](https://github.com/ormastes/simple-app-collaboration) owns encrypted Matrix chat. For CHAT-TEAM test two installed clients, offline replay and one event per transaction after restart. |
| P3 | Qualify virtual displays, encrypted attachments, signed distribution, private file recovery and backup restore. Require zero direct egress on Tor provider failure. Keep torrents outside that profile. |

Measure 10,000 processes at 1 Hz with p95 refresh within 250 ms, cancellation
over a million entries, and 10 GiB transfer with at most 128 MiB additional
RSS. For wired 1080p60 at up to 5 ms RTT target p95 input-to-photon within
80 ms. These are proposed gates.
