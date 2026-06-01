# Qbox Stable install via git clone (avoids txAdmin GitHub API rate limits)
# Run: powershell -ExecutionPolicy Bypass -File "D:\05_FiveM\txData\install-qbox-stable.ps1"

$ErrorActionPreference = "Stop"
$ServerRoot = "D:\05_FiveM\txData\Qbox_1D3630.base"
$Tmp = Join-Path $ServerRoot "tmp"

function Ensure-Dir($Path) {
    if (-not (Test-Path -LiteralPath $Path)) {
        [void][System.IO.Directory]::CreateDirectory($Path)
    }
}

function Clone-Repo {
    param(
        [string]$Url,
        [string]$Ref,
        [string]$Dest,
        [string]$Subpath = $null
    )
    Write-Host "[clone] $Url -> $Dest (ref: $Ref)" -ForegroundColor Cyan
    $destParent = Split-Path $Dest -Parent
    Ensure-Dir $destParent

    if (Test-Path -LiteralPath $Dest) {
        Remove-Item -LiteralPath $Dest -Recurse -Force
    }

    $cloneTmp = Join-Path $env:TEMP ("qbox-git-" + [guid]::NewGuid().ToString("n"))
    git clone --depth 1 --branch $Ref $Url $cloneTmp
    if ($LASTEXITCODE -ne 0) { throw "git clone failed: $Url" }

    if ($Subpath) {
        Ensure-Dir $Dest
        $src = Join-Path $cloneTmp $Subpath
        if (-not (Test-Path -LiteralPath $src)) { throw "Subpath not found: $src" }
        Get-ChildItem -LiteralPath $src | Copy-Item -Destination $Dest -Recurse -Force
    } else {
        Move-Item -LiteralPath $cloneTmp -Destination $Dest -Force
        return
    }

    Remove-Item $cloneTmp -Recurse -Force
}

function Install-Zip {
    param(
        [string]$Url,
        [string]$ZipName,
        [string]$DestDir
    )
    Write-Host "[zip] $ZipName -> $DestDir" -ForegroundColor Cyan
    Ensure-Dir $Tmp
    Ensure-Dir $DestDir
    $zipPath = Join-Path $Tmp $ZipName
    $web = New-Object System.Net.WebClient
    $web.DownloadFile($Url, $zipPath)

    $extractTmp = Join-Path $Tmp ("extract-" + [guid]::NewGuid().ToString("n"))
    Ensure-Dir $extractTmp
    Expand-Archive -Path $zipPath -DestinationPath $extractTmp -Force

    $entries = Get-ChildItem $extractTmp
    if ($entries.Count -eq 1 -and $entries[0].PSIsContainer) {
        $target = Join-Path $DestDir $entries[0].Name
        if (Test-Path -LiteralPath $target) {
            Remove-Item -LiteralPath $target -Recurse -Force
        }
        Move-Item -LiteralPath $entries[0].FullName -Destination $target -Force
    } else {
        $folderName = [System.IO.Path]::GetFileNameWithoutExtension($ZipName)
        $target = Join-Path $DestDir $folderName
        if (Test-Path -LiteralPath $target) {
            Remove-Item -LiteralPath $target -Recurse -Force
        }
        Move-Item -LiteralPath $extractTmp -Destination $target -Force
        return
    }
    Remove-Item $extractTmp -Recurse -Force
}

function Download-File {
    param([string]$Url, [string]$Dest)
    Ensure-Dir (Split-Path $Dest -Parent)
    $web = New-Object System.Net.WebClient
    $web.DownloadFile($Url, $Dest)
}

Write-Host "=== Qbox Stable (git clone) ===" -ForegroundColor Green
Write-Host "Server root: $ServerRoot"

if (Test-Path -LiteralPath $ServerRoot) {
    Write-Host "Removing existing server folder..."
    Remove-Item -LiteralPath $ServerRoot -Recurse -Force
}
Ensure-Dir $ServerRoot
Set-Location $ServerRoot

# --- Base configs (txAdminRecipe) ---
Clone-Repo "https://github.com/qbox-project/txAdminRecipe" "main" (Join-Path $Tmp "qbox")
Copy-Item (Join-Path $Tmp "qbox\server.cfg") "$ServerRoot\server.cfg" -Force
Copy-Item (Join-Path $Tmp "qbox\permissions.cfg") "$ServerRoot\permissions.cfg" -Force
Copy-Item (Join-Path $Tmp "qbox\ox.cfg") "$ServerRoot\ox.cfg" -Force
Copy-Item (Join-Path $Tmp "qbox\voice.cfg") "$ServerRoot\voice.cfg" -Force
Copy-Item (Join-Path $Tmp "qbox\misc.cfg") "$ServerRoot\misc.cfg" -Force
Copy-Item (Join-Path $Tmp "qbox\myLogo.png") "$ServerRoot\myLogo.png" -Force

# --- Git clones ---
Clone-Repo "https://github.com/citizenfx/cfx-server-data" "master" (Join-Path $ServerRoot "resources\[cfx-default]") "resources"
$chatPath = Join-Path $ServerRoot "resources\[cfx-default]\[gameplay]\chat"
if (Test-Path -LiteralPath $chatPath) { Remove-Item -LiteralPath $chatPath -Recurse -Force }

Clone-Repo "https://github.com/Bob74/bob74_ipl" "master" (Join-Path $ServerRoot "resources\[standalone]\bob74_ipl")
Clone-Repo "https://github.com/qbox-project/safecracker" "main" (Join-Path $ServerRoot "resources\[standalone]\safecracker")
Clone-Repo "https://github.com/qbox-project/mhacking" "main" (Join-Path $ServerRoot "resources\[standalone]\mhacking")
Clone-Repo "https://github.com/Scullyy/scully_emotemenu" "main" (Join-Path $ServerRoot "resources\[standalone]\scully_emotemenu")
Clone-Repo "https://github.com/ultrahacx/ultra-voltlab" "main" (Join-Path $ServerRoot "resources\[standalone]\ultra-voltlab")
Clone-Repo "https://github.com/BaziForYou/MugShotBase64" "main" (Join-Path $ServerRoot "resources\[standalone]\MugShotBase64") "MugShotBase64"
Download-File "https://raw.githubusercontent.com/BaziForYou/MugShotBase64/main/README.md" (Join-Path $ServerRoot "resources\[standalone]\MugShotBase64\README.md")
Download-File "https://raw.githubusercontent.com/BaziForYou/MugShotBase64/main/LICENSE.md" (Join-Path $ServerRoot "resources\[standalone]\MugShotBase64\LICENSE.md")
Clone-Repo "https://github.com/AvarianKnight/pma-voice" "main" (Join-Path $ServerRoot "resources\[voice]\pma-voice")
Clone-Repo "https://github.com/communityox/ox_fuel" "main" (Join-Path $ServerRoot "resources\[ox]\ox_fuel")
Clone-Repo "https://github.com/Qbox-project/qbx_npwd" "main" (Join-Path $ServerRoot "resources\[npwd]\qbx_npwd")

# --- Release ZIPs ---
$standalone = Join-Path $ServerRoot "resources\[standalone]"
$qbx = Join-Path $ServerRoot "resources\[qbx]"
$ox = Join-Path $ServerRoot "resources\[ox]"
$npwd = Join-Path $ServerRoot "resources\[npwd]"
$npwdApps = Join-Path $ServerRoot "resources\[npwd-apps]"

Install-Zip "https://github.com/itschip/screencapture/releases/latest/download/screencapture.zip" "screencapture.zip" $standalone
Install-Zip "https://github.com/Renewed-Scripts/Renewed-Banking/releases/latest/download/Renewed-Banking.zip" "Renewed-Banking.zip" $standalone
Install-Zip "https://github.com/iLLeniumStudios/illenium-appearance/releases/latest/download/illenium-appearance.zip" "illenium-appearance.zip" $standalone
Install-Zip "https://github.com/D4isDAVID/loadscreen/releases/latest/download/loadscreen.zip" "loadscreen.zip" $standalone
$logoDest = Join-Path $standalone "loadscreen\html\assets\logo.png"
Ensure-Dir (Split-Path $logoDest -Parent)
Copy-Item -LiteralPath "$ServerRoot\myLogo.png" -Destination $logoDest -Force
Install-Zip "https://github.com/Manason/mana_audio/releases/latest/download/mana_audio.zip" "mana_audio.zip" $standalone
Install-Zip "https://github.com/qbox-project/qbx_radio/releases/latest/download/qbx_radio.zip" "qbx_radio.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_core/releases/latest/download/qbx_core.zip" "qbx_core.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_vehicles/releases/latest/download/qbx_vehicles.zip" "qbx_vehicles.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_management/releases/latest/download/qbx_management.zip" "qbx_management.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_diving/releases/latest/download/qbx_diving.zip" "qbx_diving.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_divegear/releases/latest/download/qbx_divegear.zip" "qbx_divegear.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_binoculars/releases/latest/download/qbx_binoculars.zip" "qbx_binoculars.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_truckrobbery/releases/latest/download/qbx_truckrobbery.zip" "qbx_truckrobbery.zip" $qbx
Install-Zip "https://github.com/Renewed-Scripts/Renewed-Weathersync/releases/latest/download/Renewed-Weathersync.zip" "Renewed-Weathersync.zip" $standalone
Install-Zip "https://github.com/xT-Development/xt-prison/releases/latest/download/xt-prison.zip" "xt-prison.zip" $standalone
Install-Zip "https://github.com/QuantumMalice/vehiclehandler/releases/latest/download/vehiclehandler.zip" "vehiclehandler.zip" $standalone
Install-Zip "https://github.com/qbox-project/qbx_garages/releases/latest/download/qbx_garages.zip" "qbx_garages.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_smallresources/releases/latest/download/qbx_smallresources.zip" "qbx_smallresources.zip" $qbx
Install-Zip "https://github.com/Qbox-project/qbx_density/releases/latest/download/qbx_density.zip" "qbx_density.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_adminmenu/releases/latest/download/qbx_adminmenu.zip" "qbx_adminmenu.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_hud/releases/latest/download/qbx_hud.zip" "qbx_hud.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_spawn/releases/latest/download/qbx_spawn.zip" "qbx_spawn.zip" $qbx
Install-Zip "https://github.com/qbox-project/qbx_customs/releases/latest/download/qbx_customs.zip" "qbx_customs.zip" $qbx
Install-Zip "https://github.com/communityox/ox_lib/releases/latest/download/ox_lib.zip" "ox_lib.zip" $ox
Install-Zip "https://github.com/communityox/ox_target/releases/latest/download/ox_target.zip" "ox_target.zip" $ox
Install-Zip "https://github.com/communityox/oxmysql/releases/latest/download/oxmysql.zip" "oxmysql.zip" $ox
Install-Zip "https://github.com/communityox/ox_doorlock/releases/latest/download/ox_doorlock.zip" "ox_doorlock.zip" $ox
Install-Zip "https://github.com/communityox/ox_inventory/releases/latest/download/ox_inventory.zip" "ox_inventory.zip" $ox
$itemsDest = Join-Path $ox "ox_inventory\data\items.lua"
Ensure-Dir (Split-Path $itemsDest -Parent)
Copy-Item -LiteralPath (Join-Path $Tmp "qbox\items.lua") -Destination $itemsDest -Force
Install-Zip "https://github.com/project-error/npwd/releases/download/3.14.3/npwd.zip" "npwd.zip" $npwd
$npwdConfig = Join-Path $npwd "npwd\config.json"
Ensure-Dir (Split-Path $npwdConfig -Parent)
Copy-Item -LiteralPath (Join-Path $npwd "qbx_npwd\config.json") -Destination $npwdConfig -Force
Install-Zip "https://github.com/Qbox-project/npwd_qbx_mail/releases/latest/download/npwd_qbx_mail.zip" "npwd_qbx_mail.zip" $npwdApps

# --- Cleanup tmp downloads (keep qbox folder for SQL reference) ---
Get-ChildItem $Tmp -Filter "*.zip" -ErrorAction SilentlyContinue | Remove-Item -Force

Write-Host ""
Write-Host "=== Install complete ===" -ForegroundColor Green
Write-Host "Resources: $(Join-Path $ServerRoot 'resources')"
Write-Host ""
Write-Host "Import these SQL files into MariaDB (in order):" -ForegroundColor Yellow
Write-Host "  1. $Tmp\qbox\qbox.sql"
Write-Host "  2. $(Join-Path $qbx 'qbx_core\qbx_core.sql')"
Write-Host "  3. $(Join-Path $qbx 'qbx_vehicles\vehicles.sql')"
Write-Host "  4. $(Join-Path $npwd 'npwd\import.sql')"
Write-Host ""
Write-Host "Then in txAdmin: point server data to $ServerRoot" -ForegroundColor Yellow
Write-Host "Edit server.cfg: set mysql_connection_string and sv_licenseKey" -ForegroundColor Yellow
Write-Host "Skip recipe deploy - start the server from txAdmin." -ForegroundColor Yellow
