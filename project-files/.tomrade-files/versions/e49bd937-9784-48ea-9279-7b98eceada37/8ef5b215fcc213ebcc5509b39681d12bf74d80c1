# M1 demo runbook — three-district fixture

Purpose: reproduce the KUB-43 evidence and perform the gate's **second-person recognition check** without the agent explaining the model first. The screenshot set is sufficient for the recognition check; a live run is optional.

## Evidence on Files

Open these in `Main/KUB-43/`:

1. `m1-three-district-overview.png` — all three district plots, 2560×1440.
2. `m1-factory-client.png` — the real Steam client with GUI, 2304×1440.
3. `m1-smelting-close.png` — Smelting district, 2048×1280.
4. `m1-circuits-close.png` — Circuits district, 2048×1280.
5. `m1-logistics-close.png` — Logistics district, 2048×1280.
6. `m1-smelting-pods-close.png` — workload/pod/inserter detail.

The agent's verification context is in `M1-gate-report.md`. Do **not** show that report's explanatory captions to the second person before the unaided part of the test.

## Second-person recognition check

Choose someone who did not implement the fixture. They may be a developer, operator, or another reviewer. Record who they are and whether they had read the spec, fixture, prototype catalog, or this runbook before the test. A prior read does not have to exclude them, but disclose it.

### Part A — no explanation

Show only the six images, in the order above. Do not define district, node, workload, service, or pod. Do not point at the answers. Ask, in your own words:

1. "What do the three large outlined areas represent? What makes one area distinct from another?"
2. "Where is a workload? What visual grouping suggests that?"
3. "Where is a pod? How is it different from the larger node or service structures?"
4. "Does this look like a factory? Which parts make it read that way?"
5. "What, if anything, is ambiguous or unreadable?"

Record the answers verbatim in `M1-second-person-signoff.md`. The key gate question is whether this person can tell what a **district**, a **workload**, and a **pod** are without being told. A correct guess after a hint is not the same result as an unaided answer; record hints separately.

### Part B — optional interaction

If the images alone are not enough, let the person open the live client and hover/inspect objects or use the map. Do not explain first. Record whether interaction resolves the ambiguity and what they say after it. This part is useful feedback even when the gate passes from the images.

### Pass rule

The second person passes only when their own recorded answers show that they can:

- identify the district plots as distinct areas;
- identify the workload grouping/header and the repeated pod machines; and
- describe the whole fixture as a recognizable factory, with any confusion noted.

A human reviewer decides whether the evidence meets the gate. If it does not, record what was unclear and request changes rather than asking the agent to assert success.

## Optional live reproduction

The agent already ran this path on 2026-12-20. To repeat it:

1. Use the Steam 2.1.25 client at the path recorded in `factorio-demo-capture.md`.
2. Follow that document's isolated server/client launch steps. Keep client and server on the same mod files and use temporary write-data directories.
3. Build the bridge and apply `test/fixtures/three-district.yaml` using `render-fixture` against the loopback RCON address.
4. Join as the real client, wait for `InGame` / `[JOIN]`, teleport to `kt:three-district-factory`, and capture new screenshots.
5. Confirm `/kt-dump three-district-factory` reports 3 zones, 36 entities and 21 links.
6. Check both logs for `ModsMismatch`, `desync`, and errors. Stop only the processes started for this demo.

For automated gate reproduction:

```sh
make build
make test
make lint
make e2e FACTORIO_IMAGE=kubetorio-factorio:gate
make protocol-docs
git diff --exit-code -- docs/PROTOCOL.md
```

`make e2e` must include `TestHeadlessKUB42RenderFixture` and `TestHeadlessKUB41ResyncMarkAndSweep`, both passing. The current-main CI run is linked from `M1-gate-report.md`.

## Human completion report

After the live or screenshot-based session, the human reviewer must record:

- who participated and their role;
- whether any explanation or hint was given before the unaided answers;
- the answers and the reviewer's pass/fail decision;
- any visual or usability problem found; and
- an explicit M1 gate verdict: **accepted** or **changes requested**.

No agent statement in this runbook is a substitute for that report.
