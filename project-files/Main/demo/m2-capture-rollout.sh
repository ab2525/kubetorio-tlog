#!/bin/bash
set -euo pipefail
REPO='/Users/abuie/Library/Application Support/Tomrade/cache/general-work/29b0efdf2241f3912016178388d7e11533fb463ad5bb7799e3eab55d484b9194/kubetorio'
DEMO=$(cat /tmp/kub52-demo-dir)
RCON=(python3 "$REPO/test/spikes/s2-replication/rcon.py" 127.0.0.1 27015 kubetorio)
KUBECTL=(kubectl --kubeconfig "$DEMO/host-kubeconfig")
SHOTS="$DEMO/client-write/script-output"

dump() { "${RCON[@]}" '/kt-dump kind-e2e' > "$1"; }
screenshot() {
  local file=$1 zoom=$2 x=$3 y=$4
  rm -f "$SHOTS/$file"
  "${RCON[@]}" "/c local p=game.connected_players[1]; game.take_screenshot{player=p,by_player=p,path=\"$file\",resolution={x=2560,y=1440},zoom=$zoom,position={x=$x,y=$y},show_gui=true,show_entity_info=true,anti_alias=true}" >/dev/null
  for _ in $(seq 1 20); do
    if [ -s "$SHOTS/$file" ]; then return 0; fi
    sleep 0.25
  done
  echo "screenshot did not appear: $file" >&2
  return 1
}

echo "[$(date -u +%FT%TZ)] capturing baseline"
dump "$DEMO/dump-before.json"
screenshot m2-rollout-before.png 1.5 500 -56.5
screenshot m2-before-overview.png 0.65 512 -32
old_keys=$(jq -r '.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod") | .key' "$DEMO/dump-before.json")
printf '%s\n' "$old_keys" > "$DEMO/old-pod-keys.txt"

echo "[$(date -u +%FT%TZ)] triggering rollout to kubetorio-e2e-busybox:1.37"
"${KUBECTL[@]}" -n kubetorio-e2e set image deployment/web web=kubetorio-e2e-busybox:1.37

during=false
for _ in $(seq 1 80); do
  dump "$DEMO/dump-during.json"
  old_present=false
  while IFS= read -r key; do
    [ -z "$key" ] && continue
    if jq -e --arg key "$key" '.entities[] | select(.key==$key)' "$DEMO/dump-during.json" >/dev/null; then old_present=true; fi
  done <<< "$old_keys"
  new_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod" and ((.badges // []) | index("new-revision")))] | length' "$DEMO/dump-during.json")
  if [ "$old_present" = true ] && [ "$new_count" -gt 0 ]; then
    during=true
    break
  fi
  sleep 0.25
done
if [ "$during" != true ]; then
  echo 'did not observe old and new revisions together' >&2
  exit 1
fi
echo "[$(date -u +%FT%TZ)] old and new revisions coexist; capturing during rollout"
jq -c '.entities[] | select(.tags.namespace=="kubetorio-e2e") | {key,label,badges,position}' "$DEMO/dump-during.json" > "$DEMO/during-entities.jsonl"
screenshot m2-rollout-during.png 1.5 500 -56.5
screenshot m2-during-overview.png 0.65 512 -32

echo "[$(date -u +%FT%TZ)] waiting for rollout completion"
"${KUBECTL[@]}" -n kubetorio-e2e rollout status deployment/web --timeout=120s
for _ in $(seq 1 120); do
  dump "$DEMO/dump-after.json"
  remaining_old=0
  while IFS= read -r key; do
    [ -z "$key" ] && continue
    if jq -e --arg key "$key" '.entities[] | select(.key==$key)' "$DEMO/dump-after.json" >/dev/null; then remaining_old=$((remaining_old+1)); fi
  done <<< "$old_keys"
  new_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod" and ((.badges // []) | index("new-revision")))] | length' "$DEMO/dump-after.json")
  pod_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod")] | length' "$DEMO/dump-after.json")
  if [ "$remaining_old" -eq 0 ] && [ "$new_count" -eq 0 ] && [ "$pod_count" -eq 2 ]; then break; fi
  sleep 0.5
done
echo "[$(date -u +%FT%TZ)] capturing settled new revision"
screenshot m2-rollout-after.png 1.5 500 -56.5
screenshot m2-after-overview.png 0.65 512 -32
jq -c '.entities[] | select(.tags.namespace=="kubetorio-e2e") | {key,label,badges,position}' "$DEMO/dump-after.json" > "$DEMO/after-entities.jsonl"
printf 'old_remaining=%s new_revision_badges=%s pods=%s\n' "$remaining_old" "$new_count" "$pod_count"
ls -lh "$SHOTS"/m2-*.png