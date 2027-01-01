# EXTREM ISLAND

**An early-stage, open-source first-person survival game built with Godot Engine 4.8 and GDScript, with help from AI and Codex.** Explore a procedural island, find fresh water, and prepare for the first night. The game runs offline.

[Download the v0.3.0 Windows preview](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/tag/v0.3.0) · [Stable v0.2.5 release](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/tag/v0.2.5) · [Player POV and story](STORY.md) · [Contributing](CONTRIBUTING.md)

## v0.3.0 — Character & World Realism Update

Compared with v0.2.5, this preview adds a rigged, visible first-person body; configurable grips and timed attacks; a textured torch with animated fire; and an interactive backpack. Hunger, stamina, berries and rain join the survival loop. Timber, rock, beach and forest-floor surfaces use 1K materials. The procedural island is still generated from the same seed.

| v0.2.5 · Before | v0.3.0 · After |
| --- | --- |
| ![v0.2.5 daytime forest](docs/v0.3.0/before/06-forest.png) | ![v0.3.0 daytime forest with textured ground and branched pines](docs/v0.3.0/after/06-forest.png) |
| ![v0.2.5 night with a held torch](docs/v0.3.0/before/04-torch-night.png) | ![v0.3.0 night with the animated torch](docs/v0.3.0/after/04-torch-night.png) |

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
