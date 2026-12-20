# KUB-34 — M0 gate verification report

Date: 2026-12-20  
Repository: `ab2525/kubetorio` @ `cd37883e7aff90928395b2ca2dcc2ded994dc1d575703b1e8c18a0d46764798e` (`main`)  
Gate source: spec §12 "M0. Spikes and skeleton"

## Result

All three M0 gate parts have been exercised and evidenced. **Human sign-off is
still required**; this report does not sign off the gate. No code changes were
needed and no PR was opened (the ticket has no Git/PR requirement).

| Gate part | Status | Evidence |
|---|---|---|
| Automated: CI boots pinned headless server, calls `/kt-hello` over RCON, gets protocol version | **Verified** | Local `make e2e` + `test/e2e/kt-hello.sh`; main CI `headless-hello` success |
| Demo: real client on the dev server standing on an empty lab-tile surface | **Verified (agent-driven real client)** | Steam 2.1.25 client joined as `ab2525`; stood at `kt:m0-demo` on `lab-dark-1`; screenshots attached |
| Artifacts: spikes, VERIFY resolutions, budgets, pins | **Verified** | `docs/spikes/S1`–`S10`, `docs/DECISIONS.md`, pins below |

## 1. Automated gate

Run locally against the pinned image built from this commit:

```text
$ make e2e FACTORIO_IMAGE=kubetorio-factorio:gate
=== RUN   TestHeadlessKUB139BeltUpsert        --- PASS (19.68s)
=== RUN   TestHeadlessKUB39EntityLinkAlertOps --- PASS (8.68s)
=== RUN   TestHeadlessKUB38SurfaceZoneOps     --- PASS (4.26s)
=== RUN   TestHeadlessOracle                  --- PASS (4.83s)
=== RUN   TestHeadlessKUB42RenderFixture      --- PASS (5.43s)
=== RUN   TestHeadlessKUB41ResyncMarkAndSweep --- PASS (5.03s)
PASS
ok  github.com/ab2525/kubetorio/bridge/internal/headless  48.676s

$ KUBETORIO_FACTORIO_IMAGE=kubetorio-factorio:gate \
  KUBETORIO_BRIDGE=bridge/bin/kubetorio test/e2e/kt-hello.sh
{"mod":"kubetorio","mod_version":"0.0.1","protocol_version":"1.0","generations":{}}
kt-hello OK: mod 0.0.1, protocol 1.0
```

The image build verified the pinned tarball checksum
(`78da2f5a…5688f3ae: OK`). GitHub Actions run `50644211142` on the same
commit also completed successfully with both `build-test-lint` and
`headless-hello` green.

## 2. Real-client demo

Performed on 2026-12-20 with the official Steam macOS client, Factorio
**2.1.25**, using an isolated client mod directory containing the exact
`dist/kubetorio_0.0.1.zip` and the server's mod list (`base` + `kubetorio`;
`elevated-rails`, `quality`, `recycler`, `space-age` disabled). The server was
the dev image `kubetorio-factorio:dev` with the compose entrypoint and
unmodified `deploy/compose/server-settings.json`
(`require_user_verification=true`, `game_password=kubetorio`,
`auto_pause=true`); only RCON was additionally published on host loopback for
automation.

Sequence and observed results:

1. `surface.ensure` applied through `kubetorio render-fixture` with a fixture
   containing only `ctx: m0-demo`, `label: M0 Empty Lab`.
   `/kt-dump m0-demo` reported `surface.name=kt:m0-demo`, `lab_tiles=true`,
   `always_day=true`, `darkness=0`, `enemy_count=0`,
   `tile_counts.lab=25088`, `entities=[]`, `zones=[]`.
2. The real client joined `127.0.0.1:34197` with the game password. Server
   log: `2026-12-20 15:42:43 [JOIN] ab2525 joined the game`. No
   `ModsMismatch` or desync line appeared in the client log.
3. The joined player was teleported to the empty surface; RCON returned
   `teleport=true`, then:

   ```text
   surface=kt:m0-demo tile=lab-dark-1 pos=0.0,0.0 darkness=0 always_day=true
   ```

4. Two 1280×720 client screenshots were captured through
   `game.take_screenshot` (world-only and with GUI) and are attached:
   `m0-gate-demo-world.png`, `m0-gate-demo-gui.png`.

This was an agent-driven scripted demo of a **real** client, not a claim that
a human witnessed it. A human should review the evidence and, if a witnessed
demo is desired, follow `M0-demo-runbook.md` before signing off.

## 3. Artifact audit

### Spike write-ups

All ten M0 spikes have write-ups in `docs/spikes/` (S10 was optional and was
also completed):

| Spike | Ticket | Write-up |
|---|---|---|
| S1 RCON size/throughput | KUB-23 | `S1-rcon.md` |
| S2 replication/no desync | KUB-24 | `S2-replication.md` (+ screenshot) |
| S3 payload encoding | KUB-25 | `S3-encoding.md` |
| S4 pod prototype/UPS | KUB-26 | `S4-pod-prototype.md` |
| S5 surfaces/teleport/charting | KUB-27 | `S5-surfaces.md` |
| S6 private mod sync/join | KUB-28 | `S6-mod-sync.md` |
| S7 RCON while auto-paused | KUB-29 | `S7-auto-pause.md` |
| S8 mining events/same-tick | KUB-30 | `S8-mining.md` |
| S9 read visibility | KUB-31 | `S9-visibility.md` |
| S10 UDP stability (optional) | KUB-32 | `S10-udp.md` |

### Every VERIFY in spec §3–7 is resolved in `docs/DECISIONS.md`

| Spec VERIFY | Resolution |
|---|---|
| §3 RCON commands replicated as input actions | KUB-24 / S2: server/client counters and storage converged, 2,010 common ticks with zero mismatches, no desync; KUB-33 sweep |
| §3 latest stable version / pin | KUB-22, KUB-33, then KUB-138: stable 2.1.25; pin moved from 2.0.77 to 2.1.25 (ADR 0008) |
| §3 mod-list default | KUB-33: default enables `space-age`, `quality`, `elevated-rails` (2.1 also `recycler`); explicit disabling list is required |
| §4.1 `generate_with_lab_tiles`, `always_day` | KUB-27 / S5: lab-dark-1 chunks, darkness 0; demo re-confirms on 2.1.25 |
| §6.1 actual RCON packet limit | KUB-23 / S1: Source 4096 cap does not apply; ~100 MiB inbound; policy stays 3500-byte payload |
| §7.1 pod prototype choice | KUB-26 / S4: assembling machine + void energy + hidden recipe; 60.00 UPS at 5,000 |
| §7.2 event handler names | KUB-33: `defines.events` names confirmed; `on_entity_destroyed` is gone; `register_on_object_destroyed` exists |
| §7.2 chunk generation/chart rule | KUB-27 / S5: request + force generate; `force.chart` is async and needs a connected player; generate/chart once per zone |

The `kubetorio-spec.md` copy in project Files still shows the original
`**VERIFY**` labels as historical markers; the gate asks for resolution in
`DECISIONS.md`, and every one of those resolutions is present there (KUB-33
entry, plus the spike entries above). KUB-33 also records the corresponding
spec updates.

### Performance budgets revised from measurements

`docs/DECISIONS.md` (KUB-33) revises §10: initial render of 2,000 entities
**under 10 s** (was 30 s); new XL 16×16-chunk zone **under 1 s**; cluster
event to visible p95 **under 2 s** (unchanged); server UPS at 5,000 pods
**≥55** (unchanged, S4 measured 60.00); bridge memory **<500 MB** (unchanged,
not measurable until M2 informers); full resync unchanged (always). M6
enforces these.

### Pinned versions recorded and present in the tree

- Factorio headless **2.1.25**, SHA-256
  `78da2f5aa99e9e0af7586d6bf82c04aae91165d53036720dabb26e855688f3ae`
  (`deploy/compose/Dockerfile.factorio`, verified again during this gate's
  image build); ADR 0008 supersedes the old 2.0.77 pin.
- Mod `kubetorio` **0.0.1**, `factorio_version` `2.1`, `base >= 2.1`
  (`mod/kubetorio/info.json`). `deploy/compose/mod-list.json` explicitly
  disables `recycler`, `space-age`, `quality`, `elevated-rails`.
- Go **1.21** (`bridge/go.mod`), bridge image `golang:1.21-alpine` build,
  `alpine:3.20` runtime.
- CI actions `actions/checkout@v4`, `actions/setup-go@v5`, `ubuntu-latest`.
- Not pinned yet: kind/node image and kubectl, deferred to the first M2
  ticket that depends on a Kubernetes version (as recorded in DECISIONS.md).

The prior-art search was repeated on 2026-12-05 (KUB-33): no project renders
Kubernetes inside Factorio; `kubetorio` remains free on the mod portal.

## Remaining human action

1. Review this report, the two screenshots, and the artifact mapping.
2. Optionally repeat the witnessed demo using `M0-demo-runbook.md`.
3. Sign off the M0 gate. M1 starts after sign-off; this ticket must not be
   treated as complete until that sign-off happens.