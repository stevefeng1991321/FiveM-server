# Custom maps & MLOs (`[assets]`)

Drop standalone map resources here. Each subfolder needs its own `fxmanifest.lua`.

## Grapeseed BCSO Sheriff Station (installed)

**Mod:** [New Grapeseed Station BCSO v2.2](https://www.gta5-mods.com/maps/new-grapeseed-station-bcso-1b71cfe2-e5b1-4198-b06c-ef4cbe661e87)  
**Resource:** `bcso_gpd_mlo` (in this folder)  
**Started via:** `ensure [assets]` in `server.cfg`

To update: replace the `bcso_gpd_mlo` folder and restart the server.

### In-game location

Grapeseed — replaces the **farmer’s market** area with a sheriff station (lobby, cells, offices, helipad, etc.).

Approximate coords for `/tp` or admin tools: **1687, 4886, 42** (verify in-game after install).

### Qbox / BCSO job

Your server already defines the **`bcso`** job in `qbx_core` and lists it under police inventory groups in `ox.cfg`. This MLO is map-only; add a police job resource later for duty, cuffs, and armory if needed.

### Doors (optional)

Wire interior doors with **`ox_doorlock`** so only `bcso` (or `police` / `sasp`) can open cells and armory. The mod author notes NPC navmesh/doors are not perfect yet.

### Conflicts

Do **not** install another Grapeseed MLO that edits the same `.ymap` / `.ybn` files (e.g. another farmer’s market or Grapeseed PD pack). Only one MLO per slot.

### Older free alternative (exterior-focused, smaller)

[NilWo – BCSO Grapeseed Station](https://www.gta5-mods.com/maps/blaine-county-sheriffs-office-grapeseed-station) — FiveM folder `bcsogrape1`, simpler interior. Use **either** this **or** `bcso_gpd_mlo`, not both.
