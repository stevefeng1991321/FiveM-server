# FiveM-server (obz-game)

A local **FiveM** dedicated server running the **[Qbox Stable](https://docs.qbox.re/)** framework, managed with **txAdmin**, and extended with custom map assets.

## Stack

| Component | Version / notes |
|-----------|-----------------|
| [FXServer](https://runtime.fivem.net/artifacts/fivem/build_server_windows/master/) | Bundled in `FXServer/` |
| [txAdmin](https://github.com/tabarra/txAdmin) | Profile: `default` |
| [Qbox](https://github.com/Qbox-project) | Recipe base: `Qbox_1D3630.base` |
| [ox_lib](https://github.com/overextended/ox_lib) / [oxmysql](https://github.com/overextended/oxmysql) | Inventory, target, doors, fuel |
| [NPWD](https://github.com/project-error/npwd) | In-game phone |
| MariaDB / MySQL | Required for `qbx_core` + `oxmysql` |

## Prerequisites

1. **FiveM server license** — [Cfx.re Keymaster](https://keymaster.fivem.net/)
2. **MariaDB or MySQL** — database `qbox` (user/password in `server.cfg`)
3. **GTA V (legitimate copy)** — Steam, Epic, or Rockstar; FiveM client needs `GTA5.exe`  
   Typical Steam path:  
   `C:\Program Files (x86)\Steam\steamapps\common\Grand Theft Auto V\GTA5.exe`
4. **FiveM client** — [fivem.net](https://fivem.net/) (separate from this repo)

## Repository layout

```
FiveM-server/
├── FXServer/                 # FiveM server binaries (FXServer.exe)
├── txData/
│   ├── default/              # txAdmin profile (config, logs, player DB)
│   │   └── config.json       # Points server dataPath to Qbox folder
│   ├── Qbox_1D3630.base/     # Active server data
│   │   ├── server.cfg        # Main config — license, MySQL, ensure lines
│   │   ├── ox.cfg, voice.cfg, permissions.cfg, misc.cfg
│   │   └── resources/
│   │       ├── [ox]/         # ox_lib, ox_inventory, ox_target, …
│   │       ├── [qbx]/        # qbx_core, garages, hud, …
│   │       ├── [standalone]/ # appearance, banking, loadscreen, …
│   │       ├── [voice]/      # pma-voice
│   │       ├── [npwd]/       # Phone
│   │       └── [assets]/     # Custom MLOs / maps (see below)
│   └── install-qbox-stable.ps1   # Re-clone Qbox resources from GitHub
└── README.md
```

## Quick start

### 1. Configure secrets

Edit `txData/Qbox_1D3630.base/server.cfg`:

- `sv_licenseKey` — your Keymaster server key
- `mysql_connection_string` — match your local MySQL/MariaDB
- `add_principal` — your FiveM identifier for admin

Do not commit real keys or passwords to a public repository.

### 2. Database

Create the database and user (example):

```sql
CREATE DATABASE qbox CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'qbox'@'localhost' IDENTIFIED BY 'your_password';
GRANT ALL PRIVILEGES ON qbox.* TO 'qbox'@'localhost';
FLUSH PRIVILEGES;
```

Qbox will create tables on first start. If logs mention a missing `properties` table, either create it per Qbox docs or remove it from `qbx_core` config.

### 3. txAdmin data path

Ensure `txData/default/config.json` `server.dataPath` matches this machine, for example:

```json
"dataPath": "D:/Github/FiveM-server/txData/Qbox_1D3630.base/"
```

Use forward slashes on Windows.

### 4. Start the server

From the repo root:

```powershell
.\FXServer\FXServer.exe +set serverProfile default
```

Or use **txAdmin**: open [http://localhost:40120](http://localhost:40120) and start the server from the panel.

### 5. Connect (client)

1. Install **GTA V** and run it once via Steam/Rockstar if needed.
2. Install and open the **FiveM** client.
3. In-game console (F8) or direct connect:

```
connect localhost:30120
```

Replace `localhost` with your LAN IP for other PCs on the network.

## Custom assets

Map and MLO packs live in `txData/Qbox_1D3630.base/resources/[assets]/`.

| Resource | Description |
|----------|-------------|
| `bcso_gpd_mlo` | Free [Grapeseed BCSO sheriff station](https://www.gta5-mods.com/maps/new-grapeseed-station-bcso-1b71cfe2-e5b1-4198-b06c-ef4cbe661e87) MLO (~1687, 4886, 42) |

Started via `ensure [assets]` in `server.cfg`. See `resources/[assets]/README.md` for update and conflict notes.

## Reinstalling Qbox resources

To refresh scripts from upstream without the txAdmin recipe API:

```powershell
powershell -ExecutionPolicy Bypass -File "txData\install-qbox-stable.ps1"
```

Update `$ServerRoot` inside the script if your path differs from the default.

## Troubleshooting

### FiveM client: “Can't find GTA5.exe”

GTA V must be installed (e.g. via Steam). Verify:

```powershell
Test-Path "C:\Program Files (x86)\Steam\steamapps\common\Grand Theft Auto V\GTA5.exe"
```

Install the game from Steam, launch it once, then start the FiveM client again.

### Steam: “Conflicting Software” (ASProxy64.dll / Astrill VPN)

Astrill’s old **LSP proxy** can inject into Steam. Fix: in Astrill, hold **Ctrl** → **Help** → **LSP Uninstall**, then reboot. VPN can still work without LSP.

### Server won't load `[assets]`

The `[assets]` folder must exist under `resources/` with valid `fxmanifest.lua` per subfolder. After adding maps, restart the server or `ensure <resource>` in txAdmin.

### Port

Default game port: **30120** (TCP/UDP), set in `server.cfg` via `endpoint_add_*`.

## Links

- [FiveM docs](https://docs.fivem.net/)
- [Qbox documentation](https://docs.qbox.re/)
- [txAdmin docs](https://docs.txadmin.net/)
- [Cfx.re Keymaster](https://keymaster.fivem.net/)

## License

Server framework and resources are subject to their respective licenses (Qbox, Ox, NPWD, individual resource authors). This repository layout is for private server operation; redistribute third-party assets only according to their terms.
