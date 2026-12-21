#!/bin/bash
set -euo pipefail
REPO='/Users/abuie/Library/Application Support/Tomrade/cache/general-work/29b0efdf2241f3912016178388d7e11533fb463ad5bb7799e3eab55d484b9194/kubetorio'
DEMO=$(cat /tmp/kub52-demo-dir)
RCON=(python3 "$REPO/test/spikes/s2-replication/rcon.py" 127.0.0.1 27015 kubetorio)
KUBECTL=(kubectl --kubeconfig "$DEMO/host-kubeconfig")
SHOTS="$DEMO/client-write/script-output"
dump() { "${RCON[@]}" '/kt-dump kind-e2e' > "$1"; }
shot() {
  local file=$1
  rm -f "$SHOTS/$file"
  "${RCON[@]}" "/c local p=game.connected_players[1]; game.take_screenshot{player=p,by_player=p,path=\"$file\",resolution={x=2560,y=1440},zoom=3,position={x=502,y=-56.5},show_gui=false,show_entity_info=false,anti_alias=true}" >/dev/null
  for _ in $(seq 1 20); do [ -s "$SHOTS/$file" ] && return; sleep 0.25; done
  return 1
}
shot m2-rollout-close-before.png
dump "$DEMO/dump-close-before.json"
old_keys=$(jq -r '.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod") | .key' "$DEMO/dump-close-before.json")
echo "[$(date -u +%FT%TZ)] reverting image to 1.36 for close-up capture"
"${KUBECTL[@]}" -n kubetorio-e2e set image deployment/web web=kubetorio-e2e-busybox:1.36
for _ in $(seq 1 80); do
  dump "$DEMO/dump-close-during.json"
  old_present=false
  while IFS= read -r key; do
    [ -z "$key" ] && continue
    if jq -e --arg key "$key" '.entities[] | select(.key==$key)' "$DEMO/dump-close-during.json" >/dev/null; then old_present=true; fi
  done <<< "$old_keys"
  new_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod" and ((.badges // []) | index("new-revision")))] | length' "$DEMO/dump-close-during.json")
  if [ "$old_present" = true ] && [ "$new_count" -gt 0 ]; then break; fi
  sleep 0.25
done
if [ "$old_present" != true ] || [ "$new_count" -eq 0 ]; then echo 'no close-up coexistence' >&2; exit 1; fi
echo "[$(date -u +%FT%TZ)] close-up coexistence: old=$old_present new-revision=$new_count"
shot m2-rollout-close-during.png
"${KUBECTL[@]}" -n kubetorio-e2e rollout status deployment/web --timeout=120s
for _ in $(seq 1 120); do
  dump "$DEMO/dump-close-after.json"
  new_count=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod" and ((.badges // []) | index("new-revision")))] | length' "$DEMO/dump-close-after.json")
  pods=$(jq '[.entities[] | select(.tags.namespace=="kubetorio-e2e" and .tags.role=="pod")] | length' "$DEMO/dump-close-after.json")
  [ "$new_count" -eq 0 ] && [ "$pods" -eq 2 ] && break
  sleep 0.5
done
shot m2-rollout-close-after.png
jq -c '.entities[] | select(.tags.namespace=="kubetorio-e2e") | {key,label,badges,position}' "$DEMO/dump-close-during.json" > "$DEMO/close-during-entities.jsonl"
echo "close-up new-revision remaining=$new_count pods=$pods"