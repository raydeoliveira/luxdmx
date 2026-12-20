---
name: luxdmx
description: >-
  Zero-driver macOS and Linux LAN lighting CLI and MCP server for Art-Net 4 (UDP 6454) and
  ANSI E1.31 sACN (UDP 5568) with CIE Planckian/duv color math, Lee/Rosco gel presets,
  multi-universe scenes, pre-write snapshots, keep-alive, and timed/signal auto-revert.
  Use when discovering DMX nodes, testing fixture profiles, setting studio lighting
  safely from terminal or AI agents, or restoring prior lighting states.
---

# Skill: LuxDMX (`luxdmx`)

## Install (macOS Apple Silicon & Linux x86_64)
```bash
brew install raydeoliveira/tap/luxdmx
# Or inspect capability manifest directly:
luxdmx --describe
```
On Linux x86_64 (glibc 2.35+; libcurl 4 for Pro license checks only), use Linux interface names such as `eth0` or `lo`.

## Preview a scene offline

Download [scene.json](https://github.com/raydeoliveira/luxdmx/blob/main/examples/scene.json) and work in its folder. The sample targets loopback. Use `lo0` on macOS or `lo` on Linux.

```sh
luxdmx scene --file scene.json --dry-run --sniff-ms 0 --iface lo0 --json
```

For MCP, pass the sample’s `name` and `cues` to `apply_scene` with `dry_run: true`, `sniff_ms: 0` and the same `iface`. Check that `applied` is false. With an `assumed_zero` baseline, the two cues show six changes. Art-Net channels 510–512 become 204, 16, 12. The sACN values on channels 1–3 are 64, 128, 255.

Stop after the preview. Live output needs explicit approval for the target, universes and values. Recheck the live baseline before any write.

## Safe LAN Lighting Workflow
1. Before live output, probe the network. This sends an ArtPoll discovery packet. Skip discovery for the offline example.
   ```bash
   luxdmx probe --json
   luxdmx fixtures --json
   luxdmx gels --json
   ```
2. Solve fixture channels or preview slot diffs with zero UDP packets sent:
   ```bash
   luxdmx solve --gel L201 --dim 80 --fixture aputure-600c-rgbww --json
   luxdmx apply --proto sacn --universe 1 --cct 4600 --dim 50 --dry-run --json
   ```
3. Apply with an automatic pre-write snapshot. Interactively, the look is re-sent while the 15 s `[Y/n]` prompt waits and is reverted unless confirmed. With `--yes` (needed in non-interactive agent calls) there is no confirm window and no auto-revert; add `--hold <s>` to keep re-sending the look for that long:
   ```bash
   luxdmx apply --proto sacn --universe 1 --channels 1=255,2=128 --confirm-timeout 15 --json
   ```

   For approved non-interactive output, this alternative keeps sending for 30 seconds.

   ```bash
   luxdmx apply --proto sacn --universe 1 --channels 1=255,2=128 --yes --hold 30 --json
   ```
   Check `baseline_source` in the result: `assumed_zero` means nothing was sniffed and nothing was sent from this state dir before, so every other channel of the universe was written as 0.
4. Replay saved 512-byte DMX snapshots (on the interface each was captured on) and send E1.31 `Stream_Terminated` (`0x40`) at any time (always Free):
   ```bash
   luxdmx restore --universe 0 --terminate-sacn --json
   ```

## Native MCP Mode
Run `luxdmx mcp` over stdio (JSON-RPC 2.0, batch requests accepted) for `probe_lighting`, `list_fixtures`, `list_gels`, `solve_color`, `apply_dmx`, `apply_scene`, `restore_universe`, and `license_status`. The three write tools (`apply_dmx`, `apply_scene`, `restore_universe`) default to `dry_run: true`; live output needs `dry_run: false` and `confirm: true` as JSON booleans (`0`/`1` are rejected). A live MCP write sends the frame once, with no hold and no auto-revert. Invalid arguments return `isError: true` with an `INVALID_USAGE` JSON body; the server keeps running.

## Exit Codes
- `0` ok | `1` runtime/rollback | `2` usage/validation/missing `--yes` | `3` no nodes/interface, sACN priority conflict, or missing snapshot | `4` macOS Local Network permission or symlink denied | `5` Pro license required (`luxdmx license activate --key <KEY>`) | `130` interrupted (`SIGINT`/`SIGTERM`/`SIGHUP`/`SIGQUIT`): `INTERRUPTED_AFTER_ROLLBACK` if the baseline was re-sent, `INTERRUPTED` if not
