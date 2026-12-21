#!/bin/bash
set -euo pipefail
REPO='/Users/abuie/Library/Application Support/Tomrade/cache/general-work/29b0efdf2241f3912016178388d7e11533fb463ad5bb7799e3eab55d484b9194/kubetorio'
DEMO='/Users/abuie/Library/Application Support/Tomrade/cache/general-work/719de16562a7d645f25227ef42acb4f95f299a1c096b436697870fe8ae156dca/m2-demo'
CLUSTER=kubetorio-m2-demo
PROJECT=kubetorio-m2-demo
mkdir -p "$DEMO"/{config,saves,layout,client-write,mods/kubetorio}
cp -R "$REPO/mod/kubetorio/." "$DEMO/mods/kubetorio/"
cat > "$DEMO/mods/mod-list.json" <<'EOF'
{
  "mods": [
    { "name": "base", "enabled": true },
    { "name": "kubetorio", "enabled": true },
    { "name": "elevated-rails", "enabled": false },
    { "name": "quality", "enabled": false },
    { "name": "recycler", "enabled": false },
    { "name": "space-age", "enabled": false }
  ]
}
EOF
cat > "$DEMO/server-settings.json" <<'EOF'
{
  "name": "Kubetorio M2 gate",
  "description": "KUB-52 agent-driven real-client rollout capture",
  "tags": ["kubetorio", "m2", "gate"],
  "max_players": 0,
  "visibility": {"public": false, "lan": false},
  "username": "", "password": "", "token": "",
  "game_password": "",
  "require_user_verification": false,
  "max_upload_in_kilobytes_per_second": 0,
  "max_upload_slots": 5,
  "minimum_latency_in_ticks": 0,
  "ignore_player_limit_for_returning_players": false,
  "allow_commands": "true",
  "autosave_interval": 0,
  "autosave_slots": 1,
  "afk_autokick_interval": 0,
  "auto_pause": false,
  "auto_pause_when_players_connect": false,
  "only_admins_can_pause_the_game": true,
  "autosave_only_on_server": true,
  "non_blocking_saving": false,
  "minimum_segment_size": 25,
  "minimum_segment_size_peer_count": 20,
  "maximum_segment_size": 100,
  "maximum_segment_size_peer_count": 10
}
EOF
cat > "$DEMO/override.yaml" <<EOF
services:
  factorio:
    ports:
      - "127.0.0.1:34210:34197/udp"
    volumes:
      - "$DEMO/server-settings.json:/opt/factorio/server-settings.json:ro"
EOF
cat > "$DEMO/client-config.ini" <<EOF
[path]
read-data=__PATH__system-read-data__
write-data=$DEMO/client-write
[general]
locale=en
[graphics]
full-screen=false
window-size=1600x900
EOF
printf '427520\n' > "$DEMO/steam_appid.txt"

kind delete cluster --name "$CLUSTER" >/dev/null 2>&1 || true
KIND_EXPERIMENTAL_DOCKER_NETWORK=kind kind create cluster --name "$CLUSTER" --config "$REPO/test/e2e/kind.yaml" --image kindest/node:v1.31.0 --wait 180s
kind get kubeconfig --name "$CLUSTER" > "$DEMO/host-kubeconfig"
chmod 600 "$DEMO/host-kubeconfig"
kind get kubeconfig --name "$CLUSTER" --internal > "$DEMO/config/kubeconfig"
chmod 600 "$DEMO/config/kubeconfig"
kubectl --kubeconfig "$DEMO/config/kubeconfig" config set-cluster "kind-$CLUSTER" --insecure-skip-tls-verify=true >/dev/null
cat > "$DEMO/config/config.yaml" <<'EOF'
contexts:
  - name: kind-e2e
    kubeconfig: /etc/kubetorio/kubeconfig
    mode: observe
EOF
chmod 600 "$DEMO/config/config.yaml"
kubectl --kubeconfig "$DEMO/host-kubeconfig" wait --for=condition=Ready nodes --all --timeout=180s
kind load docker-image --name "$CLUSTER" kubetorio-e2e-busybox:1.36
kind load docker-image --name "$CLUSTER" kubetorio-e2e-busybox:1.37

MOD_VERSION=$(awk -F'"' '/"version"[[:space:]]*:/ {print $4; exit}' "$REPO/mod/kubetorio/info.json")
export KUBETORIO_E2E_DATA="$DEMO"
export KUBETORIO_E2E_RCON_PORT=27015
export KUBETORIO_E2E_KIND_NETWORK=kind
export KUBETORIO_E2E_BRIDGE_BINARY="$REPO/dist/kubetorio-linux-amd64"
export KUBETORIO_FACTORIO_IMAGE=kubetorio-factorio:gate
export KUBETORIO_MOD_ZIP="$REPO/dist/kubetorio_${MOD_VERSION}.zip"
export KUBETORIO_MOD_VERSION="$MOD_VERSION"
export KUBETORIO_RCON_PASSWORD=kubetorio
export GAME_PASSWORD=
docker compose --project-name "$PROJECT" -f "$REPO/test/e2e/compose.yaml" -f "$DEMO/override.yaml" up -d
printf '%s\n' "$DEMO" > /tmp/kub52-demo-dir
printf 'demo stack started in %s\n' "$DEMO"