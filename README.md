# Iron Frontier

A 2.5D real-time strategy game built with **Godot 4.3**. Build your outpost,
train soldiers, and survive 10 escalating waves of enemies.

![Iron Frontier](icon.svg)

## Gameplay

- **2.5D isometric view** — buildings are drawn as 3D-looking boxes using only
  2D polygons (top + shaded side faces), Y-sorted for depth.
- **Economy** — gather **Credits** with Mineral Extractors and raise your
  **Power** budget with Generators. Every building consumes power.
- **Buildings**:
  - Command Center (HQ) — protect it at all costs.
  - Mineral Extractor — +6 credits/sec.
  - Power Generator — +8 power capacity.
  - Autocannon Turret — auto-attacks enemies in range.
  - Barracks — trains soldiers that march on the enemy.
- **Units** — soldiers and enemies auto-acquire nearby hostiles, move to engage,
  and attack on a cooldown. Enemies march toward your HQ; soldiers march toward
  the enemy spawn.
- **Waves** — 10 hand-tuned waves of grunts, runners, and bruisers. Clear them
  all to win. Lose your HQ and you lose the game.

### Controls

| Action | Input |
| --- | --- |
| Select building type | Click a button in the bottom toolbar |
| Place building | Left-click a tile |
| Cancel selection | Right-click |
| Start wave early | "Start Wave" button (top-right) |

## Project layout

```
scripts/
  core/        IsoCoords, IsoDraw (2.5D), BuildingDefs, UnitDefs, WaveDefs
  autoload/    EventBus, GameStats, GameManager (singletons)
  map/         Battlefield — grid, spawning, combat queries, ground render
  buildings/   Building (all types share one class)
  units/       Combatant (player + enemy share one class)
  ui/          HUD, EndScreen
scenes/Main.tscn
tests/         TestBase + TestRunner + 5 test files (111 assertions)
export_presets.cfg
.github/workflows/ci.yml
```

## Running

Open the project in **Godot 4.3** (download from
<https://godotengine.org/download>) and press **F5**.

## Tests

A tiny custom test framework lives in `tests/`. Run it headless:

```bash
godot --headless --path . res://tests/TestRunner.tscn
```

Exit code is `0` on success, `1` on any failure.

## Building the Windows .exe

The `Windows Desktop` export preset produces a single self-contained
`IronFrontier.exe` (PCK embedded). From the editor: **Project → Export… →
Windows Desktop → Export Project**. Or headless:

```bash
mkdir -p build
godot --headless --path . --export-release "Windows Desktop"
# -> build/IronFrontier.exe
```

Export templates for 4.3 must be installed
(**Editor → Manage Export Templates** in the GUI, or place them in
`~/.local/share/godot/export_templates/4.3.stable/`).

## CI

`.github/workflows/ci.yml` runs on every push / PR:

1. **test** — imports the project and runs the headless test suite.
2. **build-windows** — downloads Godot + export templates, exports
   `IronFrontier.exe`, and uploads it as a workflow artifact.
3. On `v*` tags, a GitHub Release is published with the `.exe` attached.

Download the latest build from the **Actions** tab → workflow run → **Artifacts**.
