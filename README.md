# EXTREM ISLAND

**An early-stage, open-source first-person survival game built with Godot Engine 4.8 and GDScript, with help from AI and Codex.** Explore a procedural island, find fresh water, and prepare for the first night. The game runs offline.

[Download the v0.3.0 Windows preview](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/tag/v0.3.0) · [Stable v0.2.5 release](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/tag/v0.2.5) · [Player POV and story](STORY.md) · [Contributing](CONTRIBUTING.md)

## v0.3.0 — Character & World Realism Update

### What changed

- **First-person character.** Look down to see the animated body, legs, and boots. Rigged hands use separate grips for tools, wood, and stone. Attacks now have wind-up, impact, and recovery.
- **Backpack and torch.** Equip, craft, eat, reorder occupied slots, and drop single items from stacks in the four-slot backpack. The torch has a textured handle, animated flame, sparks, and local lighting.
- **Survival.** Hunger, stamina, and edible berries expand the survival loop. Rain increases cold exposure outdoors, and older saves load with defaults for the new stats.
- **Island.** Textured terrain, branched pines, grass, boulders, shoreline foam, and updated sky and weather effects refresh the procedural island. Station 04 has more industrial detail.
- **Testing tools.** Press F10 for local Admin Mode to spawn items, change time or weather, teleport, fly, or enable noclip. God Mode also protects hunger and stamina.
- **Fixes.** Backpack clicks no longer attack the world, world clicks no longer cycle equipment, and switching slots cancels a pending attack.

| v0.2.5 · Before | v0.3.0 · After |
| --- | --- |
| ![v0.2.5 daytime forest](docs/v0.3.0/before/06-forest.png) | ![v0.3.0 daytime forest with textured ground and branched pines](docs/v0.3.0/after/06-forest.png) |
| ![v0.2.5 night with a held torch](docs/v0.3.0/before/04-torch-night.png) | ![v0.3.0 night with the animated torch](docs/v0.3.0/after/04-torch-night.png) |

### More v0.3.0 screenshots

| First-person body when looking down | Interactive backpack |
| --- | --- |
| ![Visible trousers and boots in first person](docs/v0.3.0/after/02-body-look-down.png) | ![Open backpack with item slots and actions](docs/v0.3.0/after/05-backpack.png) |

| Updated Station 04 | Coastline and ocean |
| --- | --- |
| ![Industrial details at Station 04](docs/v0.3.0/after/07-station.png) | ![Textured shoreline and ocean in v0.3.0](docs/v0.3.0/after/08-shore.png) |

[Full before-and-after gallery](docs/v0.3.0/VISUALS.md) · [Changelog, tests and known issues](CHANGELOG.md) · [Third-party assets and licenses](THIRD_PARTY_NOTICES.md)

## Play on Windows

Download and extract `EXTREM-ISLAND-v0.3.0-Windows-x64.zip` from the v0.3.0 pre-release. Run **EXTREM ISLAND.exe**. The Windows build contains its Godot runtime. Use **New Game** or **Load saved world**.

| Controls | Action |
| --- | --- |
| WASD / Mouse | Move / look around |
| Space / Shift / Ctrl | Jump / sprint / crouch |
| E | Interact, collect, or drink |
| I / 1–4 / G | Open backpack / select hotbar slot / drop equipped stack |
| B / Q / R | Survival book / previous page / next page |
| Left click / right click | Attack, use, or confirm / secondary action or rotate |
| C / F5 / Esc | Craft stone axe / save / pause |
| F10 | Open local Admin Mode and toggle God Mode |

F10 also offers item grants, time and weather changes, teleport, flight and noclip. God Mode resets when you start or load a world.

## Run and contribute

Open `project.godot` in the standard [Godot 4.8 editor](https://godotengine.org/download/archive/4.8-stable/) and press **F5**. The project uses the Compatibility renderer. Install the matching official export templates to export the **Windows Desktop** preset.

Run the seven regression suites with the Godot console executable. First import the project once in the editor.

```text
godot --headless --path . --script res://tests/acceptance.gd
godot --headless --path . --script res://tests/field_kit.gd
godot --headless --path . --script res://tests/hotbar.gd
godot --headless --path . --script res://tests/survival.gd
godot --headless --path . --script res://tests/rigged_hands.gd
godot --headless --path . --script res://tests/admin.gd
godot --headless --path . --script res://tests/overhaul.gd
```

Developers, artists, and modders are welcome to contribute through issues and pull requests. Please include a seed and reproduction steps when reporting a bug. See the [contribution guide](CONTRIBUTING.md), [architecture](ARCHITECTURE.md), and [roadmap](ROADMAP.md). The project source is MIT-licensed. Third-party assets retain their respective licenses.
