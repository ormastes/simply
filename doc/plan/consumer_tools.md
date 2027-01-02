# Consumer tools

## Install on Linux x86-64

Run the [installer](../../scripts/install_consumer_tools.sh) from a Simply
checkout. It downloads the reviewed [SimpleOS](https://github.com/ormastes/simple-os/tree/1e7d5d997dacd01bc0161d15572a6795457788fa/tools/consumer),
[Caret](https://github.com/ormastes/simple-caret-suite/tree/6da96182498e411956ce7a6db5c7ad680d925622/tools/remote)
and [Browser](https://github.com/ormastes/simple-browser/tree/44ab8b9540be64ce70f6af8ebc73e666b5a283ea/tools)
sources through SPM and builds native commands. Choose a new absolute directory
under a trusted parent. No installed copy is overwritten. Keep the generated
helper executables together in bin.

Set SIMPLE_PROJECT_ROOT to the absolute path of a [Simple release/1.0.0
checkout](https://github.com/ormastes/simple/tree/69a8847290c0c4dccd97c0367067a2ec9939378a).
Use SPM, a self-hosted Simple compiler, Git, OpenSSH, procps, coreutils,
a C compiler, Linux openat2 headers, a GNU-compatible linker, OpenSSL
development files and libcurl headers and runtime (8.4 or later).
Zenity 4 is required for graphical dialogs. See each provider guide for
additional runtime dependencies.

```sh
sh scripts/install_consumer_tools.sh "$HOME/consumer-tools"
export PATH="$HOME/consumer-tools/bin:$PATH"
consumer watch
consumer --gui
consumer snapshot --ndjson
consumer scan . --ndjson
consumer-process inspect "$$"
```

For offline torrent inspection and loopback testing add `--with-torrent`
before the installation directory. That option also requires a C++17 compiler,
pkg-config, Boost headers and libtorrent-rasterbar 2.x development and runtime
packages. Use `torrent inspect META` on a local metainfo file.

## Share a download between Browser and CLI

Use a private downloads directory and a public HTTPS URL without credentials,
signed query parameters or fragments. Get the expected lowercase SHA-256
from an independent trusted source. The queue records the URL and local
filename on disk. Do not submit private browser data.

```sh
worker="$HOME/consumer-tools/bin/download"
job=$(browser-downloads "$worker" submit "$PUBLIC_HTTPS_URL" archive.bin "$TRUSTED_SHA256") || exit 1
download status "$job"
download run "$job"
browser-downloads "$worker" status "$job"
```

Use `browser-downloads "$worker" --gui` for the submission and status dialog.
Keep the same working directory and job ID across sessions. Use
`download retry "$job"` after a failure and then run it again. A second
submission creates another job. The hosted `simple-wget` command also uses
this queue. It preserves SimpleOS `-o FILE` and accepts `-O FILE` as an alias.
Use `simple-wget -c "$job"` to continue a job. This executable has a distinct
name so it cannot replace a system command on PATH.

Use `download pause "$job"` or `download cancel "$job"` from another
terminal before verification. Wait for paused or cancelled in Browser status.
To continue a paused job use `download resume "$job"` followed by
`download run "$job" 8388608` for an 8 MiB/s receive limit. Cancellation
is final. [Queue controls](https://github.com/ormastes/simple-os/pull/762)
and [Browser status](https://github.com/ormastes/simple-browser/pull/36)
share the original ID.

## Reconnect a Linux terminal

Enroll the host key first. With tmux installed at /usr/bin/tmux on the
remote host, run `remote workspace HOST NAME`. After a disconnect, list
sessions with `remote workspaces HOST` and attach using
`remote reconnect HOST NAME`. [Caret](https://github.com/ormastes/simple-caret-suite/pull/113)
preserved a shell variable after forced disconnect on Linux loopback and
rejected a changed host key. Reconnect requires the exact name.

## Test the installed workflow

Run `python3 test/consumer_install_test.py "$HOME/consumer-tools"` from Simply
with OpenSSL on PATH and a temporary filesystem supporting user xattrs,
birth times and mount IDs. The January 2 Linux x86-64 run used SPM rc.84.2,
compiler rc.85 and the SDK revision above. The installer built all three
public packages with the torrent option. Browser submitted a 2 MiB loopback
fixture, Browser observed pause and resume, hosted wget ran the job,
Browser observed publication, and the
monitor verified its SHA-256. Private recovery restored both the original
inode and every byte. No external messages or public peers were needed.

## Linux workflow evidence, January 2, 2027 KST

| Workflow | Evidence and limits |
| --- | --- |
| [Monitor](https://github.com/ormastes/simple-os/pull/755) | In an isolated X11 session the GUI switched CPU and RSS ordering, refreshed and opened a storage summary for a six-byte file. The TUI accepts c, m, n, p or q followed by Enter. |
| [Process actions](https://github.com/ormastes/simple-os/pull/760) | `consumer-process terminate PID` previews a user-owned local target, retains a pidfd and requires identity confirmation. Only disposable child processes were tested. No remote or force action. |
| [Recovery](https://github.com/ormastes/simple-os/pull/761) | Use `consumer-trash preview FILE`, `move FILE PREVIEW_ID`, `list` and `restore ID` in a trusted user-owned 0700 directory with other writers stopped. Regular single-link files only. This is a private recovery directory, separate from system trash. No permanent deletion. |
| [Shell](https://github.com/ormastes/simple-caret-suite/pull/111) and [viewer](https://github.com/ormastes/simple-caret-suite/pull/112) | Enroll the trusted host key first. Use `remote shell HOST`, `remote exec HOST uname -s` or `remote run HOST SCRIPT`. Real hosted SHS passed arithmetic and exit status on loopback SSH. `remote share :N` and `remote view HOST GRANT` transferred changing pixels between two virtual X11 displays and refused a second viewer. Short-lived view only. No input control or physical host evidence. |
| [Queue](https://github.com/ormastes/simple-os/pull/756), [Browser](https://github.com/ormastes/simple-browser/pull/35) and [hosted wget](https://github.com/ormastes/simple-os/pull/759) | Local TLS tests covered binary publication, worker exclusion, interrupted transfers and reopening job state across processes. [10 GiB fixture](https://github.com/ormastes/simple-os/pull/758) completed in 11.55 seconds, with 15,908 KiB peak sampled worker-tree RSS. Every byte matched. |
| [BitTorrent](https://github.com/ormastes/simple-os/pull/757) | Private single-file v1, v2 and hybrid loopback fixtures passed. Both peers used libtorrent. No external discovery, public swarms or magnet support. |
| [Tor Browser](https://github.com/ormastes/simple-browser/tree/44ab8b9540be64ce70f6af8ebc73e666b5a283ea/tools/tor) | Follow the signer enrollment guide before using `browser-tor verify` or `launch`. A signed synthetic archive launched and wrong-signer and tamper fixtures were rejected. No upstream GUI, Tor connectivity or anonymity qualification. |
| [Collaboration](https://github.com/ormastes/simple-app-collaboration) | Private package, installed separately with authenticated SPM. See its Matrix guide. Two disposable SDK clients on local Synapse exchanged encrypted text and replayed a withheld acknowledgement without duplication. Two headless clients reopened encrypted stores after process exit, retained peer trust and decrypted offline messages. The test harness held credentials in memory. Recovery across reboot remains open. |

## Earlier storage, resume and remote script checks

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
  quoted arguments, digest checks, cleanup and exit status. The later real SHS
  qualification is recorded above.
* Authorized Collaboration users can test local ordered history, checkpoint
  recovery and replay suppression with opaque references. Matrix transport
  and encrypted delivery still require independent client tests.

## Earlier three-command install evidence

On 2027-01-01 KST a fresh Linux x86-64 install with SPM rc.84.2, compiler
rc.85 and the linked SDK built the three public commands and their helpers.
The installed monitor returned NDJSON and both other commands displayed usage.
The individual PR tests cover [terminal refresh and paging](https://github.com/ormastes/simple-os/pull/747),
[loopback SSH with PTY, quoting, exit status and changed keys](https://github.com/ormastes/simple-caret-suite/pull/109),
[local HTTPS, binary data, digest failures and destination conflicts](https://github.com/ormastes/simple-os/pull/748)
and [helper lookup through PATH](https://github.com/ormastes/simple-os/pull/749).
Later queue and Browser results are recorded above.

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
| P1 | [Caret](https://github.com/ormastes/simple-caret-suite) still needs pane integration and smux attachment with private token handling. Test resize and reconnect across hosts. Integrate process and recovery actions into Monitor and Explorer. Confirm the guest SimpleOS wget route and [Browser](https://github.com/ormastes/simple-browser) share durable transfer semantics with the hosted tools. |
| P2 | Test capture and revocable input on named host pairs. Verify signed upstream Tor Browser launch separately. Exercise FTP, FTPS, SFTP and independent v1, v2 and hybrid torrent peers. [Collaboration](https://github.com/ormastes/simple-app-collaboration) owns encrypted Matrix chat. For CHAT-TEAM test two installed clients, offline replay and one event per transaction after restart. |
| P3 | Qualify virtual displays, encrypted attachments, signed distribution, private file recovery and backup restore. Require zero direct egress on Tor provider failure. Keep torrents outside that profile. |

[Monitor paging](https://github.com/ormastes/simple-os/pull/763) passed on Xvfb.
A 21-frame replay of 10,000 synthetic process records at 0.999 Hz took
12.34 ms p95 from FIFO input to terminal output. Measure live enumeration
and display against the 250 ms target separately. Extend
the scoped scan and transfer results to distinct files and concurrent jobs. For wired 1080p60 at up to 5 ms RTT target p95 input-to-photon within
80 ms. These are proposed gates.
