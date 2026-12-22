# Flux Core 3.4

**English** · [Русский](README.ru.md)

Flux Core is a first-person 3D workshop simulator and tycoon set in a quiet nighttime laboratory. Build fictional electronic circuits by hand, collect resources of varying rarity, sell them for FL, and expand your workshop.

[Download the Windows build](https://github.com/Maksooon1222/Fluxcore/releases/latest) · [Development documentation (RU)](DEVELOPMENT.ru.md)

![Flux Core workshop](QA/ui34_1440_ru_stats.png)

## Features

- Physically connect and disconnect cables, move instruments and optimize your circuits.
- Manage statistics, inventory, and purchases through an in-world monitor.
- Discover fictional resources, sell them for FL, and upgrade your equipment.
- Unlock a second desk; both installations operate in parallel while playing.
- Interactive tutorial, RU/EN interface, persistent settings and local saves.

## Quick start

1. Download `Flux-Core-3.4-Windows-x64.zip` from the Assets section of the latest release (not the automatic source archive).
2. Extract the entire archive and run `Flux Core.exe`.
3. Choose RU or EN at the bottom of the main menu. Start a new workshop or continue an existing save.

Windows x64 with Vulkan-capable graphics is required. Godot and an internet connection are not needed to play. The game is a personal indie project; compatibility on other GPUs is not guaranteed.

## Controls

| Action | Key or mouse |
| --- | --- |
| Move equipment or a plug | Left mouse button |
| Disconnect a plug | Right mouse button |
| Look around | Right mouse button + mouse movement |
| Zoom / reset view | Wheel / Space |
| Open monitor | Click screen or Tab |
| Return from monitor | Right mouse button |
| Switch between unlocked desks | D/A or arrow keys |
| Pause | Esc |
| Fullscreen | F11 |

New games start with 0 FL. Follow the tutorial: connect the generator to the collector, sell resources and buy improvements. A new game replaces the active save only after confirmation.

## Build from source

Open `Game/project.godot` in Godot 4.5.1 Standard (Forward+). On Windows, install the matching Windows x64 export templates, then run:

```powershell
.\build.ps1 -Godot "D:\Godot\Godot_v4.5.1-stable_win64_console.exe" -Template "$env:APPDATA\Godot\export_templates\4.5.1.stable\windows_release_x86_64.exe"
```

The build produces `Release/Flux Core.exe`. The QA scripts and existing test report are included under `QA/`. Detailed instructions for playing are in [the bundled guide](Release/%D0%9A%D0%B0%D0%BA%20%D0%B8%D0%B3%D1%80%D0%B0%D1%82%D1%8C.txt).

Godot and third-party component notices are in [Godot - Licenses.txt](Release/Godot%20-%20Licenses.txt).
