# KUB-52 M2 demo runbook — watch a rollout in the real client

**Status:** agent-driven real-client capture complete; human witness/sign-off still required. No claim is made that a person watched the rollout live.

## Evidence to review

- `m2-rollout-real-client.mp4` — 20 frames captured from the connected Steam client during a real Deployment rollout, assembled at 2 fps (10 seconds, 2560×1440, H.264).
- `m2-rollout-filmstrip.png` — five frames from that capture.
- `m2-before-overview.png`, `m2-rollout-during.png`, `m2-after-overview.png` — real-client GUI before, during old/new coexistence, and after.
- `m2-rollout-close-before.png`, `m2-rollout-close-during.png`, `m2-rollout-close-after.png` — clean close-ups of the workload line.
- `m2-nameplate-close.png` — the `kubetorio-e2e` district nameplate.
- `M2-rollout-oracle-evidence.json` — keyed `/kt-dump` states for the rollouts.
- `M2-real-client-logs.log` — client `InGame`, server `[JOIN] ab2525 joined the game`, and bridge `player.join`.

The capture used the real macOS Steam Factorio 2.1.25 client at:

```
/Users/abuie/Library/Application Support/Steam/steamapps/common/Factorio/factorio.app
```

The server was a disposable loopback stack: kind + pinned headless Factorio + bridge, in `observe` mode. RCON drove camera/screenshot calls only; `kubectl set image` caused the real rollout. The agent did not use a fixture renderer for this demo.

## Human sign-off checklist

1. Watch `m2-rollout-real-client.mp4` and open the colour close-ups.
2. Confirm that, while old and new pods coexist, the new pod has the rollout tint/`new-revision` marker and the line visibly turns over.
3. Confirm the workload header and Node Yard buildings do not move; only pod slots change.
4. Confirm the settled line has two new-revision pods and no lingering rollout tint.
5. If a live repeat is required, use the procedure below rather than accepting the recording as a substitute.
6. Record the M2 gate verdict on KUB-52. M3 starts only after an accepted human verdict.

## Optional live repeat

### 1. Build and verify the M2 stack

From a checkout of `ab2525/kubetorio` at the verified M2 head:

```sh
make build
make test
make lint
make e2e-live FACTORIO_IMAGE=kubetorio-factorio:gate
```

`make e2e-live` creates and destroys its own kind/compose stack. The seven M2 scenarios are:

- `scale`
- `delete-pod`
- `rolling-update`
- `restart-bridge`
- `save-restart`
- `layout-store-rebuild`
- `cold-starts-identical`

### 2. Start a disposable real-client stack

The exact agent automation is retained under `demo/` as evidence (it uses this session's absolute paths). Its shape is:

1. Create a two-node kind cluster with `test/e2e/kind.yaml`.
2. Write an internal kubeconfig and an observe-mode bridge config with context name `kind-e2e`.
3. Load `kubetorio-e2e-busybox:1.36` and `:1.37` into kind.
4. Start `test/e2e/compose.yaml` with a compose override that:
   - mounts a disposable `server-settings.json` (`require_user_verification=false`, `allow_commands=true`, `auto_pause=false`);
   - maps a free host UDP port (the capture used `127.0.0.1:34210`) to container UDP `34197`;
   - keeps RCON on `127.0.0.1:27015`.
5. Apply `test/e2e/manifests/namespace.yaml` and `web.yaml`. For a longer visible old/new overlap, change the demo manifest's `sleep 5` to `sleep 30` before applying.

Do not expose the server publicly. Use an isolated client write-data directory and the current mod directory, as in `Main/KUB-43/factorio-demo-capture.md`.

### 3. Connect the real client

```sh
FACTORIO_BIN='/Users/abuie/Library/Application Support/Steam/steamapps/common/Factorio/factorio.app/Contents/MacOS/factorio'
DEMO='<disposable-client-work-dir>'
cd "$DEMO"
"$FACTORIO_BIN" -c "$DEMO/client-config.ini" \
  --mp-connect 127.0.0.1:34210 \
  --password kubetorio \
  --mod-directory "$DEMO/mods"
```

The capture used an empty server `game_password` in the mounted settings while the compose entry point set the join password to `kubetorio`; if your override also sets a game password, use that value. Wait for the server log line `[JOIN] <user> joined the game` and the client log line `InGame`.

### 4. Find and frame the workload

Use the RCON client at `test/spikes/s2-replication/rcon.py`:

```sh
python3 test/spikes/s2-replication/rcon.py 127.0.0.1 27015 kubetorio '/kt-dump kind-e2e' > dump.json
jq '.entities[] | select(.tags.namespace=="kubetorio-e2e") | {key,label,badges,position}' dump.json
```

Create a character if needed, teleport to the Deployment/web header (the capture used `{x=500,y=-56.5}` on `kt:kind-e2e`), then use `game.take_screenshot`. The M1 capture document has reusable Lua snippets.

### 5. Cause and watch the rollout

```sh
kubectl --kubeconfig <host-kubeconfig> -n kubetorio-e2e \
  set image deployment/web web=kubetorio-e2e-busybox:1.37
kubectl --kubeconfig <host-kubeconfig> -n kubetorio-e2e \
  rollout status deployment/web --timeout=120s
```

Watch the line while old and new pods coexist. Poll `/kt-dump` until at least one old pod key remains and a new pod has `badges:["new-revision"]`; capture that state. After the rollout, verify the old keys are gone, two new pods remain, and `new-revision` is cleared.

For the nameplate OCR check, crop the label, upscale 300%, convert to greyscale, threshold at 35%, then run macOS Vision. The capture's close-up OCR read `kubetorio-eze` for `kubetorio-e2e`; keep the colour original as the evidence.

### 6. Clean up

Stop only the client/server/kind processes started for the demo. Leave any pre-existing Factorio server or other tickets' kind clusters alone.

```sh
# docker compose --project-name <demo-project> ... down -v --remove-orphans
# kind delete cluster --name <demo-cluster>
```

The capture cleaned its own client process, compose project/volumes and `kubetorio-m2-demo` kind cluster.