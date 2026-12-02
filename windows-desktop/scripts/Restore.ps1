<#  Undo everything Install.ps1 did. Your files and apps are never deleted.
      powershell -ExecutionPolicy Bypass -File .\scripts\Restore.ps1  #>
$Backup = Join-Path $env:LOCALAPPDATA 'HanoiWinterBackup'
$RmExe = @("$env:ProgramFiles\Rainmeter\Rainmeter.exe", "${env:ProgramFiles(x86)}\Rainmeter\Rainmeter.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1

# Rainmeter: unload our skins, put back the previous Rainmeter.ini
foreach ($c in 'Clock','Calendar','Weather','NetMonitor','SysInfo') { if ($RmExe) { & $RmExe '!DeactivateConfig' "HanoiWinter\$c" } }
$ini = Get-ChildItem "$Backup\Rainmeter.ini.*" -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -First 1
if ($ini) { Get-Process Rainmeter -ErrorAction SilentlyContinue | Stop-Process; Start-Sleep 1
  Copy-Item $ini.FullName "$env:APPDATA\Rainmeter\Rainmeter.ini" -Force; if ($RmExe) { Start-Process $RmExe } }
if (Test-Path "$Backup\created-startup-shortcut") {
  Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Rainmeter.lnk') -ErrorAction SilentlyContinue }

# Wallpaper
if (Test-Path "$Backup\wallpaper.json") {
  $w = Get-Content "$Backup\wallpaper.json" | ConvertFrom-Json
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' WallpaperStyle "$($w.WallpaperStyle)"
  Set-ItemProperty 'HKCU:\Control Panel\Desktop' TileWallpaper "$($w.TileWallpaper)"
  $path = $w.Wallpaper
  if (-not (Test-Path "$path")) { $path = (Get-ChildItem "$Backup\original-wallpaper.*" -ErrorAction SilentlyContinue | Select-Object -First 1).FullName }
  Add-Type 'using System.Runtime.InteropServices; public class WP { [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int SystemParametersInfo(int a,int b,string c,int d); }'
  [void][WP]::SystemParametersInfo(20, 0, "$path", 3)
}
Write-Host 'Restored. Skin files remain in Documents\Rainmeter\Skins\HanoiWinter (delete manually if you want).'
Write-Host "Desktop icon layout backups (.reg) are in $Backup - double-click one and sign out/in to restore icon positions."
