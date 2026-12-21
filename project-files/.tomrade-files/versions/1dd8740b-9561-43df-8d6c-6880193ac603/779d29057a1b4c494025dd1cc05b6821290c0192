# Spec §4.2 — M2 as-built mapping

Extract from the updated living spec `kubetorio-spec.md` (Files version `8ff99902ade8de83865f9e8032ceb4e14a1ff024`). The canonical spec has been updated in place; this extract is a review convenience.

### 4.2 Resource mapping

**M2 as-built status (KUB-52, verified 2026-12-21).** “Live” means the
read-only informer → model → layout → render pipeline emits the object for the
one M2 context. The M1 fixture and prototype catalog also contains later
objects; those are visual/fixture evidence, not live M2 mappings. Where a
native Factorio behavior carries meaning (belts, inserters, beacons), the
target design uses the real prototype type. Where it does not, use
`simple-entity-with-owner` with borrowed vanilla graphics.

| Kubernetes | Factorio mapping | M2 status | Reality and remaining work |
|---|---|---|---|
| kubecontext | Surface `kt:<context>` | **Live, one context** | Lab-tile, always-day surface with the context label. The multi-context lobby, context terminal/teleport and disconnect handling are M4. |
| Namespace | Walled district | **Live** | Concrete plot, hazard border, nameplate and map tag; tint is a hash of the namespace name. Protected/system namespaces use the System Quarter. The zone's `kt-namespace-seen` / `kt-namespace-unseen` flag preserves first-seen plot sizing across a `/kt-dump` rebuild. |
| Node | Large building in the Node Yard | **Live, basic** | `kt-node`, grouped by the configured node-pool label and placed in stable pool rows/slots. Name and pool are carried as tags. Condition lamps, capacity bars and cordon hazard tiles are M3. |
| Deployment | Assembly line with a header building | **Live** | `kt-workload-header` shows `desired=… ready=… updated=…` plus a `ready` badge when desired > 0 and all three counts agree. Owned pods fill the Deployment's row(s). |
| StatefulSet | Assembly line, indexed slots | **Live** | `kt-workload-header` with the same counts. Layout slot index is the pod ordinal, so ordinals remain stable as the workload grows. |
| DaemonSet | Assembly line, node-indexed slots | **Live** | `kt-workload-header` with desired/ready/updated counts. Layout slot index comes from the node's Node Yard index; the pod label and `node` tag also name its node. Dedicated per-slot node labels/highlighting remain later work. |
| ReplicaSet | Not drawn | **Live** | ReplicaSets are followed through to their Deployment for layout and rollout identity. While old and new revisions coexist, pods on the current revision carry the `new-revision` badge and cyan tint; a settled line is not left tinted. |
| Pod | Assembling machine | **Live** | One 3×3 `kt-pod-1`, `kt-pod-2` or `kt-pod-3`, selected by effective CPU request (up to 1 core, over 1–2 cores, over 2 cores, including init-container/overhead rules). Phase and badges follow §4.3. Bare pods use the synthetic loose-pods row, which has no header. |
| Container | Badge and tags | **Partial** | More than one container adds a `containers-N` badge; every pod carries a `containers` count tag. There is no live pod-inspect GUI in M2. |
| Job | One-shot machine | **Live** | `kt-job` header reports pending/running/succeeded/failed, `succeeded=<n>` and, for fixed-completion Jobs, `/<completions>`; completion badges/dark treatment are applied by the mod. Its pods use ordinary pod machines. API TTL/history removes old Jobs. |
| CronJob | Header with a clock | **Live** | `kt-cronjob-header` shows the schedule and `clock` badge, with running/suspended status and tags. In M2 each Job it creates has its own workload row; Jobs are not attached to the CronJob header's row. |
| HPA | Beacon beside the workload header | **Not live (M3)** | No HPA informer or live entity yet. Target GUI remains min, max, current and target metric. |
| Service (ClusterIP) | Hub plus a feed belt along the workload line | **Not live (M3)** | M1 prototypes/fixtures exist. Live EndpointSlice-driven hub, belt and one-inserter-per-ready-endpoint behavior is M3. |
| Service (NodePort) | ClusterIP mapping plus a dock in the district wall | **Not live (M3)** | Dock and node-port label are M3. |
| Service (LoadBalancer) | ClusterIP mapping plus an Internet Edge station | **Not live (M3)** | External IP/hostname or `pending` display is M3. |
| Ingress / Gateway | Station on the Internet Edge | **Not live** | Ingress is M3; Gateway remains a design target to schedule. Host/path GUI and lines to backing services are not in M2. |
| ConfigMap | Wooden chest in the district warehouse strip | **Not live (M3)** | Prototype/fixture only in M2. M3 adds metadata mapping and consumer highlighting; no config payload is needed for the chest. |
| Secret | Steel chest, locked | **Not live (later)** | Prototype/fixture only. No Secret informer is in M2 or M3 scope. When implemented: metadata only, off by default (§9), never fetch data. |
| PVC | Storage tank in the district warehouse strip | **Not live (M3)** | Prototype/fixture only in M2. Mount links and phase colouring are M3. |
| Warning Event | Map alert at the involved object | **Not live (M3)** | No Event informer or alert mapping in M2; M3 adds deduplication and expiry. |
| CPU usage | Pollution emitted at the pod's position | **Not live (optional M6)** | Target behavior remains an optional load heat map. |
| Argo CD Application (V3) | Named zone overlay | **Not live (V3)** | Sync/health badges and missing-resource ghosts remain V3 scope. |
| Pending node (V4) | Ghost foundation in the Node Yard | **Not live (V4)** | Plan/apply/join/ready progression remains V4 scope. |

The feed-belt design is deliberate and remains the M3 target. A row of
machines with a belt and inserters is the most recognizable shape in Factorio,
the belt is trivially routable because it runs parallel to the row, and “this
pod has no inserter” is an immediately readable way to say “not in the
endpoints list”. It is not a live M2 Service mapping.

For the M3 Service implementation, a workload row will show one service as a
belt: the first service seen that selects it. Additional services, and
services whose endpoints span several workloads, will be drawn as lines with
`rendering` and listed in the GUI.

Pods live in their namespace's district, not on their node, because the
namespace view is the one people navigate by. In M2 the pod-to-node
relationship is visible in the pod label (`Pod/<name> @ <node>`) and the
`node` tag. The node's pod list, selection highlighting and the line from a
pod to its node require the later inspect/GUI work.

