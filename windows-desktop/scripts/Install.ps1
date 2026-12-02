<#  Hanoi Winter desktop - installer
    Run from PowerShell (no admin needed):
      powershell -ExecutionPolicy Bypass -File .\scripts\Install.ps1
    Everything it changes is backed up to %LOCALAPPDATA%\HanoiWinterBackup and undone by Restore.ps1.
#>
$ErrorActionPreference = 'Stop'
$Root   = Split-Path $PSScriptRoot -Parent
$Backup = Join-Path $env:LOCALAPPDATA 'HanoiWinterBackup'
New-Item -ItemType Directory -Force $Backup | Out-Null
function Step($m) { Write-Host "`n==> $m" -ForegroundColor Cyan }

# ---------- 1. Inspect system ----------
Step 'Inspecting system'
$os = Get-CimInstance Win32_OperatingSystem
Add-Type -AssemblyName System.Windows.Forms
$scr = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$dpi = (Get-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' -Name AppliedDPI -ErrorAction SilentlyContinue).AppliedDPI
if (-not $dpi) { $dpi = 96 }
Write-Host ("Windows : {0} (build {1})" -f $os.Caption, $os.BuildNumber)
Write-Host ("Screen  : {0}x{1} logical, scaling {2}%" -f $scr.Width, $scr.Height, [int]($dpi/96*100))
if ($scr.Width -ne 1920 -or $scr.Height -ne 1080) {
  Write-Warning 'Layout was measured at 1920x1080; widgets will be anchored to the right edge of your screen.' }

$RmExe = @("$env:ProgramFiles\Rainmeter\Rainmeter.exe", "${env:ProgramFiles(x86)}\Rainmeter\Rainmeter.exe") |
         Where-Object { Test-Path $_ } | Select-Object -First 1
foreach ($t in 'Windhawk','StartAllBack','TranslucentTB','ExplorerPatcher','Open-Shell') {
  $hit = Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall' -ErrorAction SilentlyContinue |
         Get-ItemProperty | Where-Object { $_.DisplayName -like "*$t*" } | Select-Object -First 1
  Write-Host ("{0,-16}: {1}" -f $t, $(if ($hit) { "installed ($($hit.DisplayVersion))" } else { 'not found' }))
}
Write-Host ("Rainmeter       : {0}" -f $(if ($RmExe) { $RmExe } else { 'not found' }))

# ---------- 2. Rainmeter ----------
if (-not $RmExe) {
  $a = Read-Host 'Rainmeter (free, open source) is required. Install it now with winget? [y/N]'
  if ($a -ne 'y') { throw 'Rainmeter is required. Install from https://www.rainmeter.net and re-run.' }
  winget install --id Rainmeter.Rainmeter -e --accept-source-agreements --accept-package-agreements
  $RmExe = "$env:ProgramFiles\Rainmeter\Rainmeter.exe"
  if (-not (Test-Path $RmExe)) { throw 'Rainmeter install not found after winget.' }
}

# ---------- 3. Backups ----------
Step "Backing up current settings to $Backup"
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$desk = Get-ItemProperty 'HKCU:\Control Panel\Desktop'
if (-not (Test-Path "$Backup\wallpaper.json")) {   # keep the ORIGINAL on re-runs
  @{ Wallpaper = $desk.WallPaper; WallpaperStyle = $desk.WallpaperStyle; TileWallpaper = $desk.TileWallpaper } |
    ConvertTo-Json | Set-Content "$Backup\wallpaper.json"
  if ($desk.WallPaper -and (Test-Path $desk.WallPaper)) { Copy-Item $desk.WallPaper "$Backup\original-wallpaper$([IO.Path]::GetExtension($desk.WallPaper))" }
}
$RmIni = "$env:APPDATA\Rainmeter\Rainmeter.ini"
if (Test-Path $RmIni) { Copy-Item $RmIni "$Backup\Rainmeter.ini.$stamp" }
reg export 'HKCU\Software\Microsoft\Windows\Shell\Bags\1\Desktop' "$Backup\DesktopIcons.$stamp.reg" /y | Out-Null

# ---------- 4. Skins ----------
Step 'Installing skins'
$Docs = [Environment]::GetFolderPath('MyDocuments')
$SkinDst = Join-Path $Docs 'Rainmeter\Skins\HanoiWinter'
if (Test-Path $SkinDst) {   # preserve user images and edited variables
  Copy-Item "$SkinDst\@Resources\Images\*" "$Root\Skins\HanoiWinter\@Resources\Images\" -Force -ErrorAction SilentlyContinue }
New-Item -ItemType Directory -Force $SkinDst | Out-Null
Copy-Item "$Root\Skins\HanoiWinter\*" $SkinDst -Recurse -Force

# ---------- 5. Layout (positions measured from the reference at 1920x1080, right-anchored) ----------
Step 'Writing Rainmeter layout'
$W = $scr.Width
function R($x) { $W - (1920 - $x) }
$skins = [ordered]@{
  'HanoiWinter\Clock'      = @{ ini='Clock.ini';      X=(R 1232); Y=9   }
  'HanoiWinter\Calendar'   = @{ ini='Calendar.ini';   X=(R 1417); Y=6   }
  'HanoiWinter\Weather'    = @{ ini='Weather.ini';    X=(R 1597); Y=21  }
  'HanoiWinter\NetMonitor' = @{ ini='NetMonitor.ini'; X=(R 1730); Y=261 }
  'HanoiWinter\SysInfo'    = @{ ini='SysInfo.ini';    X=(R 1620); Y=644 }
}
$sb = [Text.StringBuilder]::new()
[void]$sb.AppendLine("[Rainmeter]`r`nSkinPath=$Docs\Rainmeter\Skins\`r`n")
foreach ($k in $skins.Keys) { $s = $skins[$k]
  [void]$sb.AppendLine("[$k]`r`nActive=$($s.ini)`r`nWindowX=$($s.X)`r`nWindowY=$($s.Y)`r`nClickThrough=0`r`nDraggable=0`r`nSnapEdges=0`r`nAlwaysOnTop=-2`r`nKeepOnScreen=1`r`nAlphaValue=255`r`n") }
$LayoutDir = "$env:APPDATA\Rainmeter\Layouts\HanoiWinter"
New-Item -ItemType Directory -Force $LayoutDir | Out-Null
Set-Content "$LayoutDir\Rainmeter.ini" $sb.ToString() -Encoding Unicode

# ---------- 6. Wallpaper ----------
$wp = "$SkinDst\@Resources\Images\wallpaper.jpg"
if (Test-Path $wp) {
  Step 'Applying wallpaper (Fill)'
  $persist = "$env:LOCALAPPDATA\HanoiWinter\wallpaper.jpg"
  New-Item -ItemType Directory -Force (Split-Path $persist) | Out-Null
  Copy-Item $wp $persist -Force
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' WallpaperStyle '10'
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' TileWallpaper '0'
  Add-Type 'using System.Runtime.InteropServices; public class WP { [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a,int b,string c,int d); }'
  [void][WP]::SystemParametersInfo(20, 0, $persist, 3)
} else { Write-Warning "No wallpaper.jpg in $SkinDst\@Resources\Images - wallpaper left unchanged." }

# ---------- 7. Load + autostart ----------
Step 'Loading layout and enabling autostart'
if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { Start-Process $RmExe; Start-Sleep 3 }
& $RmExe '!LoadLayout' 'HanoiWinter'
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Rainmeter.lnk'
if (-not (Test-Path $lnk)) {
  $sh = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk); $sh.TargetPath = $RmExe; $sh.Save()
  New-Item "$Backup\created-startup-shortcut" -Force | Out-Null }
Write-Host "`nDone. Widgets load at every logon. To undo: scripts\Restore.ps1" -ForegroundColor Green
