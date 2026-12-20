# KUB-141 — visual quick-reference learning-material evidence

Date: 2026-12-20
Ticket: KUB-141, "Create quick-reference PDF for Kubetorio visual vocabulary"
Repository branch: `kub-141/create-quick-reference-pdf-for-kubetorio`

## Material

Repository artifact:

- `docs/visual-vocabulary/kubetorio-visual-quick-reference.pdf`
- Editable source: `docs/visual-vocabulary/build.py`
- Regeneration and provenance notes: `docs/visual-vocabulary/README.md`
- Regeneration command: `make visual-guide` (Python 3 + Pillow)
- Linked from `docs/prototypes/README.md`

Files copy for the retest: `Main/KUB-43/kubetorio-visual-quick-reference.pdf`.

The two fixture screenshots used by the generator are byte-identical copies of
the existing KUB-43 evidence:

- `m1-three-district-overview.png`, SHA-256 `e56232e48e618923bf3bee85fcd721db2c37c24e01fcf8701f125b83062005a4`
- `m1-smelting-close.png`, SHA-256 `4a2af5e91121afa38a0fd6279d6a150500de8fd6af2021e9851cb98c8eb2af58`

The guide also uses the KUB-36 prototype-catalog assets `node.png`,
`workload.png`, `logistics.png` and `badges.png`.

## Coverage

- District plot, tinted concrete and hazard border.
- Node Yard / node building.
- Workload header and its repeated member pods.
- Service hub and green service route.
- Endpoint inserters.
- Belt/feed-line cue: the M1 fixture draws relationships as lines; `kt-belt`
  is the catalog's physical belt prototype.
- ConfigMap wooden chest, Secret steel chest and PVC storage tank.
- Basic badge meanings: `ready` = green check / running; `pending` = clock.
  M1 stores badge IDs as data rather than world overlays. Full M3 badge
  vocabulary is deliberately left to KUB-60.

## Learning self-check

Page 5 directs the learner to study pages 1–4, then open only the original
KUB-43 overview and Smelting close-up without captions. Expected answers:

1. District: any hazard-bordered tinted plot — Smelting, Circuits or
   Logistics.
2. Workload in Smelting: the `Deployment/smelter` header plus the three
   repeated member machines `smelter-a`, `smelter-b` and `smelter-c`.
3. Pod: exactly one of those repeated assembling machines (for example
   `smelter-b`); the small arm above it is an endpoint inserter, not a pod.

The guide also contrasts the district border (whole namespace), workload
header (line start) and Node Yard (large 5×5 building) with the pod so that a
learner is not relying on size alone.

## Retest handoff

1. Pick someone who did not implement the fixture and disclose prior exposure.
2. Follow `M1-demo-runbook.md`: show the six KUB-43 images in order with no
   explanation and ask Part A verbatim.
3. Record the person's answers and any hints separately in
   `M1-second-person-signoff.md`.
4. A human reviewer decides the recognition result and M1 gate verdict.

Status: the learning material and expected answers are ready for that retest.
No human learner has been recorded as passing it here, and this file is not an
M1 gate sign-off.

## Artifact checks performed

- `make visual-guide` generates a five-page A4 landscape PDF.
- The final PDF has embedded title/author metadata and was rendered/read back
  with macOS Vision OCR; all page copy and callout labels were readable.
- `make build`, `make test` and `make lint` pass.
- Re-running the generator reproduces the same five pages; only the PDF
  creation/modification timestamps change.