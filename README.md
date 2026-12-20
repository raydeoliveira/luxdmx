# LuxDMX

LuxDMX shows which DMX channels a lighting scene would change before you send it over Art-Net or sACN. Run the free preview from the CLI or an MCP client on an Apple Silicon Mac or x86_64 Linux.

[![raydeoliveira/luxdmx MCP server](https://glama.ai/mcp/servers/raydeoliveira/luxdmx/badges/score.svg)](https://glama.ai/mcp/servers/raydeoliveira/luxdmx)

> **Product Hub:** [raymonddeoliveira.com/software#luxdmx](https://www.raymonddeoliveira.com/software#luxdmx) · **Buy LuxDMX Pro ($29):** [Polar Checkout](https://buy.polar.sh/polar_cl_Gk5jd6VHJSUwKgvf186L8EyTDH8s4OsNmQOvG491AaB?utm_source=github&utm_medium=listing&utm_campaign=luxdmx&utm_content=readme&utm_term=en) · **Verified MCP:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/luxdmx) · **Official MCP Registry:** [io.github.raydeoliveira/luxdmx](https://registry.modelcontextprotocol.io/v0.1/servers?search=raydeoliveira/luxdmx) · **Free Core:** `brew install raydeoliveira/tap/luxdmx`

## Preview a WLED scene without lights

A three-channel RGB light fits at DMX address 510. Move it to 511 and the blue channel falls outside the 512 slots in the universe. Try both addresses without a lighting controller.

```sh
brew install raydeoliveira/tap/luxdmx
luxdmx solve --fixture wled-rgb-3ch --start-channel 510 --gel R26 --dim 80 --json
```

The WLED RGB profile puts red at 510, green at 511 and blue at 512. The R26 gel at 80% gives **204, 16, 12**. Try `--start-channel 511` to see `INVALID_USAGE` and exit code 2.

### Try Art-Net and sACN together

Save [scene.json](examples/scene.json) with **Download raw file** and run this command in the same folder. Use `lo0` on macOS or replace it with `lo` on Linux.

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

Both cues point to `127.0.0.1`. Keep `--dry-run` in the command. It sends no packets and saves no snapshots. With listening disabled and no previous frame, LuxDMX compares each channel against zero (`assumed_zero`). If you have a saved frame, the differences may vary.

| Protocol | Universe on the wire | Channels | Planned values |
|---|---:|---|---|
| Art-Net 4 | 0 | 510–512 | 204, 16, 12 |
| sACN | 2 | 1–3 | 64, 128, 255 |

Look for `data.applied` set to `false`. Omit `--json` for the short report.

```text
[DRY-RUN SCENE] WLED RGB: 2 universe(s) applied=false confirmed=false
```

Why skip sACN universe 1? LuxDMX maps it to the same universe as Art-Net 0. Change the second cue from 2 to 1 and the preview catches the duplicate. Use the free preview to check both cues. To send this scene to both universes, get [LuxDMX Pro ($29 once)](https://buy.polar.sh/polar_cl_Gk5jd6VHJSUwKgvf186L8EyTDH8s4OsNmQOvG491AaB?utm_source=github&utm_medium=listing&utm_campaign=luxdmx&utm_content=readme&utm_term=en).

<details>
<summary>Español · Vista previa de una tira LED</summary>

Prueba una tira LED RGB con WLED sin enviar datos. Guarda [scene.json](examples/scene.json) y ejecuta el comando de vista previa en esa carpeta. Los canales 510, 511 y 512 reciben los valores previstos 204, 16 y 12. Comprueba que `applied` sea `false`.

macOS `lo0` · Linux `lo`

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

</details>

<details>
<summary>Português do Brasil · Simular uma fita de LED</summary>

Para simular uma fita de LED RGB com WLED, salve [scene.json](examples/scene.json) e execute a prévia na mesma pasta. Os valores previstos para os canais 510, 511 e 512 são 204, 16 e 12. Confira se `applied` está como `false`.

macOS `lo0` · Linux `lo`

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

</details>

<details>
<summary>Français · Prévisualiser un ruban LED</summary>

Pour simuler un ruban LED RVB avec WLED, enregistrez [scene.json](examples/scene.json) puis lancez la commande de prévisualisation dans le même dossier. Les canaux 510 à 512 correspondent aux valeurs 204, 16 et 12. Vérifiez que `applied` vaut `false`.

macOS `lo0` · Linux `lo`

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

</details>

<details>
<summary>العربية · معاينة شريط إضاءة</summary>

لمعاينة شريط إضاءة RGB مع WLED، احفظ ملف [scene.json](examples/scene.json) وشغّل أمر المعاينة في المجلد نفسه. القيم المتوقعة للقنوات 510 و511 و512 هي 204 و16 و12 على الترتيب. تأكد من أن قيمة `applied` هي `false`.

macOS `lo0` · Linux `lo`

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

</details>

<details>
<summary>简体中文 · 预览灯带通道值</summary>

要预览 WLED 灯带的 RGB 通道值，请保存 [scene.json](examples/scene.json)，在同一目录下运行预览命令。第 510、511、512 通道的预期值依次为 204、16、12。请确认 `applied` 为 `false`。

macOS `lo0` · Linux `lo`

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

</details>

## Measured Footprint

Measured on Apple Silicon (`arm64-apple-macos14.0`, Swift 6.4.2):

| Metric | Measured Value |
|---|---|
| Stripped binary (`arm64`, commercial) | `1,043,728 bytes` (`1,019 KB`; 0.2.1 was `1,038,320 bytes`) |
| Compressed release tarballs (binary + docs + MCP manifest) | macOS `400 KB`, Linux `5.4 MB` |
| Linux `x86_64` binary (Ubuntu 22.04 CI build, Swift runtime linked in) | `14,913,624 bytes` (0.2.1 was `59,891,448 bytes`); needs glibc 2.35+ |
| External runtime dependencies | macOS: `0` (Swift stdlib, Foundation, CryptoKit, Darwin BSD sockets; all ship with macOS). Linux: the C/C++ runtime, plus libcurl 4 for Pro license checks only |
| `--version` latency (0.2.2; 3 rounds of 15 subprocess runs at load average 16) | median `5.64`, `5.39` and `5.52 ms` per round |
| Automated test suite (84 tests, 15 XCTest classes) | `7.92 s` commercial, `7.90 s` OSS on macOS (UDP loopback, PTY `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`, stubbed Polar HTTP, MCP stdio); the same 84 run in Linux CI, 1 skipped there |

## What It Does / What It Does Not Do

| Capability | Status | Tier |
|---|---|---|
| `probe`: `ArtPoll` discovery + passive UDP `6454`/`5568` sniff | Included | Free |
| `fixtures` & `gels`: 10 cinema fixture profiles (Aputure, ARRI, Astera, WLED) + 16 Lee/Rosco gels | Included | Free |
| `solve`: CIE 1931/1960 UCS Planckian CCT + `duv` tint & gel DMX channel math | Included | Free |
| `apply`: raw `--channels` or 2ch `--cct`/`--dim` single-universe output with snapshot | Included | Free |
| `apply --dry-run` & `scene --dry-run` previews (zero UDP packets, zero state writes) | Included | Free |
| `watch`: bounded passive DMX frame & channel delta capture | Included | Free |
| `restore`: 512-byte snapshot replay on the snapshot's interface + E1.31 `Stream_Terminated` (`0x40`) | Included | Free |
| Read-only & dry-run stdio MCP tools (`luxdmx mcp`), plus live raw-channel `apply_dmx` and `restore_universe` with `confirm: true` | Included | Free |
| Live `apply` with `--gel`, `--duv` tint, or multi-emitter `--fixture` (RGB/RGBW/RGBWW/RGBMA/CCT-Tint) | Included | Pro ($29) |
| Live multi-universe `scene --file`: every cue validated and sniffed first, then sent one after another, all rolled back together | Included | Pro ($29) |
| Pro MCP write tools (`apply_dmx` with gels/fixtures, live `apply_scene`) | Included | Pro ($29) |

**Explicit Non-Goals & Current Verification Limits:**
- **Release binaries for macOS Apple Silicon (`arm64`, macOS 14+) and Linux `x86_64` (glibc 2.35+).** Zero kernel extensions, DriverKit drivers, `libusb`, or FTDI USB-serial bridges.
- **No BLE mesh or proprietary HTTP bridges** (no Sidus Mesh BLE, Hue, or Elgato HTTP APIs; fixtures must speak Art-Net 4 or E1.31 sACN over LAN/Wi-Fi).
- **No GUI timeline editor or 44 Hz continuous chase daemon** in v0.2.2 (`--hold` re-sends a static look; it does not fade or chase); no `ArtAddress`/`ArtIpProg`/RDM node config flashing.
- **Hardware testing disclosure:** Darwin POSIX UDP on `lo0` (and Linux UDP on `lo` in CI), `ArtPoll`/`ArtPollReply` discovery (including a node answering with two BindIndex replies), `ArtDmx` & `E1.31` slot delivery and flags (`Preview_Data 0x80`, `Stream_Terminated 0x40`), keep-alive packets and rising sequence numbers on the wire, PTY `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` and Ctrl-D rollback, atomic `fsync`+`rename` symlink-safe state files, Polar.sh licensing against a stub and a loopback HTTP server, and `luxdmx mcp` stdio JSON-RPC 2.0 are verified by automated tests on loopback only. Broadcast and multicast socket options are covered by a unit test, not by transmitting on a LAN. Physical third-party Art-Net/sACN fixtures have **not** been attached to this host — test live universes with `--dry-run` and `probe` first.

## Install & Uninstall

### Homebrew (Recommended)
The formula installs the macOS build on Apple Silicon (macOS 14+) and the Linux build on x86_64 (glibc 2.35+).
```bash
brew install raydeoliveira/tap/luxdmx
luxdmx --version
```

### From Release Tarball (macOS)
```bash
tar -xzf luxdmx-0.2.3-macos-arm64.tar.gz
shasum -a 256 --ignore-missing -c SHA256SUMS.txt
install -m 755 luxdmx-0.2.3-macos-arm64/luxdmx /usr/local/bin/luxdmx
luxdmx --version
```

### From Release Tarball (Linux x86_64)
```bash
curl -fLO https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.3/luxdmx-0.2.3-linux-x86_64.tar.gz
curl -fLO https://github.com/raydeoliveira/luxdmx/releases/download/v0.2.3/SHA256SUMS.txt
sha256sum --ignore-missing -c SHA256SUMS.txt
tar -xzf luxdmx-0.2.3-linux-x86_64.tar.gz
sudo install -m 0755 luxdmx-0.2.3-linux-x86_64/luxdmx /usr/local/bin/luxdmx
luxdmx probe --json   # Linux interface names, such as eth0 or lo
```

Activating or checking a Pro license on Linux also needs libcurl 4 and CA certificates (`sudo apt-get install -y libcurl4 ca-certificates` on Debian and Ubuntu). Everything else runs without them.

To run the MCP server in a container, build the repository's [Dockerfile](https://github.com/raydeoliveira/luxdmx/blob/main/Dockerfile) with `docker build --platform linux/amd64 -t luxdmx .` and start it with `docker run -i --rm luxdmx`. Docker's default bridge network keeps Art-Net and sACN traffic inside the container network; live output to fixtures needs `--network host` on a Linux host.

### Build From Source (Swift 6, macOS 14+)
```bash
# Commercial build (Free Core + Polar.sh Pro activation):
swift build -c release
swift test

# Open-Source Edition build (all features unlocked, no license code, no network calls):
LUXDMX_EDITION=oss swift build -c release
LUXDMX_EDITION=oss swift test
```

### Uninstall
```bash
rm -f /usr/local/bin/luxdmx
rm -rf ~/.config/luxdmx ~/.local/state/luxdmx   # or $XDG_CONFIG_HOME/luxdmx and $XDG_STATE_HOME/luxdmx
```

## Quick Start

### 1. Probe LAN Interfaces & Discover Nodes
```bash
luxdmx probe --timeout-ms 300 --json
```
Real output on Apple Silicon Mac:
```json
{"command":"probe","data":{"artnet_nodes":[],"interfaces":[{"broadcast":"192.168.139.255","ipv4":"192.168.139.3","isLoopback":false,"isPointToPoint":false,"isUp":true,"name":"bridge100"},{"broadcast":"192.168.7.255","ipv4":"192.168.4.27","isLoopback":false,"isPointToPoint":false,"isUp":true,"name":"en0"},{"broadcast":"192.168.7.255","ipv4":"192.168.4.28","isLoopback":false,"isPointToPoint":false,"isUp":true,"name":"en5"},{"ipv4":"127.0.0.1","isLoopback":true,"isPointToPoint":false,"isUp":true,"name":"lo0"}],"observed_universes":[],"selected_interface":{"broadcast":"192.168.7.255","ipv4":"192.168.4.27","isLoopback":false,"isPointToPoint":false,"isUp":true,"name":"en0"}},"error":null,"ok":true,"schema_version":1}
```

### 2. Solve Cinema Gels & Multi-Emitter DMX Channels
```bash
luxdmx solve --gel L201 --dim 80 --fixture aputure-600c-rgbww --json
```
Real output:
```json
{"command":"solve","data":{"cct_k":5700,"dim_percent":80,"duv":0,"fixture_id":"aputure-600c-rgbww","fixture_mode":"rgbww","gel_code":"L201","linear_rgb":{"b":0.8038698908154983,"g":0.8704427568978101,"r":1},"start_channel":1,"updates":[{"channel":1,"value":40},{"channel":2,"value":14},{"channel":3,"value":0},{"channel":4,"value":35},{"channel":5,"value":129}]},"error":null,"ok":true,"schema_version":1}
```
Correction gels (CTB, CTO, Plus/Minus Green) output the Planckian white at the `cct_k`/`duv` they report. Colour gels such as `R26` report `"cct_k":null` and need an RGB-capable fixture:
```json
{"command":"solve","data":{"cct_k":null,"dim_percent":80,"duv":null,"fixture_id":"generic-rgb-3ch","fixture_mode":"rgb","gel_code":"R26","linear_rgb":{"b":0.06,"g":0.08,"r":1},"start_channel":1,"updates":[{"channel":1,"value":204},{"channel":2,"value":16},{"channel":3,"value":12}]},"error":null,"ok":true,"schema_version":1}
```

### 3. Dry-Run Preview, Live Apply, Multi-Universe Scene & MCP

With LuxDMX installed, add the [agent instructions](SKILL.md) to your project for fixture lookup and DMX scene previews.

```sh
npx skills add raydeoliveira/luxdmx
```

```bash
# Free preview of a single universe
luxdmx apply --proto sacn --universe 1 --cct 4600 --dim 50 --dry-run --json
```

For a [two-universe preview](#try-art-net-and-sacn-together), download [scene.json](examples/scene.json). Start the local MCP server with `luxdmx mcp`.

### Live output and recovery

Check the interface, universe and existing channel values before sending a cue. Run only the command you intend to use.

```bash
# Interactive output with a 15-second confirmation window
luxdmx apply --proto sacn --universe 1 --channels 1=255,2=128 --confirm-timeout 15 --json
```

The non-interactive alternative sends the same values for 60 seconds. **`--yes` skips confirmation and auto-revert.**

```bash
luxdmx apply --proto sacn --universe 1 --channels 1=255,2=128 --yes --hold 60 --json
```

To restore the saved frame on the original interface and end the sACN stream, use canonical universe 0 for sACN universe 1.

```bash
luxdmx restore --universe 0 --terminate-sacn --json
```

Activate Pro with `luxdmx license activate --key <YOUR_POLAR_KEY>`. See [network use](#network-use-commercial-edition).

## Safety & Rollback

`apply` and `scene` run this chain. `--yes` (and MCP `confirm: true`) skips the confirm window, so there is no auto-revert; `restore` replays snapshots with no confirm window.
1. **Non-TTY Fail-Closed**: Refuses live output when stdin is non-interactive unless `--yes` or `--dry-run` is explicitly passed (exit `2`). `--target` must be a dotted-quad IPv4 address (exit `2`), checked before anything is written.
2. **Pre-Write Sniff & Priority Protection**: Listens for live frames (default `1100 ms` for sACN, `250 ms` for Art-Net; `--sniff-ms` overrides) and reports every source seen (`sources_seen`). A foreign sACN source with a higher priority blocks the write (exit `3`, `SACN_PRIORITY_CONFLICT`); a stream carrying this install's own CID does not.
3. **Baseline**: The sniffed look if a live stream was seen, else the last frame this state directory sent on the universe, else all zero. JSON output names it in `baseline_source` (`sniffed`, `last_sent`, `assumed_zero`), so consecutive applies merge instead of blanking the other channels.
4. **Dry-Run Zero-Packet Invariant**: `--dry-run` outputs exact per-slot diffs while sending `0` UDP packets and leaving disk state untouched.
5. **Symlink-Safe State Directory**: Rejects symlinks via `lstat` (exit `4`) and writes with `O_EXCL | O_NOFOLLOW`, `0600` mode, `fsync`, and `rename` into `$XDG_STATE_HOME/luxdmx/snapshots/` (default `~/.local/state/luxdmx/snapshots/`): the pre-apply snapshot `u<N>.json`, the last-sent frame and sequence counters `tx-u<N>.json`, and the random sACN source CID `source-cid.json`.
6. **Keep-Alive, Timed & Signal-Safe Auto-Revert**: While the `[Y/n]` prompt waits (`--confirm-timeout`, default `15 s`) the look is re-sent every `900 ms` (sACN) or `2 s` (Art-Net) with rising sequence numbers. Timeout, `n`, end of input (Ctrl-D), or `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT` (a `SIGHUP` already ignored via `nohup` stays ignored) re-sends the baseline frame (sACN: plus 3 `Stream_Terminated` (`0x40`) frames). `reverted` is `true` only if every rollback packet was sent.
7. **Manual Restore**: `luxdmx restore` replays saved snapshots on the interface each was captured on (`--iface` overrides), skips and lists unreadable files, and sends E1.31 termination on demand.

## Exit Codes & CLI Contract

Every command accepts `--json` (before or after the subcommand) and emits `{"schema_version":1,"ok":true|false,"command":"...","data":...,"error":...}` to `stdout` (diagnostics only on `stderr`). Run `luxdmx --describe` for the full JSON capability manifest or `luxdmx --help` for full usage.

| Exit Code | Meaning |
|---|---|
| `0` | Success (`"ok": true`) |
| `1` | Runtime/socket error, corrupt snapshot, or auto-rollback triggered |
| `2` | Invalid CLI usage, universe/channel/CCT bounds, or missing `--yes` on non-TTY |
| `3` | No reachable interface, sACN priority conflict, or missing snapshot |
| `4` | Local Network permission denied (`EACCES`/`EPERM`) or symlink rejected |
| `5` | Pro license required or invalid/expired Polar.sh key (omitted in `LUXDMX_EDITION=oss`) |
| `130` | Interrupted by `SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`. `error.code` is `INTERRUPTED_AFTER_ROLLBACK` when the baseline was re-sent, `INTERRUPTED` when it was not (for example during `--hold`, which leaves the look in place) |

## Network Use (Commercial Edition)

LuxDMX sends no usage telemetry. The only traffic that leaves the LAN is the Pro license check to `api.polar.sh`:
- `license activate` sends the key, the organization id and the label `luxdmx-macos` (the same label on Linux; never the computer name). Re-activating the same key re-validates the existing activation instead of using another seat; activating a different key releases the old one first.
- When the last successful check is more than 24 hours old, the next Pro check (a live Pro feature, `license status`, or MCP `license_status`) re-validates the cached key, sending the key, the activation id and the organization id. While Polar.sh is unreachable, each Pro check tries again (5 s timeout).
- If Polar.sh cannot be reached, Pro keeps working for 14 days after the last successful check. A definitive answer that the key is revoked, disabled or unknown turns Pro off and deletes the local cache.
- The cache (`$XDG_CONFIG_HOME/luxdmx/license.json`, default `~/.config/luxdmx/license.json`) carries an HMAC tag keyed by this Mac's hardware UUID (on Linux, by `/etc/machine-id`; where neither exists, as in many containers, only the config directory ties it to the host); a hand-written or copied cache gets no offline grace. This deters casual edits; it is a client-side check, not copy protection.
- The `LUXDMX_EDITION=oss` build has no license code and makes no network calls.

## License & Support

- Commercial binary distribution is licensed under [LICENSE](COMMERCIAL_LICENSE.md) (Free Core + `$29` one-time Perpetual Pro license via [Polar.sh](https://buy.polar.sh/polar_cl_Gk5jd6VHJSUwKgvf186L8EyTDH8s4OsNmQOvG491AaB?utm_source=github&utm_medium=listing&utm_campaign=luxdmx&utm_content=readme&utm_term=en), valid for up to 3 personal Macs; works offline for up to 14 days between license checks, as described above).
- Security & vulnerability disclosure: [SECURITY.md](SECURITY.md).
- AI Agent integration docs: [SKILL.md](SKILL.md) and [server.json](server.json).

Documentation, packaging manifests, Dockerfiles, and skill files in this public distribution repository are licensed under the [MIT License](LICENSE). Compiled release binaries, private source code, and hosted Pro/API services remain proprietary under [COMMERCIAL_LICENSE.md](COMMERCIAL_LICENSE.md).
