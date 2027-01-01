# Consumer tools

## Install on Linux x86-64

Run the [installer](../../scripts/install_consumer_tools.sh) from a Simply
checkout. It uses SPM source packages and builds the reviewed revisions in a
new private directory. Choose a fresh absolute path under a trusted parent.
It refuses to overwrite an installation. If a build fails, inspect the log
and retry with a different directory after fixing the prerequisite.

You need SPM, a self-hosted Simple compiler, Git, OpenSSH, procps, coreutils,
a C compiler with a GNU-compatible linker and libcurl development headers
and runtime (8.4 or later). Put the tools on PATH. Set SIMPLE_PROJECT_ROOT
to the absolute path of a [Simple release/1.0.0 checkout](https://github.com/ormastes/simple/tree/69a8847290c0c4dccd97c0367067a2ec9939378a).

```sh
sh scripts/install_consumer_tools.sh "$HOME/consumer-tools"
export PATH="$HOME/consumer-tools/bin:$PATH"
consumer watch
consumer snapshot --ndjson
consumer volumes
consumer usage .
consumer logical .
consumer verify FILE EXPECTED_LOWERCASE_SHA256
```

| Tool | First workflow |
| --- | --- |
| [Linux monitor](https://github.com/ormastes/simple-os/tree/1cba3d8703dc16d6422041034b679c1b5523d2e6/tools/consumer) | Type c or m and press Enter to sort by CPU or RSS. Use n and p to page, q to exit. Compare logical and allocated bytes to inspect sparse files. |
| [Remote shell](https://github.com/ormastes/simple-caret-suite/tree/15e9fff3a07bad2b8157535d3a40592c6e629cbe/tools/remote) | After independently verifying and enrolling the SSH host key, use `remote shell HOST` or `remote exec HOST uname -s`. |
| [HTTPS downloader](https://github.com/ormastes/simple-os/tree/1cba3d8703dc16d6422041034b679c1b5523d2e6/tools/consumer/download) | From a trusted private working directory run `download "$PUBLIC_HTTPS_URL" archive.bin "$TRUSTED_SHA256"`. Use a new local name and an independent lowercase digest. Avoid credentials in URLs. Keep download.https alongside download. |
| [Collaboration](https://github.com/ormastes/simple-app-collaboration) | Separate authenticated SPM install for authorized users. See the repository's outbox guide. The public installer skips private packages. Local persistence alone does not establish encrypted message delivery. |

## Storage, resume and remote scripts

* [Storage inspection](https://github.com/ormastes/simple-os/pull/750) requires
  Linux openat2 headers and kernel support. Keep consumer.scan alongside
  consumer. Run `consumer scan ROOT --ndjson` to report logical and allocated
  regular-file bytes, skipped entries, duplicate links and the largest file.
  Child symlinks and nested mounts are excluded. Interrupt with Ctrl-C.
  A local fixture with 100 directories, 100 files and 999,800 additional hard
  links took 1.45 seconds to scan. Cancellation and rejection of entry
  1,000,001 passed. This fixture does not measure a million distinct inodes.
* [HTTPS resume](https://github.com/ormastes/simple-os/pull/751) requires
  Linux user xattrs. Append `--resume` on the first attempt and every retry.
  Keep the URL, target and expected digest unchanged. Seven local TLS cases
  covered a 16,777,472-byte transfer, server restart from byte zero, invalid
  ranges, changed and weak validators, digest failure and symlink rejection.
* [Remote scripts](https://github.com/ormastes/simple-caret-suite/pull/110)
  use `remote run HOST SCRIPT [ARG ...]` with a trusted SHS on the host.
  Loopback OpenSSH tests used a recording provider to check private staging,
  quoted arguments, digest checks, cleanup and exit status. The native SHS
  build timed out after 90 seconds. Actual SHS execution remains unverified.
* Authorized Collaboration users can test local ordered history, checkpoint
  recovery and replay suppression with opaque references. Matrix transport
  and encrypted delivery still require independent client tests.

## Combined install evidence

On 2027-01-01 KST a fresh Linux x86-64 install with SPM rc.84.2, compiler
rc.85 and the linked SDK built the three public commands and their helpers.
The installed monitor returned NDJSON and both other commands displayed usage.
The individual PR tests cover [terminal refresh and paging](https://github.com/ormastes/simple-os/pull/747),
[loopback SSH with PTY, quoting, exit status and changed keys](https://github.com/ormastes/simple-caret-suite/pull/109),
[local HTTPS, binary data, digest failures and destination conflicts](https://github.com/ormastes/simple-os/pull/748)
and [helper lookup through PATH](https://github.com/ormastes/simple-os/pull/749).
Remote panes, shared queue management and Browser integration remain open.

## Earlier monitor evidence

On 2027-01-01 KST, SPM from tools-1.0.0-rc.84.2 downloaded
[SimpleOS 3bbe7c7](https://github.com/ormastes/simple-os/pull/746) into a
fresh directory. The rc.85 compiler built the installed source using the
runtime checkout above. The resulting CLI verified its installed Simple
source against the development checkout. Local executable SHA-256 was
`36534efc79eba83a0c2df00d82078942d02808c2d3c232b5d38124b97dd63175`.
The earlier unpinned source install follows main, so later builds can differ.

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
