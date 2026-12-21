# Kubetorio: Kubernetes Rendered as a Factorio Factory

Working title. Rename freely; the string `kt` is used as the prefix for commands, prototypes, and config.

Status: design spec, nothing built. Drafted 2026-12-01. Written to be handed to a coding agent and worked milestone by milestone.

---

## 0. How to use this document

For the coding agent:

1. Work one milestone at a time, in order. Do not start a milestone until the previous gate has passed.
2. Every gate has three parts: automated checks (CI green), a human demo (a person looks at it in the real client), and exit artifacts (docs). All three are required.
3. Anything marked **VERIFY** is an assumption that has not been confirmed against the pinned Factorio version. Confirm it in the Lua API docs or with a spike before building on it, and record the answer in `docs/DECISIONS.md`.
4. Do not trust recalled Factorio API names. The API was renamed between 1.1 and 2.0 and most examples online are 1.1. Check https://lua-api.factorio.com/latest/ every time. Known renames (**VERIFY** each): `global` became `storage`; `game.table_to_json`, `game.json_to_table` and `game.write_file` moved to `helpers.*`; `script.register_on_entity_destroyed` became `script.register_on_object_destroyed`.
5. When a decision in this spec turns out to be wrong, change the spec in the same PR as the code and add a line to `docs/DECISIONS.md` saying why.
6. A PR is done when: its behavior has an automated test, any new world state is visible in `/kt-dump`, the docs it touches are updated, and it leaves no new unresolved **VERIFY**.

---

## 1. What we are building

A Factorio multiplayer server whose world is a live rendering of one or more Kubernetes clusters. You connect with the normal Factorio client, walk around your cluster, and act on it with normal Factorio verbs.

| Version | Capability | One-line test |
|---|---|---|
| V1 | Render the cluster. Destroy things. | Mine a pod's machine; its ReplicaSet builds a new one in front of you. |
| V2 | Build and deploy. | Place a workload, fill in a form, press Deploy; pods appear. |
| V3 | Argo CD integration. | An OutOfSync app shows as ghosts; pressing Sync builds them. |
| V4 | Terraform integration. | Place a node foundation; a plan appears; approve it; a node joins. |

Each kubecontext is its own Factorio surface. A lobby surface has one teleport pad per context.

### Non-goals

- A public server. This is a private tool behind a trusted network.
- Rendering every CRD. Core workload, networking, and storage kinds only, until V3 adds Argo CD Applications.
- Simulating traffic. Belts show topology. Item flow is cosmetic unless a metrics source is configured.
- Replacing kubectl. It is a visualization and a toy that happens to have real write access, which is why section 9 exists.

---

## 2. Design principles

These are invariants. A change that violates one needs a decision record.

1. **The cluster is the source of truth. The world is a projection.** Nothing in the save file is authoritative. Deleting the save and restarting must reproduce the same world.
2. **Player actions are intents, not mutations.** Mining a machine does not delete a pod. It files an intent. The bridge decides, calls the API, and the watch stream is what removes the machine.
3. **Thin mod, fat bridge.** The mod draws what it is told and reports what players do. Mapping, layout, policy, and all Kubernetes logic live in the bridge, where they can be unit tested without Factorio.
4. **The bridge is a controller.** It computes a desired world from cluster state, compares it with the observed world, and emits the difference. Same reconcile pattern as everything else in Kubernetes, with a Factorio save as the target system.
5. **Stable layout.** Adding a pod must not move anything else. People navigate by spatial memory.
6. **Everything testable headless.** Every behavior has an assertion that runs with no graphical client. The human demo in each gate confirms it looks right; it is not how we find out whether it works.
7. **Read-only until told otherwise.** The default mode cannot change a cluster.
8. **Identity flows through.** A player's action reaches the API server as that player's Kubernetes identity, so cluster RBAC and audit logs stay meaningful.

---

## 3. Architecture

```
 Factorio client(s)                       kube-apiserver (context A)
        |  game protocol, UDP 34197              ^   kube-apiserver (context B)
        v                                        |        ^
 +--------------------+    RCON (TCP)     +------+--------+------+
 | Factorio headless  |<----------------->|       bridge         |
 |  + kubetorio mod   |   ops in,         |  informers, model,   |
 |  (Lua, renders,    |   events out      |  layout, policy,     |
 |   captures intent) |   via poll        |  intents, audit      |
 +--------------------+                   +----+--------+--------+
                                               |        |
                                     V3: Argo CD / Git  V4: Terraform runner
```

### Components

**Mod (`mod/kubetorio`, Lua).** Data stage defines prototypes. Control stage applies ops, tracks entities by key, captures player actions, and shows GUIs. No Kubernetes knowledge beyond display strings.

**Bridge (`bridge/`, Go).** One process. Holds one informer set per kubecontext, the resource graph, the layout engine, the world reconciler, the intent pipeline, the policy engine, and the audit log. Go is chosen for client-go informers and impersonation support.

**Factorio headless server.** Stock, pinned version. The headless build is free to download from factorio.com; clients need a normal license.

### Transport

The mod cannot open sockets or make HTTP calls. The supported channels are:

| Direction | Mechanism | Status |
|---|---|---|
| Bridge to mod | RCON custom commands registered with `commands.add_command` | Primary |
| Mod to bridge | `rcon.print` in the reply to each command: apply results from `/kt-apply`, player events from `/kt-poll` | Primary |
| Mod to bridge | `helpers.send_udp` to localhost (needs `--enable-lua-udp`) | Candidate optimization, spike in M0 |
| Mod to bridge | `helpers.write_file` to script-output | Fallback |

RCON in both directions is the default because it is one connection, request/response, and old enough to be boring. UDP exists in 2.0 but is localhost-only, drops data beyond a 256 KB receive buffer, and has had crash reports on headless servers as recently as mid-2026, so it stays optional.

Multiplayer determinism matters here: mod code runs on every connected peer and all peers must compute the same state. The design assumes RCON commands are replicated to all peers as input actions, which would make applying ops from RCON safe (**VERIFY**, spike S2). The outbound queue lives in `storage` and is drained by the poll command, which keeps every peer's copy identical.

### Version pinning

- Target Factorio stable 2.0.x. At the time of writing stable was reported as 2.0.77 with 2.1 in experimental (**VERIFY** at https://factorio.com/api/latest-releases). Pin an exact version in the container image and in `info.json`.
- Do not enable the `space-age` mod on the server. The headless build ships with Space Age content, and enabling it would lock out clients that only own the base game. Write `mod-list.json` explicitly with `space-age`, `quality`, and `elevated-rails` disabled instead of relying on the default (**VERIFY** what the default is).
- Clients get the mod through the join-time mod sync, which downloads the exact versions the server runs from the mod portal. That requires publishing to the portal. During development, copy the zip into the client's mods folder by hand.

---

## 4. World model

### 4.1 Geography of a context surface

One surface per kubecontext, named `kt:<context>`. No resources, no enemies, no water, always day (**VERIFY**: `surface.generate_with_lab_tiles` and `surface.always_day`).

| Region | Location | Contents |
|---|---|---|
| Control Plane plaza | Origin | API server building, cluster version, context terminal (teleport), kill-switch lamp |
| Node Yard | West of the plaza | One building per node, grouped by node pool |
| Internet Edge | Along the north | Ingress and LoadBalancer entry points |
| System Quarter | South-west | `kube-system` and other protected namespaces |
| Districts | East and south, on a street grid | One walled plot per namespace |

A separate surface `kt:lobby` holds one teleport pad per context with a status lamp.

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

### 4.3 Pod appearance

| Pod state | Appearance |
|---|---|
| Running, all containers ready | Working animation |
| Running, not ready | Idle, yellow badge, no service inserter |
| Pending, unscheduled | Ghost-tinted, "no node" badge |
| Pending, pulling or creating | Idle, "waiting for ingredients" badge |
| ImagePullBackOff / ErrImagePull | Red badge with a missing-item icon |
| CrashLoopBackOff | Red badge, fire effect, restart count |
| OOMKilled (last termination) | One-off explosion effect, then next state |
| Terminating | Deconstruction-marked overlay |
| Succeeded | Dark, green tick |
| Failed | Dark, red cross |
| Node NotReady / Unknown | "Disconnected" badge on every pod on that node |

### 4.4 Player verbs

| Player action | Intent | Available |
|---|---|---|
| Mine a pod | Delete pod, default grace period | V1 |
| Destroy a pod with damage | Delete pod with grace 0, if policy allows force; otherwise same as mining | V1 |
| Mine a workload header | Delete the workload, foreground propagation, with confirmation | V1, off by default |
| Drag a deconstruction planner | Bulk delete, with a confirmation dialog listing counts by kind | V1 |
| District nameplate, "Delete namespace" | Delete namespace. Never by mining. | V1, off by default |
| Open an entity | Inspect: describe, events, logs | V1 |
| Use a context terminal | Teleport to another context surface | V1 |
| Place a workload ghost | Draft a workload (server-side dry run) | V2 |
| Press Deploy on a district | Apply all valid ghosts | V2 |
| Copy and paste a pod in a line | Scale up by one | V2 |
| Hazard-tile a node, "Drain" in node GUI | Cordon, drain | V2 |
| Press Sync on an Application zone | Argo CD sync | V3 |
| Place a node foundation | Terraform plan for one more node | V4 |

Mining yields no item. Prototypes set no mining result.

---

## 5. Layout

Layout is computed in the bridge. The mod receives absolute positions.

### 5.1 Requirements

1. **Deterministic.** The same sequence of cluster events yields the same layout.
2. **Stable.** Creating or deleting object X moves only X, except for the rare overflow case below.
3. **Persistent.** Layout survives bridge restarts. The bridge stores assignments in a single-file embedded store (bbolt or SQLite) and rebuilds it from `/kt-dump` if the file is lost. If both the store and the save are lost, a cold start still gives a reproducible layout (5.3).
4. **Non-overlapping.** Property-tested.
5. **Chunk-aligned plots.** A chunk is 32 by 32 tiles.

### 5.2 Defaults (config, not law)

| Thing | Size |
|---|---|
| Pod slot | 4 tiles wide (3-tile machine plus gap) |
| Workload row | 7 tiles deep: belt 1, inserter 1, machine 3, walkway 2 |
| District plot classes | S 2x2 chunks, M 4x4, L 8x8, XL 16x16 |
| District inner margin | 4 tiles |
| Row header zone | 8 tiles at the start of each row (workload header, service hub) |
| Warehouse strip | 8 tiles deep along the bottom of each district (chests, tanks) |
| Street between plots | 1 chunk |

Worked example for an S district (64 by 64 tiles): margins leave 56 by 56. Each row loses 8 tiles to its header zone, so it holds 12 pods. The warehouse strip leaves 48 tiles of depth, so the district holds 6 rows, 72 pods in total. Workloads with more pods than one row wrap onto further rows.

### 5.3 Allocation

- "First-seen order" must be deterministic. Objects that arrive in an informer's initial list are ordered by creation timestamp, then namespace, then name. Objects that arrive later are ordered by arrival.
- Districts are assigned plots in first-seen order using shelf packing on the street grid. The plot class is chosen from the object count at first sight with 2x headroom.
- Within a district, workloads claim rows top to bottom in first-seen order. Pods claim the lowest free slot in their workload's rows. Freed slots are reused.
- StatefulSet slots are indexed by ordinal, DaemonSet slots by node.
- **Overflow.** When a district cannot fit a new row, it migrates to a larger plot. This is the only time unrelated things move. It is logged, announced in game chat, and rate-limited to once per district per 10 minutes.
- Nodes are placed in the Node Yard grouped by node-pool label, in first-seen order within the pool.

---

## 6. Protocol

### 6.1 Envelope

Bridge to mod, as the argument of `/kt-apply`:

```json
{"v": 1, "seq": 1042, "ops": [ ... ]}
```

The JSON is deflated and base64-encoded by the bridge and decoded in the mod with `helpers.decode_string`, then parsed with `helpers.json_to_table`. This avoids console escaping problems and stretches the per-command size limit.

The Source RCON spec caps a packet at 4096 bytes. Factorio's actual limit is unconfirmed (**VERIFY** in M0). The bridge splits ops across commands under a configurable limit, default 3500 bytes after encoding.

`v` is the protocol major version and must match exactly. New ops added in later versions bump a minor version reported by `/kt-hello`; the mod reports an unknown op as an error in its reply and applies the rest of the envelope.

### 6.2 Ops (bridge to mod)

All ops are idempotent and keyed. Delivery is at-least-once.

| Op | Fields | Effect |
|---|---|---|
| `surface.ensure` | ctx, label | Create the surface if missing |
| `ctx.state` | ctx, connected, server_version, mode | Update the plaza display; freeze intents when disconnected |
| `zone.upsert` | ctx, id, kind, rect, label, tint, flags | Tiles, border, nameplate, map tag |
| `zone.remove` | ctx, id | Clear the plot |
| `ent.upsert` | ctx, key, proto, pos, dir, label, status, badges, tags | Create or update one entity |
| `ent.status` | ctx, key, status, badges | Cheap status-only update |
| `ent.remove` | ctx, key, effect | Remove, with optional cosmetic effect |
| `link.upsert` / `link.remove` | ctx, id, from, to, style | Drawn line between two entities |
| `alert` | ctx, key, severity, text, ttl | Map alert |
| `intent.result` | id, state, reason | Resolve a pending intent in the UI |
| `gui.data` | req_id, player, payload | Answer to an inspect or logs request |
| `resync.begin` / `resync.end` | ctx, generation | Mark and sweep: after `end`, remove anything not touched in this generation |

Entity key format: `<kind>/<uid>`, scoped by ctx. Things with no cluster UID use a synthetic key: `draft/<id>` for V2 drafts, `argo/<app>/<group>/<kind>/<namespace>/<name>` for V3 ghosts.

### 6.3 Events (mod to bridge)

Only things that originate in the game are queued. They sit in `storage.outbox` and are returned and cleared by `/kt-poll`. Poll interval default 250 ms. Results of bridge commands are not events; they come back in that command's own reply (6.4).

| Event | Fields |
|---|---|
| `intent` | id, player, ctx, action, targets, params |
| `gui.request` | req_id, player, ctx, key, what (`describe`, `events`, `logs`) |
| `player.join` / `player.leave` | player |

### 6.4 Commands

| Command | Purpose |
|---|---|
| `/kt-hello` | Version handshake. Replies with mod version, protocol version, and per-context generation. The bridge refuses to run on a major mismatch. |
| `/kt-apply <payload>` | Apply an envelope. Replies `{"seq": n, "applied": k, "errors": [{"op": i, "message": "..."}]}`. This reply is the acknowledgement. |
| `/kt-poll` | Drain the outbox |
| `/kt-test-intent <payload>` | Test builds only: inject an intent as if a player had acted. Registered only when a startup setting is on. |
| `/kt-dump <ctx> [cursor]` | Paged dump of every tracked entity and zone: key, proto, position, status. This is the test oracle. |
| `/kt-freeze` / `/kt-thaw` | Kill switch: stop accepting intents |

Every command rejects callers where `player_index` is not nil, so only RCON can use them.

### 6.5 Intent lifecycle

```
PROPOSED -> DENIED                      (policy or mapping; entity restored, reason shown)
         -> DRY_RUN_OK                  (dry-run mode; entity restored, "would have deleted")
         -> SUBMITTED -> CONFIRMED      (watch stream shows the object terminating or gone)
                      -> FAILED         (API error; entity restored, error shown)
                      -> TIMED_OUT      (no confirmation in 60 s; entity restored, flagged)
```

When a player mines an entity, the mod immediately replaces it with a "terminating" placeholder at the same position and emits the intent. The placeholder is removed only by an `ent.remove` driven by the watch stream, or restored by an `intent.result` that is not CONFIRMED.

---

## 7. Mod

### 7.1 Data stage

- Prototypes named `kt-*`, cloned from vanilla with graphics borrowed, no mining result, and no real resource needs.
- Pod machine: a spike in M0 picks between (a) an assembling machine with a void energy source and a hidden ingredient-free recipe so it animates natively, and (b) `simple-entity-with-owner` with one graphic variation per state. Prefer (a) if it works (**VERIFY**).
- A selection tool for inspect, a custom shortcut for the context terminal, custom sprites for badges.
- Startup setting for protocol version.

### 7.2 Control stage

```
storage = {
  protocol_version = 1,
  generation = { [ctx] = n },
  entities   = { [ctx] = { [key] = { entity=LuaEntity, proto=, status=, badges=, gen= } } },
  by_unit    = { [unit_number] = { ctx=, key= } },
  zones      = { [ctx] = { [id] = { rect=, label=, render_ids= } } },
  pending    = { [intent_id] = { ctx=, key=, player=, tick= } },
  outbox     = { ... },
  frozen     = false,
}
```

Event handlers (**VERIFY** names): `on_player_mined_entity`, `on_entity_died`, `on_marked_for_deconstruction`, `on_built_entity` (V2), `on_gui_opened`, `on_gui_click`, `on_player_joined_game`, `on_player_left_game`, `on_object_destroyed`.

Rules:

- Before drawing a zone, make sure its chunks exist and are charted for the player force. Entities cannot be placed on ungenerated chunks and map tags cannot be added to uncharted ones (**VERIFY**: `surface.request_to_generate_chunks`, `surface.force_generate_chunk_requests`, `force.chart`). Do this once per zone, never per entity; forced generation is expensive.
- Tracked entities are created by script only. A player-built entity that is not a recognized `kt-*` ghost is removed with a message.
- Players get a fast character, no crafting, a deconstruction planner, the inspect tool, and the context terminal shortcut. No weapons unless the context has `allowForce` on.
- Two permission groups: `viewer` (cannot mine, deconstruct, or build) and `operator`. The bridge assigns groups from its identity map.
- All text shown to players comes from the bridge as plain strings. The mod never formats Kubernetes data.

### 7.3 GUI

- **Inspect panel:** header (kind, name, namespace, status), tabs for Describe, Events, Logs. Logs are fetched on demand and tail-limited (default 200 lines).
- **Context terminal:** list of contexts with status, click to teleport.
- **Confirm dialog:** for bulk and high-impact intents, listing counts by kind. Above the bulk threshold the player types the namespace name.
- **Intent toast:** result of each intent with the reason on denial.

---

## 8. Bridge

### 8.1 Packages

```
bridge/
  cmd/kubetorio/          main, config loading
  internal/rcon/          RCON client, reconnect, chunking
  internal/protocol/      envelope, ops, events, encode/decode
  internal/kube/          per-context clients and informers
  internal/model/         resource graph and derived relationships
  internal/layout/        plot, row, slot allocation and persistence
  internal/render/        model + layout -> desired world
  internal/world/         observed world mirror, diff -> ops
  internal/intent/        lifecycle, mapping from game action to API call
  internal/policy/        allow/deny, guards, rate limits
  internal/identity/      Factorio username -> Kubernetes user and groups
  internal/audit/         append-only JSONL
  internal/argo/          V3
  internal/gitops/        V3
  internal/terraform/     V4
```

### 8.2 Read path

- One shared informer factory per context. Kinds: Namespace, Node, Pod, Deployment, ReplicaSet, StatefulSet, DaemonSet, Job, CronJob, Service, EndpointSlice, Ingress, PersistentVolumeClaim, HorizontalPodAutoscaler, Event (warnings only).
- ConfigMaps and Secrets through metadata-only informers. Secrets are disabled by default.
- The model derives: pod to owner chain, pod to node, service to ready endpoints, workload to HPA, pod to PVCs, ingress to services.
- A context that loses its connection is marked disconnected: the surface shows a banner, entities keep their last state with a "stale" tint, and intents for that context are refused.

### 8.3 World reconciler

Loop: build the desired world from model and layout; diff against the observed mirror (advanced only when `/kt-apply` replies without errors); emit ops; coalesce rapid status flaps (default 200 ms debounce per entity). On startup and after any apply reply that reports errors, run a full resync using `resync.begin`/`end`.

### 8.4 Configuration

```yaml
factorio:
  rcon: { address: "127.0.0.1:27015", passwordFile: /run/secrets/rcon }
  pollInterval: 250ms
  maxCommandBytes: 3500

contexts:
  - name: kind-dev
    kubeconfig: ~/.kube/config
    mode: operate            # observe (default when omitted) | dryrun | operate
    namespaces:
      allow: ["demo-*", "sandbox"]
      protect: ["kube-system", "kube-public", "kube-node-lease", "argocd", "kubetorio"]
    destroy:
      kinds: [Pod]           # opt in to Deployment, StatefulSet, Service, Namespace...
      allowForce: false
      bulkConfirmThreshold: 10
      rateLimit: { perPlayerPerMinute: 30, globalPerMinute: 100 }
    secrets: { render: false }
    metrics: { source: none } # none | metrics-server

identity:
  requireMapping: true
  players:
    some_factorio_user: { user: "jane@example.com", groups: ["platform"], role: operator }
  default: { role: viewer }

audit: { path: /var/log/kubetorio/audit.jsonl }
```

---

## 9. Safety model

This tool gives a video game write access to a cluster. The controls below are part of the product.

**Modes, per context.** `observe` (default): the bridge's credentials are read-only and intents are refused. `dryrun`: intents run the full pipeline with server-side dry run and report what would have happened. `operate`: intents execute, subject to everything below.

**Identity.** The server runs with user verification on, so Factorio usernames are authenticated by factorio.com. The bridge maps username to a Kubernetes user and groups and sends every mutating call with impersonation headers. The bridge's own account needs only `get/list/watch` plus `impersonate` on the specific users and groups in its map. Cluster RBAC then decides, and the cluster audit log names the person. Unmapped players are viewers.

**Policy, checked before any API call.** Context mode, namespace allowlist, protected namespaces, kind allowlist, force-delete flag, per-player and global rate limits, bulk threshold with typed confirmation, kill switch.

**Secrets.** Listing secrets returns their data and RBAC cannot grant metadata alone, so the default RBAC has no secrets permission at all. Rendering secret chests is opt-in and uses metadata-only requests.

**Read visibility is shared.** Factorio multiplayer is a lockstep simulation: every connected client receives every input and holds the full game state, and joining clients download the whole save. Anything the bridge sends into the game (names, labels, events, log lines) therefore reaches every connected player and lands in the save file, even when the GUI showing it is open for one player only (**VERIFY** in M0, but design as if true). Consequences: per-player RBAC applies to writes only; everyone who can join sees whatever the bridge's read account can see; saves and autosaves are sensitive files; pod logs are off by default per context and never enabled where logs may carry credentials.

**Network.** RCON binds to loopback or the pod-local interface and is never exposed. The game port is reachable only from a trusted network. The server is not listed publicly, has a password, and uses an allowlist.

**Audit.** One JSONL record per intent: time, player, mapped identity, context, action, targets, policy decision, API result. Denials are logged too.

**Rollout order.** Develop against kind. The first real cluster is a non-production one in `observe`, then `dryrun`, then `operate` on an allowlisted sandbox namespace.

---

## 10. Testing strategy

| Layer | What | How |
|---|---|---|
| Bridge unit | Model derivation, layout, render, policy, intent mapping, protocol encoding | Go tests. Golden files for render output. Property tests for layout (no overlap, stability, determinism). Table tests for policy. |
| Bridge against a fake API | Informer behavior, impersonation headers, dry run | client-go fake clientset and envtest |
| Mod in a real server | Every op and every event | Headless Factorio in CI, driven over RCON, asserted with `/kt-dump`. No graphical client needed. |
| End to end | Cluster change appears in the world; player intent changes the cluster | kind + headless Factorio + bridge under docker compose. Scenario scripts apply manifests, wait, dump, compare. Player actions are simulated with the test-only `/kt-test-intent` command, which exists only when a startup setting is on; release configs leave it off. |
| Scale | UPS and latency at size | kwok to fake thousands of pods and nodes cheaply (**VERIFY** kwok fits; otherwise a synthetic model feeder) |
| Human demo | It looks right and feels right | Real client, checklist in each gate, recorded as a short clip in the PR |

**The oracle.** `/kt-dump` is the contract between the mod and every test. Any state a test needs to assert must be visible in the dump. If it is not, extend the dump before writing the feature.

**Performance budgets.** These are starting placeholders; M0 measures what is achievable and M6 enforces the revised numbers.

| Budget | Target |
|---|---|
| Cluster event to visible in game, p95 | under 2 s |
| Initial render of 2,000 entities | under 30 s |
| Server UPS with 5,000 pod entities and one client | 55 or higher |
| Bridge memory at 5,000 pods, one context | under 500 MB |
| Full resync leaves the dump unchanged | always |

---

## 11. Repository layout

```
kubetorio/
  SPEC.md                    this document
  docs/
    DECISIONS.md             one entry per resolved VERIFY or changed decision
    PROTOCOL.md              generated from internal/protocol
    RUNBOOK.md               operating, kill switch, recovery
    spikes/                  one short write-up per M0 spike
  mod/kubetorio/
    info.json  data.lua  control.lua  settings.lua
    prototypes/  scripts/  locale/en/  graphics/
  bridge/                    Go module (section 8.1)
  deploy/
    compose/                 dev stack
    helm/kubetorio/          server + bridge in one pod, RCON on localhost
    rbac/                    observe.yaml, operate.yaml
  test/
    fixtures/                static world files, manifests
    e2e/                     scenario scripts
  Makefile                   dev, mod-zip, test, e2e, bench
```

`make dev` must: create a kind cluster, apply demo manifests, build the mod zip, start the server with RCON on loopback, start the bridge, and print the address to connect to.

Server flags and settings to confirm with `factorio --help` on the pinned version (**VERIFY**): `--start-server`, `--create`, `--map-gen-settings`, `--server-settings`, `--mod-directory`, `--rcon-bind`, `--rcon-password`. In `server-settings.json`: `visibility` off, `require_user_verification` on, `game_password` set, `auto_pause` (see spike S7), and autosave either off or written to a protected path, since saves hold cluster metadata and are disposable anyway.

---

## 12. Milestones and gates

Milestones M0 to M6 make up V1, M7 to M9 V2, M10 to M12 V3, M13 to M15 V4. Each milestone lists goal, scope, and gate. A gate passes only when all three parts are done.

### V1: render and destroy

#### M0. Spikes and skeleton

**Goal.** Remove the unknowns before any real code depends on them.

**Spikes.** Each produces a throwaway script and a write-up in `docs/spikes/`.

| ID | Question | Why it matters |
|---|---|---|
| S1 | RCON round trip: register a command, call it, get a reply with `rcon.print`. What is the largest command and largest reply that survive? How many commands per second before the server falls behind? | Sets chunk size and throughput for the whole protocol |
| S2 | With a real client connected, do RCON-driven Lua changes replicate with no desync? | The transport design assumes yes |
| S3 | Does `helpers.decode_string` accept what Go's zlib plus base64 produces, or does it expect raw deflate? | Encoding of every payload |
| S4 | Pod prototype: animated assembling machine with a void energy source, or `simple-entity-with-owner` with variations? Measure UPS at 5,000 of each. | Look and scale of the main entity |
| S5 | Create two surfaces with lab tiles and always-day; teleport a player between them; confirm the map view switches. Confirm the chunk generation and charting rule in 7.2 and time it for an XL plot. Check whether 2.0's remote view lets a player look at another context's surface without teleporting, and whether we want that. | Context model, and render cost of large districts |
| S6 | Can a client join without the mod on the portal? What does the mod-sync prompt do with a private mod? | Developer and user onboarding |
| S7 | Does the server process RCON commands while auto-paused with no players? | Whether the world goes stale when empty |
| S8 | Do mined-entity events fire for `kt-*` prototypes with no mining result, and can the entity be replaced in the same tick? | The whole destroy path |
| S9 | Is game state really delivered to all peers (section 9, read visibility)? | Security posture |
| S10 | Optional: is `helpers.send_udp` stable on the pinned headless build? | Faster event path, only if stable |

**Skeleton.** Repo layout, Go module, empty mod that loads, CI running Go tests and a headless boot test, `make dev`.

**Gate.**
- Automated: CI boots the pinned headless server with the mod, calls `/kt-hello` over RCON, and gets the protocol version back.
- Demo: connect a real client to the dev server and stand on an empty lab-tile surface.
- Artifacts: every spike written up; every **VERIFY** in sections 3 to 7 resolved in `DECISIONS.md`; performance budgets revised; pinned versions recorded.

#### M1. Protocol and static render

**Goal.** The mod can draw anything the bridge describes, with no Kubernetes involved.

**Scope.** Full op set from 6.2 except `gui.data` and `intent.result`. Outbox and poll. Mark-and-sweep resync. `/kt-dump`. Bridge `render-fixture` subcommand that reads a YAML world file and pushes it. Prototypes for district, node, pod, workload header, service hub, belt, inserter, chest, tank, badges.

**Gate.**
- Automated: push fixture, dump, compare with the fixture (round trip). Push twice, dump unchanged (idempotent). Kill the bridge mid-push, restart, dump converges. Remove an entity from the fixture, resync, it is gone.
- Demo: a hand-written fixture of three districts renders as a recognizable factory. A second person can tell what a district, a workload, and a pod are without being told.
- Artifacts: `PROTOCOL.md` generated; prototype catalog with screenshots.

#### M2. Live read-only, one context

**Goal.** A real cluster appears and stays current.

**Scope.** Informers for Namespace, Node, Pod, Deployment, ReplicaSet, StatefulSet, DaemonSet, Job, CronJob. Model with owner chains. Layout engine with persistence. World reconciler. Pod phase appearance (4.3). `observe` mode only.

**Gate.**
- Automated e2e: `kubectl scale` up and down, dump matches within the latency budget. `kubectl delete pod`, the machine disappears and a new one appears in a free slot. Rolling update turns the line over. Restart the bridge, no entity moves. Delete the save and restart, the same layout returns. Delete the layout store and restart, it is rebuilt from the dump and nothing moves. Delete both, and two cold starts against the same cluster produce identical layouts. Layout property tests pass.
- Demo: watch a rollout happen in the client.
- Artifacts: layout algorithm documented with a diagram; mapping table updated to match reality.

#### M3. Services, storage, status, inspect

**Goal.** The factory explains itself.

**Scope.** Service, EndpointSlice, Ingress, PVC, HPA, ConfigMap metadata. Feed belts with one inserter per ready endpoint. NodePort docks, LoadBalancer and Ingress stations. Warning events as alerts. Inspect GUI with Describe and Events; Logs behind the per-context flag. Node conditions and cordon display.

**Gate.**
- Automated e2e: make a pod fail readiness, its inserter disappears and returns on recovery. Create a NodePort service, a dock appears with the right port. Deploy a bad image tag, the pod shows the pull-failure badge and an alert fires. Bind a PVC, tank changes state.
- Demo: break a deployment on purpose and diagnose it from inside the game without touching kubectl.
- Artifacts: status vocabulary (every badge and what triggers it) documented.

#### M4. Multiple contexts

**Goal.** Each kubecontext is a factory you can teleport into.

**Scope.** Per-context informer sets and surfaces. Lobby surface. Context terminal GUI and shortcut. Disconnect handling with stale tint and banner. Per-context config. Adding or removing a context without restarting the server.

**Gate.**
- Automated e2e with two kind clusters: both render on their own surfaces. Stop one cluster, its surface goes stale within 30 s and the other is unaffected. Start it again, it resyncs. Entity keys never collide across contexts.
- Demo: teleport lobby to A to B and back.
- Artifacts: context lifecycle documented.

#### M5. Destroy

**Goal.** Player actions change the cluster, safely.

**Scope.** Intent pipeline and lifecycle (6.5). Policy engine. Identity map and impersonation. Permission groups. Modes `observe`, `dryrun`, `operate`. Confirm dialog and typed confirmation. Kill switch. Audit log. Default destroy scope is Pod only; other kinds exist but are off.

**Gate.**
- Automated e2e: mine a pod in `operate`, the pod is deleted and the replacement renders. Same in `dryrun`, nothing is deleted and the entity is restored. Mine in a protected namespace, denied with a reason. A viewer cannot mine (permission group), and a viewer intent forced through the test command is denied by the bridge. Mine as a user whose RBAC forbids it, the API's 403 is shown. Exceed the rate limit, denied. Freeze, all intents refused. Every case above has an audit record. The cluster audit log (kind started with an audit policy) shows the impersonated user, not the bridge.
- Negative test: with the `observe` RBAC manifest applied, a forced intent cannot succeed even if policy is bypassed in code.
- Demo: kill a pod with the mining tool and watch the ReplicaSet rebuild it. Try to deconstruct `kube-system` and get refused.
- Artifacts: `RUNBOOK.md` with kill switch and recovery; threat model one-pager; RBAC manifests.

#### M6. Hardening and V1 release

**Goal.** Something you would leave running.

**Scope.** Scale test and tuning. Status debounce. Idle behavior from spike S7 (skip rendering with no players, resync on first join, if that is the outcome). Reconnect and backoff for RCON and API. Helm chart with server and bridge in one pod. Metrics endpoint on the bridge. Optional CPU-as-pollution overlay. Mod portal packaging.

**Gate.**
- Automated: budgets in section 10 met at 5,000 pods. 24-hour soak with a churn script: no desync, no unbounded memory growth, dump equals a fresh render at the end. Chaos cases pass: kill bridge, kill server, drop API connection, each converges without manual steps.
- Demo: a colleague who has never seen it installs from the README and is walking around their own kind cluster in under 15 minutes.
- Artifacts: README, install guide, tagged v1.0.0, known-limitations list.

### V2: build and deploy

V2 writes use server-side apply with field manager `kubetorio`, label `app.kubernetes.io/managed-by=kubetorio`, and an annotation naming the player. Default edit scope is `managed-only`: the tool can change only what it created, unless a context opts in to `any`.

#### M7. Operate existing workloads

**Scope.** Scale from the header GUI and by copy-pasting a pod within a line. Rollout restart. Rollout undo. Image change from the header GUI. Cordon, uncordon, drain from the node GUI, with drain respecting PodDisruptionBudgets and showing progress.

**Gate.**
- Automated e2e: each action produces the expected API object change and the world follows. Drain blocked by a PDB shows the blocking budget. All actions honor mode, policy, identity, and audit.
- Demo: scale a deployment by pasting three machines; roll back a bad image.

#### M8. Draft and validate

**Scope.** Build palette: workload line, service hub, NodePort dock, ConfigMap chest, PVC tank, district claim (new namespace). Placing one creates a draft ghost and opens a form (name, image, replicas, ports, env, resources). The bridge describes each form as a list of fields and the mod renders it generically, so supporting a new kind needs no mod release. Each draft is validated with a server-side dry run under the player's identity; errors appear on the ghost. Drafts live in the bridge and survive restarts. Nothing is applied in this milestone.

**Gate.**
- Automated: a valid draft dry-runs clean; an invalid one (bad name, quota exceeded, forbidden namespace) shows the API's message. Drafts never appear in the cluster.
- Demo: lay out a small app as ghosts and see validation feedback.

#### M9. Deploy, blueprints, V2 release

**Scope.** Deploy button per district applies valid drafts in dependency order. Placing a service hub next to a workload header binds its selector. Export a district as YAML. Blueprints: capturing a district stores each entity's manifest in blueprint tags, and pasting it in another district or another context creates drafts there (**VERIFY** blueprint tag support for script-created entities).

**Gate.**
- Automated e2e: draft a Deployment plus NodePort Service, deploy, and an HTTP request to the node port succeeds. Blueprint a district in context A, paste in context B, deploy, same result. Edit scope `managed-only` refuses to touch a hand-made Deployment.
- Demo: build and expose a web app without leaving the game, then copy it to a second cluster with a blueprint.
- Artifacts: v2.0.0, build guide.

### V3: Argo CD

#### M10. Render Applications

**Scope.** Dynamic informer for `argoproj.io` Applications. Each Application becomes a named overlay around its resources using the resource list in the Application status (**VERIFY** field names against the installed Argo CD version). Sync and health badges. Resources that are in Git but missing from the cluster render as ghosts, laid out like real objects under a synthetic key (6.2) so the real entity takes over the same slot when it arrives. A missing workload renders as its header only, since its pods do not exist yet. Drifted resources get a marker. Managed resources are tagged with their Application.

**Gate.**
- Automated e2e with Argo CD installed in kind: create an Application, the zone appears. Push a commit adding a resource with auto-sync off, a ghost appears. Edit a live resource by hand, the drift marker appears.
- Demo: see at a glance which parts of the factory are GitOps-managed and which are out of sync.

#### M11. Sync, refresh, rollback, and guards

**Scope.** Sync, refresh, and rollback from the Application GUI, implemented by patching the Application resource so cluster RBAC and impersonation still apply (**VERIFY** the operation field; fall back to the Argo CD API with a scoped token). Guards: mining an Argo-managed resource warns that self-heal will recreate it; direct builds and edits inside an Application zone are refused and point to M12.

**Gate.**
- Automated e2e: press Sync, ghosts become real. Roll back, the previous revision renders. A direct edit inside a managed zone is denied with the Application named.
- Demo: sync an app and watch the ghosts get built.

#### M12. GitOps write path, V3 release

**Scope.** Inside an Application zone, Deploy turns drafts into a branch and pull request against the Application's source repo and path. Git provider behind an interface, one implementation first. Ghosts show "awaiting merge" with the PR link. Plain-YAML directory sources only; Helm and Kustomize sources are refused with a clear message. Commit author is the mapped identity.

**Gate.**
- Automated e2e with a local Git server: draft in a managed zone, Deploy opens a PR containing the right manifests; merging it and syncing turns ghosts into entities. Nothing is applied directly.
- Demo: place a workload in a GitOps namespace, approve the PR, watch it appear.
- Artifacts: v3.0.0, GitOps guide.

### V4: Terraform

Node pools are mapped to Terraform in config: repository, directory, the variable or map that controls size, the resource address patterns the tool may touch, and the runner. The design is provider-agnostic.

Two runners. `pr`: the bridge opens a pull request changing the variable and your existing pipeline plans and applies it; this is the default for anything real. `local`: the bridge runs Terraform itself; for development and labs.

#### M13. Render pools and pending changes

**Scope.** Node Yard grouped by configured pools. Pool sign with desired and actual size. Read-only link from each node to its Terraform resource address where the mapping can be resolved. In-flight changes render as ghost foundations.

**Gate.**
- Automated: pool grouping matches config; a pending change from a fixture renders as a ghost.
- Demo: the Node Yard shows pools and capacity.

#### M14. Plan

**Scope.** Placing a node foundation in a pool creates a plan request. `local` runner: `terraform plan -out`, then `terraform show -json`, then enforce an allowlist on the result: only create actions, only on allowed addresses, nothing else changed. Any other diff rejects the request and shows why. `pr` runner: open the PR and track its checks. Plan summary shown in the foundation's GUI. State lock, timeout, and init failures surface as "construction halted" with the error.

**Gate.**
- Automated with a harness that needs no cloud (**VERIFY** choice: kwok fake nodes created through Terraform, or a `terraform_data` resource that shells out to add a k3d node): place a foundation, plan shows exactly one node to add. A plan that includes an unrelated change or any destroy is rejected. Nothing is applied in this milestone.
- Demo: place a foundation, read the plan in game.

#### M15. Apply, scale-down, V4 release

**Scope.** Apply the saved plan after approval. Approval rule is configurable, default two people: the requester cannot approve their own plan. Progress states: approved, applying, instance created, joined, Ready. Failure leaves the foundation in a halted state with the error and never retries on its own. Scale-down: cordon and drain first (M7), then a plan that must show the removal of exactly that node's resource. Pools sized by a bare count cannot target a specific instance, so scale-down is supported only for pools keyed per node; others are refused with an explanation.

**Gate.**
- Automated: foundation to Ready node end to end in the harness. Self-approval refused. Apply failure halts cleanly. Scale-down removes the chosen node and only that node. Every step audited.
- Demo: build a node, watch pods schedule onto it, then decommission it.
- Artifacts: v4.0.0, Terraform guide, updated threat model.

---

## 13. Risks

| Risk | Mitigation |
|---|---|
| Factorio API drift (2.1 is in experimental) | Pin the version; one CI job against experimental that is allowed to fail and tells us early |
| RCON throughput too low for large clusters | Measured in S1. Fallbacks: batch more ops per command, coarser rendering above a size threshold (one machine per workload with a count), render only the surface a player is on |
| Multiplayer desync from mod code | All state in `storage`; no state that is not rebuilt in `on_load`; no unsynchronized randomness; S2 plus the soak test |
| Layout churn annoys users | Stability is a tested property; overflow migrations are rate-limited and announced |
| A game has cluster write access | Section 9. Default is `observe`; RBAC enforces it independently of the code |
| Cluster metadata leaks through saves or clients | Section 9, read visibility. Private server, sensitive saves, logs off by default |
| Private mod distribution is awkward | S6. Publish to the portal or document the manual copy |
| Assets and marks | Reference vanilla graphics by path, do not redistribute them. Check the Kubernetes and Factorio brand guidelines before putting either logo on a portal page |
| Scope creep into "render every CRD" | Non-goals. New kinds need a mapping proposal and a decision record |

---

## 14. Open questions for the owner

1. Name. `kubetorio` is a placeholder.
2. Bridge language. Go is specified. Say so before M0 if you prefer something else.
3. Which cluster is the first real target after kind, and who else gets join access?
4. Should pod logs ever be viewable, given that they reach every connected client?
5. For V3: which Git provider first?
6. For V4: which Terraform provider and node-join path do your clusters use, and are pools keyed per node or by count? This decides whether scale-down is possible.
7. Is a public mod portal listing acceptable, or must distribution stay private?

---

## 15. Prior art and references

One search for an existing "Kubernetes rendered in Factorio" project found none. It was not exhaustive; repeat it in M0.

- Clusterio: links multiple Factorio servers with an external controller over RCON. The closest architectural reference for a bridge-plus-mod design.
- factop (https://pkg.go.dev/github.com/mlctrez/factop): Go tooling that drives Factorio through RCON custom commands and documents the `player_index == nil` guard and `rcon.print` pattern used here.
- graftorio2 (https://mods.factorio.com/mod/graftorio2-seiggy): the inverse direction, Factorio metrics out to Grafana.
- kubedoom: kill pods by shooting them in Doom. Recalled, not re-checked for this spec.

Documentation consulted:

- Runtime API, `LuaHelpers` (UDP, JSON, encode/decode, write_file): https://lua-api.factorio.com/latest/classes/LuaHelpers.html
- Runtime API, `LuaRCON`: https://lua-api.factorio.com/latest/classes/LuaRCON.html
- Headless server download: https://factorio.com/get-download/stable/headless/linux64
- Download API and version listing: https://wiki.factorio.com/Download_API
- Mod sync on join: https://wiki.factorio.com/Modding
- Source RCON protocol (4096-byte packet limit): https://developer.valvesoftware.com/wiki/Source_RCON_Protocol
- UDP crash reports on headless: https://forums.factorio.com/viewtopic.php?p=697983 and https://forums.factorio.com/viewtopic.php?p=676785
