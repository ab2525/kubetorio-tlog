# KUB-43 — M1 gate verification report

Date: 2026-12-20  
Repository: `ab2525/kubetorio` at `cd37883e7aff90928395b2ca2dcc2ded994dc1d575703b1e8c18a0d46764798e` (`main`)  
Gate source: `kubetorio-spec.md` §12, **M1. Protocol and static render**

## Result

The automated gate is green locally and on the current `main` CI run. The exact three-district fixture was applied to a loopback server and rendered by the real Steam Factorio 2.1.25 client; evidence is in `Main/KUB-43/`. The generated protocol reference and the prototype catalog with its screenshots are also delivered.

**The gate is not signed off.** A second person must perform the no-explanation recognition check, and a human must accept the evidence and sign off. This report does not claim either human action.

| Gate part | Status | Evidence |
|---|---|---|
| Round trip | **Verified** | `TestHeadlessKUB42RenderFixture`: fixture applied, `/kt-dump` compared with `ExpectedSnapshot`; 3 zones, 36 entities, 21 links. |
| Idempotent push | **Verified** | Same test: second identical push leaves the complete dump `reflect.DeepEqual` to the first. |
| Kill bridge mid-push, restart converges | **Verified** | Same test: fixture split into 43 envelopes; bridge killed after the first envelope was applied but before its reply, partial state asserted, restarted push converges. |
| Removal via resync | **Verified** | `TestHeadlessKUB41ResyncMarkAndSweep`: omitted entity and then omitted zone are swept; retained records and generation counts checked. |
| Three-district factory rendered in a real client | **Agent-driven evidence captured** | `m1-three-district-overview.png`, `m1-factory-client.png`, district close-ups and pod close-up; `/kt-dump` shows the complete fixture. |
| A second person can identify district, workload and pod without being told | **Pending human** | Use `M1-demo-runbook.md` and record answers in `M1-second-person-signoff.md`. |
| `PROTOCOL.md` generated | **Verified** | Regenerated with `make protocol-docs`; no Git diff; delivered as `Main/KUB-43/PROTOCOL.md`. SHA-256 `bf2f73c9997b39e82474adbbfa162ea8a938894436d27c5025141b0fb388b84f`. |
| Prototype catalog with screenshots | **Verified** | `Main/KUB-43/prototypes/README.md` plus `overview.png`, `district.png`, `node.png`, `workload.png`, `logistics.png`, `badges.png`. |
| Human gate sign-off | **Pending human** | Required before M2 starts. |

## 1. Automated evidence

Local checks at the commit above:

```text
$ make build && make test && make lint
# all bridge packages pass; gofmt check and go vet pass

$ make e2e FACTORIO_IMAGE=kubetorio-factorio:gate
=== RUN   TestHeadlessKUB139BeltUpsert        --- PASS (5.76s)
=== RUN   TestHeadlessKUB39EntityLinkAlertOps --- PASS (5.99s)
=== RUN   TestHeadlessKUB38SurfaceZoneOps     --- PASS (8.98s)
=== RUN   TestHeadlessOracle                  --- PASS (10.37s)
=== RUN   TestHeadlessKUB42RenderFixture      --- PASS (20.74s)
    render_fixture_test.go:100: kill-test envelope limit 280 splits fixture into 43 commands
=== RUN   TestHeadlessKUB41ResyncMarkAndSweep --- PASS (14.21s)
PASS
ok  github.com/ab2525/kubetorio/bridge/internal/headless 66.477s

$ make protocol-docs
# docs/PROTOCOL.md unchanged (git diff --exit-code passes)
```

Current-main GitHub Actions evidence:

- Run [50644211142](https://github.com/ab2525/kubetorio/actions/runs/50644211142), commit `cd37883e7aff90928395b2ca2dcc2ded994dc1d575703b1e8c18a0d46764798e`.
- `build-test-lint`: **success**.
- `headless-hello`: **success**, including `kt-hello OK: mod 0.0.1, protocol 1.0`, `kt-prototypes OK`, `TestHeadlessKUB42RenderFixture` PASS (4.65 s), and `TestHeadlessKUB41ResyncMarkAndSweep` PASS (3.76 s).

The four gate scenarios are in the current CI command (`go test ./internal/headless -run 'TestHeadless' -count=1 -v`), not only in a local ad-hoc run.

## 2. Real-client fixture evidence

The agent ran an isolated loopback server with the exact `test/fixtures/three-district.yaml`, then joined it as `ab2525` with the Steam 2.1.25 macOS client. The server log records `[JOIN] ab2525 joined the game`; the client log reaches `InGame`. No `ModsMismatch` or desync line was found.

After `render-fixture`, `/kt-dump three-district-factory` reported:

```json
{
  "ctx": "three-district-factory",
  "surface": {
    "name": "kt:three-district-factory",
    "label": "Three-District Factory",
    "exists": true,
    "lab_tiles": true,
    "always_day": true,
    "darkness": 0
  },
  "zones": 3,
  "entities": 36,
  "links": 21,
  "storage": {"protocol_version": 1, "entities": 36, "by_unit": 36, "zones": 3, "links": 21, "surfaces": 1}
}
```

Screenshots were captured from the connected real client with `game.take_screenshot`:

- `m1-three-district-overview.png` — all three named district plots in one world view (2560×1440).
- `m1-factory-client.png` — real client with the GUI visible (2304×1440).
- `m1-smelting-close.png`, `m1-circuits-close.png`, `m1-logistics-close.png` — 2048×1280 district close-ups with nameplates.
- `m1-smelting-pods-close.png` — closer workload/pod/inserter detail.

For OCR checking, the district close-up nameplates were cropped, upscaled 300%, converted to greyscale and thresholded to 1-bit at 35%, then read with macOS Vision. The resulting text was `Smelting`, `Circuits`, and `Logistics`. The colour originals remain the delivered evidence; thresholding is only an OCR aid. See `factorio-demo-capture.md` for the reusable launch and OCR procedure.

This is an agent-driven scripted demo of a **real** client, not a human-witnessed demo. Visual recognition without explanation is explicitly left to the human check.

## 3. Artifact audit

- `PROTOCOL.md`: generated from `bridge/internal/protocol`; regeneration at the verified commit left the file unchanged, and the delivered file is byte-identical to that regenerated source. Delivered file ID `c1813f79-d34a-4c13-8bdb-7bb6c7981803`, version `a950eb3bb4964641c23b41d7b58638f2469f9ff9`.
- `prototypes/README.md`: catalog index; file ID `5fc23490-7ad7-4800-b404-4d9706737ddd`, version `9731ffb420b5bf55036fcaaa1f783a6094600d0b`.
- Prototype screenshots: `overview.png`, `district.png`, `node.png`, `workload.png`, `logistics.png`, `badges.png` in the same folder. Their bytes match the committed KUB-36 catalog.
- Fixture and demo evidence: the files named above, copied into project Files and linked by immutable file/version IDs where supported.

## 4. Remaining human action

1. Open the delivered screenshots **without reading the explanatory captions first**.
2. Perform the no-explanation district/workload/pod recognition check in `M1-demo-runbook.md` and record the result in `M1-second-person-signoff.md`.
3. Review the CI run and artifact mapping; optionally run the live demo.
4. Record an explicit M1 gate verdict. Only an accepted human verdict completes the gate and allows M2 to start.
