# Hanoi Winter: Windows desktop recreation

A working version of `reference.jpg` built with Rainmeter. The widgets are live and you can click them, the wallpaper is your real wallpaper, and the taskbar is the normal Windows taskbar with a theme on top.

## Install (Windows 10/11, no admin needed)
1. Put your images in `Skins/HanoiWinter/@Resources/Images/` (see the README there): `wallpaper.jpg`, `character.png`, `logo.png`.
2. `powershell -ExecutionPolicy Bypass -File .\scripts\Install.ps1`

The installer prints your Windows build, resolution, DPI and installed tools. It installs Rainmeter only after you say yes, backs up your wallpaper, Rainmeter.ini and desktop icon layout, copies the skins, places them where they are in the reference, sets the wallpaper and enables autostart.

## Restore
`powershell -ExecutionPolicy Bypass -File .\scripts\Restore.ps1` puts back your original wallpaper and Rainmeter config. It also removes the autostart shortcut, but only if the installer created it. Backups are kept in `%LOCALAPPDATA%\HanoiWinterBackup`.

## What's in the reference and how each part is built
| Element (reference position) | Implementation | Live? |
|---|---|---|
| Wallpaper (snowy night, 3 girls, `@niyemiii`) | `wallpaper.jpg`, Fill style, persistent copy in `%LOCALAPPDATA%` | static image |
| Analog blue-glass clock (top right) | `Clock.ini` with Roundline hands. Click opens time settings | yes |
| Orange calendar "Thursday 1 October 2026" | `Calendar.ini`. Click opens Calendar | yes |
| Weather: moon, 31°, Mostly Clear, Hanoi, 3-day forecast | `Weather.ini` + `Weather.lua`, data from Open-Meteo (no API key), refreshes every 15 min | yes |
| Network Monitor II (ID, Int/Ext IP, DNS, signal, usage, UL/DL, graph, peak, current/total) | `NetMonitor.ini`: SysInfo, WiFiStatus, NetIn/NetOut and ipify. Refresh/Info/Copy IPs buttons work | yes |
| Chibi girl + CPU/Mem/Swap/Down/C:/date/time + logo (bottom right) | `SysInfo.ini`. Adds GPU (UsageMonitor). Click the girl for Task Manager, scroll to fade, double-click the panel for Resource Monitor | yes |
| Desktop icons (4 columns, top left) | These are your existing shortcuts. Arrange them once and Windows remembers. A backup is made in case they move | yes, they're real |
| Win7 taskbar, orb, tray | See below | yes, it's the real taskbar |

Widget positions were measured at 1920×1080 and are anchored to the right edge, so other resolutions keep the layout. To fine-tune one, right-click it → Settings → Draggable, move it, then save the layout.

## Taskbar (Windows 7 look on the real taskbar)
Your desktop already has **Windhawk**. In Windhawk → Explore, install these mods:
- **Windows 11 Taskbar Styler**: pick the *Windows 7* / *Aero* theme for the glass look (Windows 11).
- **Custom Start button**/**Start button styler**: use a Windows 7 orb image. Clicking it still opens the real Start menu.
- **Taskbar Clock Customization**: two-line time and date, as in the reference.
- Windows 10: use **Classic taskbar tweaks**, or ExplorerPatcher (free) with the Windows 10 taskbar plus a Win7 orb.

All of these can be turned off in Windhawk or ExplorerPatcher with one click. Nothing in Windows system files is changed.

## Known limitations
- **Artwork can't be shipped.** The wallpaper fan art (signed `@niyemiii`), the chibi character and the けいおん! logo are copyrighted images. I can't download them or redraw them exactly. Use your original files, which are presumably already on your PC since this is your desktop, or the artist's original post. The skins pick them up automatically.
- The Win7 gadget look is redrawn in vector shapes, so it's close but not pixel-identical.
- GPU % needs Windows 10 1709 or newer (GPU Engine counters).
