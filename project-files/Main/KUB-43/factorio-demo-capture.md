# Factorio client capture and OCR

Use this on the macOS development machine. These are capture notes, not product behavior.

## Factorio 2.1.25 Steam client

Binary:

```
/Users/abuie/Library/Application Support/Steam/steamapps/common/Factorio/factorio.app/Contents/MacOS/factorio
```

The normal user data directory is:

```
/Users/abuie/Library/Application Support/factorio
```

Do not search `/Applications` first; the Steam install is the known-good client.

### Isolated local server and real graphical client

For repeatable evidence, keep both peers on the same mod directory and use temporary `write-data` directories. A `-c` config selects the write-data directory:

```ini
[path]
read-data=__PATH__system-read-data__
write-data=/absolute/path/to/tmp/client-write

[general]
locale=en

[graphics]
full-screen=false
window-size=1600x900
```

Use a `mod-list.json` with `base` and `kubetorio` enabled and `elevated-rails`, `quality`, `recycler`, and `space-age` disabled. Create a save with the same binary and mod directory, then start the loopback server:

```sh
"$FACTORIO_BIN" -c server-config.ini --create /tmp/.../m1.zip --mod-directory /tmp/.../mods
"$FACTORIO_BIN" -c server-config.ini \
  --start-server /tmp/.../m1.zip \
  --mod-directory /tmp/.../mods \
  --server-settings server-settings.json \
  --port 34210 \
  --rcon-bind 127.0.0.1:27030 \
  --rcon-password kubetorio
```

Start the real client, from a directory containing `steam_appid.txt` with `427520`:

```sh
"$FACTORIO_BIN" -c client-config.ini \
  --mp-connect 127.0.0.1:34210 \
  --mod-directory /tmp/.../mods
```

For disposable gate runs, use `require_user_verification=false`, an empty `game_password`, `auto_pause=false`, and `allow_commands=true`. Do not publish the server. Use `deploy/compose/server-settings.json` unchanged for product-path verification; only a deliberate throwaway capture may override its account/password settings.

### Apply the fixture and capture

Build and apply the product fixture:

```sh
make -C kubetorio build
kubetorio/bridge/bin/kubetorio render-fixture \
  --fixture kubetorio/test/fixtures/three-district.yaml \
  --rcon-addr 127.0.0.1:27030 \
  --rcon-password kubetorio
```

The repository's `test/spikes/s2-replication/rcon.py` is a small Source RCON client:

```sh
python3 kubetorio/test/spikes/s2-replication/rcon.py \
  127.0.0.1 27030 kubetorio '/c rcon.print(#game.connected_players)'
```

Teleport the connected player and request a screenshot from that real client:

```lua
/c local p=game.connected_players[1];
if p.controller_type==defines.controllers.cutscene then p.exit_cutscene() end;
if not p.character then p.create_character() end;
p.teleport({x=-28,y=-36}, "kt:three-district-factory")
```

```lua
/c local p=game.connected_players[1];
game.take_screenshot{
  player=p, by_player=p,
  path="m1-three-district-overview.png",
  resolution={x=2560,y=1440},
  zoom=0.25,
  position={x=-28,y=-36},
  show_gui=false,
  show_entity_info=true,
  anti_alias=true
}
```

The file appears under the **client** config's `write-data/script-output/` directory. Useful close-ups for the three 72×56 districts are `zoom=0.9`, `resolution={x=2048,y=1280}`, and camera centres `(-108,-48)` for Smelting, `(-28,-48)` for Circuits, and `(52,-48)` for Logistics. Inspect both server and client logs for `desync`, `ModsMismatch`, and errors, and record the actual join line. Clean up only the client/server processes you started.

## OCR that works for Factorio labels

On Apple silicon, compile a small macOS Vision helper with:

```sh
swiftc -O -framework Vision -framework AppKit vision-ocr.swift -o vision-ocr
```

The helper loads each image with `NSImage`, creates a `VNImageRequestHandler`, and runs `VNRecognizeTextRequest` at `.accurate` with `recognitionLanguages = ["en-US"]`. Running Vision directly on a full-colour Factorio screenshot did not detect the coloured nameplates.

The reliable preprocessing was:

1. Crop just around the nameplate/label.
2. Upscale 300%.
3. Convert to greyscale.
4. Threshold/flatten to 1-bit monochrome at **35%**.
5. Run Vision on the result.

For example:

```sh
magick input.png -crop 760x190+644+65 +repage \
  -resize 300% -colorspace Gray -threshold 35% -monochrome \
  label-bw-35.png
./vision-ocr label-bw-35.png
```

For the close-up captures above, the crop origin puts the district nameplate near the upper centre. At 35% the Vision helper read `Smelting`, `Circuits`, and `Logistics` from the KUB-43 close-ups. A 50% threshold also read Circuits and Logistics, but 35% was the only tested level that read all three. Tesseract was slower and less reliable on the coloured originals. Keep the colour screenshot as evidence; the 1-bit image is only an OCR aid.

## Current KUB-43 evidence

The persistent screenshots are in `Main/KUB-43/` in project Files:

- `m1-three-district-overview.png` — all three districts.
- `m1-factory-client.png` — real Steam client with GUI.
- `m1-smelting-close.png`, `m1-circuits-close.png`, `m1-logistics-close.png` — district close-ups.
- `m1-smelting-pods-close.png` — workload/pod detail.

These prove that the agent-driven real client rendered the fixture. They do not replace the gate's required second-person recognition check or human sign-off.
