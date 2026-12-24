# Changelog

## 0.2.3

- The command checks that your Polar key belongs to LuxDMX before it asks for a device seat. The free commands still work without a key.

## 0.2.2

### Linux x86_64 build
- The binary is 14.9 MB instead of 59.9 MB, and the download 5.4 MB instead of 22.8 MB. 0.2.1 linked all of Foundation and its ICU language data; 0.2.2 links only the smaller FoundationEssentials. Commands, options and JSON fields are the same.
- libcurl 4 is needed only to activate or check a Pro license. Everything else, `luxdmx mcp` included, runs without it. If it is missing, `license activate` says so and names the package to install.
- File and JSON errors name the cause, for example `Is a directory` where 0.2.1 printed `The operation could not be completed. (NSCocoaErrorDomain error 256.)`.
- `restore --all` exits `1` (`IO_FAILURE`) when the state directory path is a file, as it does on macOS. On Linux, 0.2.1 exited `3`.

### Both platforms
- When standard output cannot be written, the command prints `[IO_FAILURE] Cannot write to standard output: ...` on standard error and exits `1`. On macOS, 0.2.1 crashed with exit code `134`.
- The license cache format is unchanged, so existing activations stay valid.
- The test suite has 84 tests. All run on macOS; Linux skips 1, the CryptoKit cross-check.

## 0.2.1

### Linux x86_64 build
- `luxdmx-0.2.1-linux-x86_64.tar.gz`, compiled on Ubuntu 22.04 with Swift 6.4.3 and the Swift runtime linked in. It needs glibc 2.35 or newer and libcurl 4 (`libcurl4` on Debian and Ubuntu). Before release, `--version` and an MCP `initialize` + `tools/list` run from the archive in `debian:bookworm-slim` as user `nobody`.
- Every command is built for Linux, and `--iface` takes Linux interface names such as `eth0` or `lo`. The test suite exercises them over the `lo` loopback interface; as on macOS, nothing has been tested against a physical Art-Net or sACN fixture.
- The license cache is signed with HMAC-SHA256 from a bundled SHA-256 implementation (CryptoKit is macOS-only) and keyed by `/etc/machine-id` instead of the Mac's hardware UUID. Where neither exists, as in many containers, the cache is tied only to the config directory. The bundled SHA-256 is checked against FIPS 180-4 and RFC 4231 test vectors, and against CryptoKit on macOS.

### Changed
- Nothing changes on macOS except the version number. The cache key is derived as before, so existing activations stay valid. The confirm prompt is written to file descriptor 2 with `write(2)` instead of `fputs`.
- The test suite builds and runs on Linux: 73 tests, 1 skipped there (the CryptoKit cross-check). All 73 run on macOS.

## 0.2.0

Fixes from the adversarial QA review of 0.1.0. Every item below is covered by a test in `Tests/LuxdmxTests`; nothing in this release was tested against a physical Art-Net or sACN fixture.

### MCP server (`luxdmx mcp`)
- Tool arguments are decoded strictly. Integers must be integral and in range (`1.0` and `1e2` are accepted; `1.5`, `1e30`, `true` and `"1"` are rejected), booleans must be JSON `true`/`false` (`0`/`1` are rejected), and `apply_scene` `cues` must be an array. A bad argument now returns an `isError` result with `INVALID_USAGE` and the server keeps answering. In 0.1.0, `solve_color {"cct":1e30}` (and `universe`, `timeout_ms`, `port_override` values out of `Int` range) trapped, and a non-array `cues` aborted the process.
- `restore_universe` uses the same gate as `apply_dmx` and `apply_scene`: `dry_run` defaults to `true`, and live output needs `dry_run: false` and `confirm: true`. In 0.1.0 it transmitted immediately, with `dry_run` defaulting to `false`.
- JSON-RPC batch requests (a JSON array) get an array of replies. An empty batch gets `-32600`; a batch of notifications gets no reply. 0.1.0 answered every batch with `-32700`.
- Unexpected tool failures are reported as the same `{"code","message","hint"}` JSON as other errors, and a reply that cannot be encoded is answered with JSON-RPC `-32603` instead of being dropped.

### Baseline, sequence numbers and source CID
- When the pre-write sniff sees no live stream, `apply` and `scene` start from the last frame this state directory transmitted on the universe (`tx-u<N>.json`, next to the snapshots). Consecutive applies now merge, and an unconfirmed apply reverts to the previous look instead of all-zero. Results report `baseline_source`: `sniffed`, `last_sent` or `assumed_zero`. Rollback and `restore` update the last-sent frame.
- sACN packets carry a random per-install CID (RFC 4122 v4, `source-cid.json`, created on the first live write). 0.1.0 used one hard-coded CID on every install. A sniffed stream carrying our own CID no longer counts as a rival source.
- Sequence numbers are persisted per universe and protocol, written before each packet is sent, and keep rising across runs (Art-Net skips `0`, which means "sequencing disabled"). 0.1.0 started every run at `1`, so E1.31 receivers could discard the second of two quick runs.

### Keep-alive and `--hold`
- While waiting for confirmation, the target frame is re-sent every 900 ms (sACN) or every 2 s (Art-Net). 0.1.0 sent one packet and then nothing until the confirm window closed.
- New `--hold <seconds>` (0..3600, `apply` and `scene`): after confirmation or `--yes`, keep re-sending the look for that long, then exit. A signal during the hold stops it, leaves the look in place and exits `130` with `INTERRUPTED`.
- Live results include `transmit`: `source_cid_hex`, `packets_sent`, `keepalive_packets`, `hold_ms`.

### Signals, end of input and rollback reporting
- `SIGHUP` and `SIGQUIT` now run the same rollback as `SIGINT` and `SIGTERM`. A `SIGHUP` that the parent process already ignores (for example under `nohup`) stays ignored, so `--hold` keeps running after logout; during a confirm window the hangup still ends stdin, which declines and reverts.
- End of input at the `[Y/n]` prompt (Ctrl-D, closed terminal, closed pipe) declines and reverts. 0.1.0 treated it as consent.
- `reverted` is `true` only if every rollback packet (baseline and each `Stream_Terminated`) was sent. 0.1.0 ignored failed terminate packets.
- Exit `130` reports `INTERRUPTED_AFTER_ROLLBACK` only when the rollback completed, otherwise `INTERRUPTED`. Hints after a failed rollback now say the look was not restored and point to `luxdmx restore`; 0.1.0 always said the snapshot was restored.

### Restore path
- `--target` (and a scene cue's `target_ip`) must be a dotted-quad IPv4 address. It is checked before sniffing and before the snapshot is written; 0.1.0 overwrote the snapshot with the invalid target first.
- `restore` lists unreadable or invalid `u<N>.json` files under `skipped` and restores the rest. Files not named `u<digits>.json` are ignored. In 0.1.0 one bad file made `restore` exit `1` with nothing sent.
- `restore` defaults to the interface recorded in each snapshot and fails with exit `3`, before sending anything, if that interface is gone and no `--iface` is given. Each restored item reports `interface_name`.
- Sends to an explicit broadcast address set `SO_BROADCAST`, and sends to a multicast address set `IP_MULTICAST_IF`. 0.1.0 set them only for implicit default destinations, so restoring a snapshot whose stored target was a broadcast or multicast address failed. Verified by a unit test of the socket-option plan only; no packet was sent off loopback.
- `restore --terminate-sacn` on an Art-Net snapshot sends the sACN `Stream_Terminated` packets to the sACN multicast group (or `--target`), not to the stored Art-Net broadcast address.

### Pre-write sniff
- The default sniff window is 1100 ms for sACN (longer than the 1 s E1.31 keep-alive interval); Art-Net stays at 250 ms. Results report `sniff_ms` and `sources_seen` (one entry per source with priority, CID and frame count).

### Probe and gels
- `probe` merges the separate `ArtPollReply` packets a node sends per BindIndex into one node with the union of its universes. 0.1.0 kept only the last reply.
- Correction gels (CTB, CTO, Plus/Minus Green, R02) now output the Planckian colour of the `cct_k`/`duv` they report. Colour gels (R26, R33, R54, R80, L106, L119, L139) report `cct_k: null`, `duv: null` and `kind: "color"`; on bicolor or CCT/tint fixtures they exit `2`. A gel combined with an explicit `--cct`/`--duv` reports `cct_k: null`.

### License (commercial edition)
- Every Polar.sh request goes through an injectable `LicenseHTTPPort`; the test suite uses a stub and opens no outside connection.
- A cached key whose last successful check is more than 24 hours old is re-validated online with the key, the activation id and the organization id (plus `benefit_id` when one is pinned), and `validatedAtUTC` is refreshed. Pro turns off only after a definitive answer (a 2xx reply that is not `granted`, or a JSON 404), which also deletes the cache, or when no check has succeeded for 14 days. 0.1.0 never re-validated a cached key and dropped to Free 14 days after activation.
- Cache entries carry an HMAC-SHA256 tag keyed by this Mac's hardware UUID. An untagged, edited or copied cache gets no offline grace and needs an online check. Caches written by 0.1.0 have no tag, so the first Pro check after upgrading must reach Polar.sh; until it does, Pro features are unavailable. A `validatedAtUTC` more than 5 minutes in the future gets no grace. This is a deterrent for a client-side check, not copy protection.
- When `LUXDMX_LICENSE_KEY` names a different key than an activated cache, the environment key is validated online but does not overwrite the cache, so the cached activation can still be released.
- The cache keeps the activation id returned by `activate`; a validate reply's license-key id never replaces it.
- Re-activating the same key re-validates the existing activation instead of using another seat. Activating a different key releases the old activation first. `license deactivate` accepts a 2xx reply with an empty body.
- The activation label is `luxdmx-macos`; 0.1.0 sent the computer name.
- The `LUXDMX_POLAR_API_URL` and `LUXDMX_POLAR_ORG_ID` overrides exist only in debug builds.
- The license cache honours `XDG_CONFIG_HOME` (`$XDG_CONFIG_HOME/luxdmx/license.json`, default `~/.config/luxdmx/license.json`).

### CLI
- `--help --json` and `<command> --help --json` print a JSON envelope (`command: "help"`).
- `apply --dim` without `--cct`, `--gel` or `--duv`, on a fixture whose first channel is a dimmer, writes only the dimmer channel. 0.1.0 also wrote 5600 K to the CCT channel.
- `--min-cct` / `--max-cct` without `--cct`, or together with `--channels`, `--fixture`, `--gel` or `--duv`, exit `2`. 0.1.0 ignored them.
- Human-readable apply output shows the baseline source, the sniff window, sources seen and packet counts.

### Tests
- 22 tests became 68 (12 XCTest classes). Tests that run the compiled binary use temporary `HOME`, `XDG_CONFIG_HOME` and `XDG_STATE_HOME` directories and drop `LUXDMX_*` variables; 0.1.0's MCP test read the developer's real `~/.config/luxdmx/license.json`. The fallback to a stale in-tree `.build` binary was removed.

### Docs
- README, `SKILL.md`, `PROJECT.md`, `packaging/llms.txt` and the Polar listing no longer call `scene` execution "atomic" (cues are sent one after another and rolled back together). README, `PROJECT.md`, `llms.txt` and the listing list the live raw-channel MCP writes (`apply_dmx`, `restore_universe` with `confirm: true`) as Free, which is how 0.1.0 and 0.2.0 behave. The listing's claim of verification on `en0` was replaced by the loopback-only disclosure the README carries.

## 0.1.0
- Initial Swift 6 Clean Architecture implementation (`LuxdmxCore`, `LuxdmxAdapters`, `LuxdmxCLI`) with zero external dependencies.
- Added clean-room Art-Net 4 (`ArtPoll`, `ArtPollReply`, `ArtDmx`) and ANSI E1.31-2018 (`sACN` data + `Preview_Data` / `Stream_Terminated`) codecs with strict 12-bit Flags&Length bounds checking.
- Added CIE 1931/1960 UCS Planckian CCT + `duv` tint color science, 10 built-in cinema fixture profiles (Aputure, ARRI SkyPanel, Astera Titan, WLED, generic), and 16 Lee/Rosco gel presets (`solve`, `fixtures`, `gels`, `apply`).
- Added multi-universe atomic `scene` execution, bounded live `watch` delta monitor, hardened Polar.sh licensing (`LUXDMX_EDITION=oss` / `-DOSS_EDITION` compile seam), and JSON-RPC 2.0 stdio `luxdmx mcp` server.
- Fixed red-team defects `STW-008`, `STW-009`, `STW-010` (symlink `lstat` rejection, `O_NOFOLLOW`, E1.31 12-bit length checks, poll-guarded confirmation `read`, simultaneous 2-fd `poll`, loopback target snapshot fidelity, strict CLI flag parsing).
- Added 22 multi-tier unit, fault, PTY `SIGINT`, Polar loopback HTTP, and MCP stdio tests plus deterministic `.tar.gz`, `.mcpb`, Homebrew formula, `SKILL.md`, and `glama.json` release packaging.
