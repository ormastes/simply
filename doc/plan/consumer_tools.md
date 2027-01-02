# Consumer tools

## Install the Linux x86-64 binary preview

The [0.1.0-alpha.1 prerelease](https://github.com/ormastes/simply/releases/tag/tools-v0.1.0-alpha.1)
includes the offline bundle, checksums and individual SPM packages.
Use a new directory with compatible system libraries. The following
installation passed the Browser, transfer, verification and recovery
workflow on Linux x86-64 with SPM rc.84.2.

```sh
mkdir -p "$HOME/consumer-alpha/bin"
for owner in simple-os simple-browser simple-caret-suite; do
    spm install "$owner" --repo=ormastes/simply --tag=tools-v0.1.0-alpha.1 --prerelease --binary-only --install-dir="$HOME/consumer-alpha/bin" || exit 1
done
export PATH="$HOME/consumer-alpha/bin:$PATH"
consumer snapshot --ndjson
```

The optional torrent provider needs a source build. Collaboration remains
a separate private package.

## Build from source on Linux x86-64

Run the [installer](../../scripts/install_consumer_tools.sh) from a Simply
checkout. It downloads the reviewed [SimpleOS](https://github.com/ormastes/simple-os/tree/557e2b5e5aede5628165216894de5ee703c57cbf/tools/consumer),
[Caret](https://github.com/ormastes/simple-caret-suite/tree/5cd0efe6e4d7e228a90fb7219c97c6fd21a3aec2/tools/remote)
and [Browser](https://github.com/ormastes/simple-browser/tree/44ab8b9540be64ce70f6af8ebc73e666b5a283ea/tools)
sources through SPM and builds native commands. Choose a new absolute directory
under a trusted parent. No installed copy is overwritten. Keep the generated
helper executables together in bin.

Set SIMPLE_PROJECT_ROOT to the absolute path of a [Simple release/1.0.0
checkout](https://github.com/ormastes/simple/tree/2f715d75e97656d181b00b167503cf630d2eac75).
Include `tools/counterpart` in sparse SDK checkouts. The installer records
the SDK commit and reference in `sdk.sdn` and carries them into each
archive. A custom checkout can still build. The runtime match flag covers
the reference commit and tracked runtime and counterpart changes only.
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
For an [exact magnet check](https://github.com/ormastes/simple-os/pull/769)
append a quoted minimal magnet to
`torrent receive META LOCAL_PORT FILE SHA256`. The receiver checks all
swarm IDs against the local metainfo before connecting to the selected
loopback peer. This form requires a local metainfo file.

To [retrieve metadata directly](https://github.com/ormastes/simple-os/pull/776)
use `torrent magnet "$EXACT_MAGNET" "$LOCAL_PORT" "$FILE" "$TRUSTED_SHA256"`.
Use a trusted minimal magnet with lowercase hexadecimal topics and an
authorized peer at 127.0.0.1. For a hybrid include both btih and btmh,
in that order. The independent peer test transferred one 16 KiB piece
per format and rejected corrupted metadata and traversal. Public discovery,
multi-piece v2 hash exchange and resumed magnet jobs remain open.

## New in the source build

These additions follow alpha.1. Use the source installer above or the local
preview.5 archives. The alpha.1 binaries retain their original behavior.

* [Background transfers](https://github.com/ormastes/simple-os/pull/767)
  require glibc 2.34 or newer. Choose Start in the desktop manager or
  run `download start JOB_ID`. Use `download background` to launch one
  sequential pass over the current queue. Launch success only confirms
  worker startup. `download watch JOB_ID` displays staged bytes twice per
  second. The count changes as staging files and checkpoints are replaced.
  Check for published before opening a file.
* [Parallel downloads](https://github.com/ormastes/simple-os/pull/775)
  accept one to four slots. Run `download drain 2 16777216` for a foreground
  pass with two 8 MiB/s slots, or `download background 2 16777216` to detach.
  Unused bandwidth stays with idle slots. A failure does not stop the pass.
  A loopback test completed two files totaling 32 MiB in 2.12 seconds at
  that setting. A separate test showed the free slot taking another job
  while its sibling was stalled.
* [X11 pointer motion](https://github.com/ormastes/simple-caret-suite/pull/120)
  uses a live view and `remote grant-motion :N VIEW_GRANT COUNT` on the
  host. Supply 1–60 positions as explicit `X Y` lines to
  `remote motion HOST MOTION_GRANT`. The grant permits movement only,
  at up to 10 Hz for 30 seconds with a five-second idle limit. It does
  not capture the local cursor.
* [X11 dragging](https://github.com/ormastes/simple-caret-suite/pull/115)
  requires a live view. The host issues
  `remote grant-pointer :N VIEW_GRANT drag START_X START_Y`. The viewer uses
  `remote point HOST POINTER_GRANT END_X END_Y`. The single-use grant lasts
  30 seconds. In the private Xvfb test the host released the button after
  viewer loss. A release at the starting point can register as a click.
* [Desktop Trash](https://github.com/ormastes/simple-os/pull/768) is
  opt-in through `consumer-trash desktop-preview FILE` followed by
  `consumer-trash desktop-move FILE PREVIEW_ID`. Keep the new recovery ID
  or use `consumer-trash desktop-list`, then run
  `consumer-trash desktop-restore RECOVERY_ID` in the original directory.
  Use a private, user-owned 0700 working directory with no concurrent
  writers on the same mount as the private desktop trash store. Build
  with the gio-2.0 development files and use a GVfs session. Desktop
  retention policies apply. The [GUI](https://github.com/ormastes/simple-os/pull/770)
  starts in Private Recovery. From Storage → Files, choose Desktop Trash
  and confirm Use Desktop Trash to switch. Cancel is the default.
* [Attended X11 input](https://github.com/ormastes/simple-caret-suite/pull/116)
  supports one arrow key per grant. The host selects a window and key
  with `remote grant-key :N VIEW_GRANT WINDOW_ID Right`. After the viewer
  requests `remote key HOST KEY_GRANT`, the host has 15 seconds to confirm
  the challenge in its terminal. Delivery was tested on private Xvfb
  windows. General keyboard entry and unattended control are unavailable.
* [Collaboration](https://github.com/ormastes/simple-app-collaboration)
  provides a separate named-account lab for authorized users. Follow
  `doc/accounts.md` in that private repository. Local tests covered an
  invitation, a join, two-way encrypted messages and reopening the same
  device. The lab assumes one trusted OS user and one device per account.
  Encrypted file attachments up to 1 MiB passed a local round trip and
  a tampered attachment failed without publication. See the attachment
  section of `doc/accounts.md`. Explicit saves write owner-only plaintext.
  Local search is opt-in per peer and limited to a sealed 20-message
  snapshot. Searches are literal and case-sensitive. Refresh history
  before searching for newer messages. The optional GTK 4 lab opens
  with `chat dana gui sam` for two configured local accounts. See
  `doc/accounts.md` in Collaboration for setup. External servers and
  independent device verification remain open.

## Local binary preview

From the Simply checkout, package a fresh trusted source installation
and install it into another new directory. Use Linux x86-64 machines with
compatible system libraries. Only the first step needs the built tree.
SPM rc.84.2 can install the resulting local archives without a compiler.

```sh
sh scripts/package_consumer_tools.sh "$HOME/consumer-tools" "$HOME/consumer-archives"
sh scripts/install_consumer_preview.sh "$HOME/consumer-archives" "$HOME/consumer-preview"
python3 test/consumer_install_test.py "$HOME/consumer-preview" --background --parallel
sh test/consumer_preview_integrity.sh "$HOME/consumer-archives"
```

The three archives contain 11 executables plus owner licenses and revision
metadata. The optional torrent provider and private Collaboration package
stay separate. Only use archives and SHA-256 sidecars from a trusted source.
SPM rejected a modified archive before installation in the Linux test.
A sidecar detects corruption but cannot establish publisher identity.
Use a separate directory per generation. The installer checks every owner
archive and digest before creating the destination. An incomplete newer
generation blocks installation. Preview.1 through preview.4 remain usable.
Omit `--parallel` on those builds and `--background` on preview.1.
SPM replaces its bin receipt on each install. The installer preserves one
receipt per owner inside the new installation under `receipts/`.

## Desktop and terminal workflows

* [Download Manager](https://github.com/ormastes/simple-os/pull/766)
  opens with `download --gui` or `download --tui`. Use `download list`
  for a snapshot and `download drain` in a second terminal for one
  sequential pass over queued jobs. Refresh to see changes.
* [Remote files](https://github.com/ormastes/simple-os/pull/764) support
  anonymous implicit FTPS and SFTP through an SSH agent. Set SIMPLE_SFTP_USER
  and an absolute SIMPLE_SFTP_KNOWN_HOSTS with verified host keys in
  the worker environment. Plain FTP requires `submit-plaintext-ftp`.
  [Queued FTPS and SFTP transfers](https://github.com/ormastes/simple-os/pull/778)
  can resume with a known length and Linux user xattrs. The worker
  authenticates again and checks the whole SHA-256 before publication.
  A mismatch discards the prefix. Plain FTP restarts at byte zero.
* [File recovery](https://github.com/ormastes/simple-os/pull/765) opens
  from Storage → Files in `consumer --gui` or with
  `consumer-trash --gui DIRECTORY`. The dialog lists up to 200 eligible
  files in a private 0700 directory. Moving a file keeps its disk space
  allocated. Xvfb tests covered stale identities and restore conflicts.
* [Pointer control](https://github.com/ormastes/simple-caret-suite/pull/114)
  requires a separate grant during a live same-account X11 view. On the
  host run `remote grant-pointer :N VIEW_GRANT move` or use `click`.
  On the viewer run `remote point HOST POINTER_GRANT X Y`. The grant
  expires after one action or 30 seconds. Host dependencies include
  Bash, flock and xdotool. Only virtual X11 displays were tested.
* Authorized Collaboration users can follow `doc/chat.md` in the private
  repository for the two-account terminal lab. Restart after a withheld
  acknowledgement and wrong-passphrase rejection passed locally. GnuPG
  seals credentials, drafts and recent history. Other profile files may
  remain readable. Independent account login and device testing remain open.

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

Use [hosted pane commands](https://github.com/ormastes/simple-caret-suite/pull/124)
with an existing named workspace. List references using `remote panes HOST NAME`,
split with `remote split HOST NAME right` or `below`, then attach with
`remote pane HOST NAME REF`. Refresh the list when a reference is stale.
The Linux SSH fixture used tmux. It rejected prefix matches and panes
from another session. Native smux integration is pending.

## Test the installed workflow

Run `python3 test/consumer_install_test.py "$HOME/consumer-tools"` from Simply
with OpenSSL on PATH and a temporary filesystem supporting user xattrs,
birth times and mount IDs. The January 2 Linux x86-64 run used SPM rc.84.2,
compiler rc.85 and the [earlier SDK](https://github.com/ormastes/simple/tree/69a8847290c0c4dccd97c0367067a2ec9939378a). The installer built all three
public packages with the torrent option. Browser submitted a 2 MiB loopback
fixture, Browser observed pause and resume, hosted wget ran the job,
Browser observed publication, and the
monitor verified its SHA-256. Private recovery restored both the original
inode and every byte. No external messages or public peers were needed.

## Preview.5 installation record

The [delivery tracker](../../data/software_delivery_plan.sdn) lists nine
CONSUMER work packages at E2. These rows identify implementations.
They do not qualify guest USERLAND or CHAT-TEAM workflows. Simply reads
the SimpleOS manifest job and the Caret manifest and aggregate spec jobs
on main pushes. Private Collaboration CI is excluded.

On Linux x86-64 kernel 7.0.0-56-generic with glibc 2.43, SPM rc.84.2
and compiler rc.85 built the pinned sources with the SDK above. A local
binary-only installation passed `test/consumer_install_test.py` with
`--background --parallel` and `test/consumer_preview_integrity.sh`.
The loopback fixture used a temporary TLS certificate and private file
recovery. All 11 installed executables matched their build outputs and
the three receipt digests matched their archives. The compiler reported
eight postbuild cache metadata conflicts. Reproducible builds remain
unverified. The independent tiny SDK fixture stopped on a missing header
before the sparse checkout was expanded and remains unqualified.

| Local archive owner | SHA-256 |
| --- | --- |
| simple-os | `e1d4ba45021254444fd1179dffbe08c9b70821d703ee203e737a34ad360cca63` |
| simple-caret-suite | `d6b48913a52b090b50c634e4942ee2819dca1ad924a138c9f4d6cb712079edda` |
| simple-browser | `f71240596dd74e1a24f67aaf6274a353716f3b661ef43f498d49f8a371e609dd` |

## Linux workflow evidence, January 2, 2027 KST

| Workflow | Evidence and limits |
| --- | --- |
| [Monitor](https://github.com/ormastes/simple-os/pull/755) | In an isolated X11 session the GUI switched CPU and RSS ordering, refreshed and opened a storage summary for a six-byte file. The TUI accepts c, m, n, p or q followed by Enter. |
| [Process actions](https://github.com/ormastes/simple-os/pull/760) | `consumer-process terminate PID` previews a user-owned local target, retains a pidfd and requires identity confirmation. Only disposable child processes were tested. No remote or force action. |
| [Recovery](https://github.com/ormastes/simple-os/pull/761) | Use `consumer-trash preview FILE`, `move FILE PREVIEW_ID`, `list` and `restore ID` in a trusted user-owned 0700 directory with other writers stopped. Regular single-link files only. This is a private recovery directory, separate from system trash. No permanent deletion. |
| [Shell](https://github.com/ormastes/simple-caret-suite/pull/111) and [viewer](https://github.com/ormastes/simple-caret-suite/pull/112) | Enroll the trusted host key first. Use `remote shell HOST`, `remote exec HOST uname -s` or `remote run HOST SCRIPT`. Real hosted SHS passed arithmetic and exit status on loopback SSH. `remote share :N` and `remote view HOST GRANT` transferred changing pixels between two virtual X11 displays and refused a second viewer. This view is read-only by default. Separate pointer tests are described above. |
| [Queue](https://github.com/ormastes/simple-os/pull/756), [Browser](https://github.com/ormastes/simple-browser/pull/35) and [hosted wget](https://github.com/ormastes/simple-os/pull/759) | Local TLS tests covered binary publication, worker exclusion, interrupted transfers and reopening job state across processes. [10 GiB fixture](https://github.com/ormastes/simple-os/pull/758) completed in 11.55 seconds, with 15,908 KiB peak sampled worker-tree RSS. Every byte matched. |
| [BitTorrent](https://github.com/ormastes/simple-os/pull/769) | A Python standard-library peer served two pieces each for v1, v2 and hybrid private loopback fixtures. The receiver rejected mismatched magnet IDs and a corrupted piece without publication. The separate magnet command tested one piece per format without a local metainfo file. |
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
| P1 | [Caret](https://github.com/ormastes/simple-caret-suite) still needs GUI pane integration and smux attachment with private token handling. Test resize and reconnect across hosts. Integrate process actions and qualify desktop recovery on physical hosts. Confirm the guest SimpleOS wget route and [Browser](https://github.com/ormastes/simple-browser) share durable transfer semantics with the hosted tools. |
| P2 | Test capture and revocable input on named host pairs. Verify signed upstream Tor Browser launch separately. Qualify remote-file resume across hosts and torrent metadata exchange with external clients. [Collaboration](https://github.com/ormastes/simple-app-collaboration) owns encrypted Matrix chat. For CHAT-TEAM test two installed clients, offline replay and one event per transaction after restart. |
| P3 | Qualify virtual displays, multi-device attachments, signed distribution, private file recovery and backup restore. Require zero direct egress on Tor provider failure. Keep torrents outside that profile. |

[Monitor paging](https://github.com/ormastes/simple-os/pull/763) passed on Xvfb.
A 21-frame replay of 10,000 synthetic process records at 0.999 Hz took
12.34 ms p95 from FIFO input to terminal output. Measure live enumeration
and display against the 250 ms target separately. Extend
the scoped scan and transfer results to distinct files and concurrent jobs. For wired 1080p60 at up to 5 ms RTT target p95 input-to-photon within
80 ms. These are proposed gates.
