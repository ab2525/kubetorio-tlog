# M0 demo runbook — real client on an empty lab-tile surface

Purpose: reproduce the KUB-34 demo. The agent already ran this on 2026-12-20
with the Steam 2.1.25 client (see `M0-gate-report.md`); use this if a
human-witnessed run is wanted before sign-off.

## Prerequisites

- macOS with the Steam Factorio **2.1.25** client. A base-game client is
  enough; Space Age is not required. Complete Steam/Factorio.com login first
  if the client asks for it — the dev server has
  `require_user_verification=true`.
- Docker/OrbStack running, repository checked out at the pinned commit.
- The mod zip built: `make mod-zip` → `dist/kubetorio_0.0.1.zip`.

## 1. Start the dev server

Either start the full stack:

```sh
make dev
```

or, for the M0 empty-surface demo only (no Kubernetes needed):

```sh
docker compose -f deploy/compose/compose.yaml up --build -d factorio
```

The server listens on `127.0.0.1:34197` (UDP) with game password
`kubetorio`. RCON is loopback-only (`127.0.0.1:27015`, password `kubetorio`).

## 2. Put the exact mod on the client

The mod is private (not on the portal), so join-time sync cannot download it
(S6). Copy the unchanged zip into the client's mods folder and enable it:

```sh
cp dist/kubetorio_0.0.1.zip \
  "$HOME/Library/Application Support/factorio/mods/"
```

In Factorio → Mods, enable Kubetorio 0.0.1 and disable Space Age, Quality,
Elevated Rails and Recycler so the client matches
`deploy/compose/mod-list.json`. Do not unzip the mod.

## 3. Create the empty lab surface

From the in-game console (the first player is admin; `allow_commands` is
`admins-only`), run:

```lua
/c local s = game.create_surface("kt:m0-demo");
s.generate_with_lab_tiles = true;
s.always_day = true;
s.peaceful_mode = true;
s.request_to_generate_chunks({x=0,y=0}, 0);
s.force_generate_chunk_requests();
game.player.teleport({x=0,y=0}, s)
```

To exercise the product path instead, apply a fixture containing only
`ctx` and `label` with `kubetorio render-fixture`; the bridge's first op is
`surface.ensure`, which creates the same lab-tile/always-day surface and its
plaza chunks. Then teleport as above.

## 4. Verify and capture

Stand at `(0,0)` on `kt:m0-demo` and run:

```lua
/c local p = game.player;
game.print("surface=" .. p.surface.name ..
  " tile=" .. p.surface.get_tile(p.position).name ..
  " darkness=" .. tostring(p.surface.darkness) ..
  " always_day=" .. tostring(p.surface.always_day))
```

Expected: `surface=kt:m0-demo tile=lab-dark-1 darkness=0 always_day=true`.
Take a screenshot (`game.take_screenshot` or the OS screenshot tool) showing
the player standing on the empty lab surface. Confirm the client log has no
`ModsMismatch` and no desync report.

## 5. Clean up

- Leave the game, close the client.
- `docker compose -f deploy/compose/compose.yaml down` (add `-v` only if the
  disposable dev save should also be removed).

Sign-off stays with the human reviewer; this runbook only reproduces the
evidence.