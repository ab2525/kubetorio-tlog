# KUB-52 — M2 gate verification report

**Gate:** M2 Live read-only, one context  
**Verified M2 head:** `dcbba7ae5bbca116604a8999b26f272fe789e2d71bb16a15979f9bc367a8ad72`  
**Repository:** `https://github.com/ab2525/kubetorio`  
**Verification date:** 2026-12-21  
**Working branch:** `kub-52/m2-gate-watch-a-rollout-and-sign-off` (clean; no product-code changes)

## Verdict

- **Automated M2 gate:** PASS. `make build`, `make test`, `make lint`, all layout property tests, and all seven M2 live e2e scenarios pass locally on the verified M2 head.
- **Real-client rollout evidence:** CAPTURED. The agent connected the real Steam Factorio 2.1.25 macOS client to the real kind/headless/bridge stack, triggered three real Deployment rollouts, and captured colour stills plus a 20-frame video.
- **Exit artifacts:** COMPLETE. The living spec §4.2 mapping is updated in place, an as-built extract is included, and the layout algorithm plus geography diagram are delivered.
- **Human gate sign-off:** **PENDING.** This was an agent-driven real-client demo, not a human-witnessed demo. A person must review the evidence (and repeat the demo if required) and record the explicit gate verdict. M3 starts only after acceptance.

## 1. Automated verification

Full command output is in `M2-automated-verification.log`.

| Check | Result | Evidence |
|---|---|---|
| `make build` | PASS | Bridge builds. |
| `make test` | PASS | All bridge packages, including headless, kube, layout, model, render and world tests. |
| `make lint` | PASS | `gofmt` and `go vet` for bridge and e2e modules. |
| Layout unit/property suite | PASS | `ok github.com/ab2525/kubetorio/bridge/internal/layout 3.311s` |
| `make e2e-live FACTORIO_IMAGE=kubetorio-factorio:gate` | PASS | `ok github.com/ab2525/kubetorio/bridge/e2e 164.622s` |

The layout property run includes:

- `TestPropertyNoOverlap` — 25 seeds;
- `TestPropertyStabilityCreateDeleteMovesOnlyTarget` — 25 seeds;
- `TestPropertyOverflowNoOverlap` — 10 seeds;
- `TestPropertyDeterministicEventReplay` — 20 seeds;
- `TestPropertyColdStartDeterministic`;
- bbolt persistence, cold-start and `/kt-dump` rebuild tests.

### M2 live e2e scenarios

The local run started a fresh two-node kind cluster, the pinned headless Factorio image and the bridge. Every subtest passed:

| Scenario | Time | Observed result |
|---|---:|---|
| `scale` | 2.37 s | Scale 2→4→2→5→2; cluster-event-to-world p95 **41 ms** against the 2 s budget. |
| `delete-pod` | 6.42 s | Replacement rendered in **213 ms** and reused the victim's freed slot; survivors did not move. |
| `rolling-update` | 31.28 s | Old and new revisions observed together with `new-revision`; old pods then removed; non-pod positions unchanged. |
| `restart-bridge` | 12.35 s | Complete layout signature unchanged. |
| `save-restart` | 14.94 s | Fresh save reproduced the persisted layout exactly. |
| `layout-store-rebuild` | 12.43 s | Deleted bbolt store rebuilt from `/kt-dump`; layout unchanged. |
| `cold-starts-identical` | 24.44 s | Two cold starts produced identical layout signatures. |

The upstream PR #38 CI run also passed `build-test-lint`, `headless-hello` and `live-e2e`: `https://github.com/ab2525/kubetorio/actions/runs/50698700922`.

## 2. Real-client rollout demo

### Setup and identity

- Real client: Steam **Factorio 2.1.25**, macOS, windowed 1600×900, isolated write-data/mod directories.
- Server: disposable loopback kind + headless Factorio + bridge stack, context `kind-e2e`, namespace `kubetorio-e2e`, observe mode.
- Client log reached `InGame`; server logged `[JOIN] ab2525 joined the game`; bridge logged `{"event":"player.join","player":"ab2525"}`.
- No `desync` or `ModsMismatch` was found. Connection/log evidence is in `M2-real-client-logs.log`.
- The demo applied the real `test/e2e/manifests/web.yaml`, with its readiness delay increased from 5 s to 30 s so the old/new overlap could be captured. `kubectl set image` caused the rollout. RCON was used only to teleport/frame the camera and request screenshots.

### Observed rollout

1. Baseline: `Deployment/web desired=2 ready=2 updated=2`, header at `(488, -56.5)`, two old-revision pods at `(493.5, -56.5)` and `(497.5, -56.5)`.
2. Rollout to `kubetorio-e2e-busybox:1.37`: old and new revisions coexisted. The new pod `web-65fd94f69f-rmpq8` carried `["pending","new-revision"]` at `(501.5, -56.5)` while both old pod keys were still present. The Deployment header stayed at `(488, -56.5)`.
3. Settled: both old pod keys were gone, two new pods remained at `(501.5, -56.5)` and `(505.5, -56.5)`, the header again read `desired=2 ready=2 updated=2`, and the `new-revision` marker cleared.

A second rollout back to 1.36 produced the close-up set. A third rollout to 1.37 produced 20 real-client frames over about 28 seconds, encoded as the 10-second, 2 fps `m2-rollout-real-client.mp4`.

The keyed before/during/after oracle records are in `M2-rollout-oracle-evidence.json`. The colour originals are the delivered evidence; no image was generated or redrawn.

### Visual evidence

| File | What it shows |
|---|---|
| `m2-rollout-real-client.mp4` | The real-client rollout sequence. |
| `m2-rollout-filmstrip.png` | Five frames: old/new overlap through settled line. |
| `m2-before-overview.png` | Real-client GUI and baseline world. |
| `m2-rollout-during.png` | Old and new revisions during the first rollout. |
| `m2-after-overview.png` | Settled new revision. |
| `m2-rollout-close-before.png` | Clean close-up before the second rollout. |
| `m2-rollout-close-during.png` | Clean close-up while old/new revisions coexist. |
| `m2-rollout-close-after.png` | Clean close-up after the second rollout. |
| `m2-nameplate-close.png` | District nameplate close-up. |

For an OCR aid, the nameplate close-up was converted to greyscale and thresholded at 35% and read with macOS Vision. Vision returned `kubetorio-eze` for the namespace `kubetorio-e2e`. This is supporting OCR only; the colour screenshot is authoritative.

## 3. Exit artifacts

### Spec §4.2 mapping

The canonical living spec was updated in place:

- `kubetorio-spec.md`
- fileId `da937493-11ea-4371-9332-71426ec209d2`
- versionId `8ff99902ade8de83865f9e8032ceb4e14a1ff024`

The table now distinguishes **live M2 mappings** from M1 prototype/fixture-only objects and later milestones. Corrections include the actual CPU-tier boundaries, container badge/tags without a GUI, the live ReplicaSet rollout-tint semantics, basic Node rendering without M3 lamps/bars, independent Job rows under a CronJob, and the M3 boundary for Service/HPA/storage/events.

A review extract is at `Main/KUB-52/spec-4.2-mapping-M2-as-built.md`.

### Layout algorithm and diagram

- `Main/KUB-52/layout-algorithm.md` — includes first-seen allocation, plot classes, sticky rows/slots, overflow, bbolt state persistence and `/kt-dump` rebuild behavior.
- `Main/KUB-52/layout-algorithm.svg` — geography/allocation diagram referenced by the document.

The canonical `Main/layout-algorithm.md` was also refreshed to the same current content.

## 4. Artifact manifest

| Artifact | fileId | versionId |
|---|---|---|
| Living spec with updated §4.2 | `da937493-11ea-4371-9332-71426ec209d2` | `8ff99902ade8de83865f9e8032ceb4e14a1ff024` |
| §4.2 as-built extract | `1dd8740b-9561-43df-8d6c-6880193ac603` | `4ccf6655ae852f89f08939fd31337dffa2c14bc4` |
| Layout algorithm | `79fa16d5-ec57-42bb-abf6-8e7420496769` | `d8f8612c333e84cf6661f0ed7ceb90a9e32742d9` |
| Layout diagram | `93a6910f-ac9f-46b7-a473-b562b0b28d44` | `9e6727fbf7abb612286acf3a7ab175f629446edf` |
| Demo runbook / human checklist | `07919ce2-7062-4582-8b49-818bad2795a2` | `da22444ce196bcc40fd3444ac33d0a54db3681ce` |
| Automated verification log | `a91bc44a-cada-4eed-8a2e-9983edd21db2` | `52a4215135465b6f8baf0db537f3f6afbcb1e10d` |
| Real-client logs | `0e85d242-243e-4213-9892-1744b90dc58f` | `d7da5f6f4d8dc655821cce58c33705c8eb14696f` |
| Rollout oracle evidence | `b662a8ca-e51a-4c50-9ec3-8492ba8fc539` | `925f17b20c84f9c90c9dee2bc00a3505e74f8cc9` |
| Real-client rollout video | `88e0a6e9-6e1d-4c7a-832e-6d130a98aac2` | `8f8b7f1556bbbea97e611f1b813152eee8567033` |
| Rollout filmstrip | `88360fae-38d5-4eaa-97d9-20c6d57e66ad` | `b6ab126d3c62c2519abaf31c7c6bbab9ab5db59f` |
| Baseline real-client overview | `de9179bd-604d-4d2b-a028-766ef0ad551e` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| During-rollout real-client view | `19c004fd-c506-4d07-ac11-cb574b5de4c3` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| Settled real-client overview | `93491972-729f-4abb-bb76-c65c5c2ed697` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| Close-up before | `bdaedfe4-5d8f-4113-a10a-2fcc9f841340` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| Close-up during | `8f204639-a952-4f15-a42b-6f63e5ea743e` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| Close-up after | `814ef455-6595-4280-9c5c-ac84e291a869` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |
| Nameplate close-up | `7b01120b-7923-439a-9a1b-ce3e3de34252` | `176d20442ee0004d67b8da3a5fbda5c0951bb536` |

`Main/KUB-52/demo/` also contains the exact stack/capture scripts used for the real-client run. They are evidence scripts with this session's absolute paths, not a portable installer.

## 5. Remaining human action

1. Review the video/filmstrip and keyed oracle evidence.
2. Perform the live repeat in `M2-demo-runbook.md` if a recording is not sufficient for the gate.
3. Confirm the rollout is visually understandable and stable, then record an explicit M2 gate verdict on KUB-52.

No offline or human action has been claimed as completed by the agent. The temporary client, compose project, volumes and `kubetorio-m2-demo` kind cluster were cleaned up after capture.