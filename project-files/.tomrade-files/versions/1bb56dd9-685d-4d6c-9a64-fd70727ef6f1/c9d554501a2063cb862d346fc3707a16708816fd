#!/bin/bash
set -euo pipefail
REPO='/Users/abuie/Library/Application Support/Tomrade/cache/general-work/29b0efdf2241f3912016178388d7e11533fb463ad5bb7799e3eab55d484b9194/kubetorio'
DEMO=$(cat /tmp/kub52-demo-dir)
RCON=(python3 "$REPO/test/spikes/s2-replication/rcon.py" 127.0.0.1 27015 kubetorio)
KUBECTL=(kubectl --kubeconfig "$DEMO/host-kubeconfig")
SHOTS="$DEMO/client-write/script-output"
FRAMES="$DEMO/rollout-frames"
mkdir -p "$FRAMES"
rm -f "$FRAMES"/frame-*.png
dump() { "${RCON[@]}" '/kt-dump kind-e2e' > "$1"; }
frame() {
  local n=$1
  local file
  file=$(printf 'm2-frame-%03d.png' "$n")
  "${RCON[@]}" "/c local p=game.connected_players[1]; game.take_screenshot{player=p,by_player=p,path=\"$file\",resolution={x=2560,y=1440},zoom=3,position={x=502,y=-56.5},show_gui=false,show_entity_info=false,anti_alias=true}" >/dev/null
  for _ in $(seq 1 40); do
    if [ -s "$SHOTS/$file" ]; then cp "$SHOTS/$file" "$FRAMES/$(printf 'frame-%03d.png' "$n")"; return; fi
    sleep 0.1
  done
  echo "frame $n did not render" >&2
  return 1
}
dump "$DEMO/dump-video-before.json"
old_keys=$(jq -r '.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod") | .key' "$DEMO/dump-video-before.json")
echo "[$(date -u +%FT%TZ)] starting captured rollout to 1.37"
"${KUBECTL[@]}" -n kubetorio-e2e set image deployment/web web=kubetorio-e2e-busybox:1.37
for _ in $(seq 1 80); do
  dump "$DEMO/dump-video-trigger.json"
  old_present=false
  while IFS= read -r key; do
    [ -z "$key" ] && continue
    if jq -e --arg key "$key" '.entities[] | select(.key==$key)' "$DEMO/dump-video-trigger.json" >/dev/null; then old_present=true; fi
  done <<< "$old_keys"
  new_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod" and ((.badges // []) | index("new-revision")))] | length' "$DEMO/dump-video-trigger.json")
  if [ "$old_present" = true ] && [ "$new_count" -gt 0 ]; then break; fi
  sleep 0.25
done
if [ "$old_present" != true ] || [ "$new_count" -eq 0 ]; then echo 'no video coexistence' >&2; exit 1; fi
echo "[$(date -u +%FT%TZ)] recording 20 real-client frames"
for n in $(seq 1 20); do
  echo "frame $n at $(date -u +%FT%TZ)"
  frame "$n"
  sleep 0.5
done
"${KUBECTL[@]}" -n kubetorio-e2e rollout status deployment/web --timeout=120s
dump "$DEMO/dump-video-after.json"
ffmpeg -y -framerate 2 -i "$FRAMES/frame-%03d.png" -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$DEMO/m2-rollout-real-client.mp4" >/tmp/kub52-ffmpeg.log 2>&1
ls -lh "$DEMO/m2-rollout-real-client.mp4"