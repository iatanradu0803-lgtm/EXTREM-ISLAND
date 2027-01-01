# EXTREM ISLAND

**An open-source, first-person survival game built with Godot 4.8 and GDScript.** Explore a procedural island, find fresh water, and prepare for the first night. The game runs offline and welcomes community contributions.

[Windows download](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/latest) · [Player POV and story](STORY.md) · [Contributing](CONTRIBUTING.md) · [Roadmap](ROADMAP.md) · [Română](#română)

![EXTREM ISLAND v0.2.5 first-person gameplay with rigged hands and a stone axe](docs/v0.2.5/01-axe-and-rigged-hands.png)

## From the v0.2.5 update

The new rigged hands use separate poses for wood and stone. Press **F10** in a loaded world to open Admin Mode, add items, or toggle God Mode.

| Wood grip | Stone grip |
| --- | --- |
| ![Wood supported by the player's palm](docs/v0.2.5/02-wood-grip.png) | ![Stone held in the player's open palm](docs/v0.2.5/03-stone-grip.png) |

![Admin Mode panel with the God Mode switch enabled](docs/v0.2.5/04-admin-and-god-mode.png)

[Full v0.2.5 release notes](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/tag/v0.2.5)

## Local v0.3.0 development build

The character now shows a rigged torso, legs and boots when looking down. The torch uses an animated flame; the backpack supports click-to-equip, drag-to-reorder and dropping one item from a stack. F10 opens the local development menu.

## Your first night

> I woke up on an island with salt on my lips and no memory of how I got ashore. The last entry at Station 04 says the power failed at dusk. Tonight I need fresh water, wood, and a fire. Tomorrow I can find out what happened here.

- Explore a seed-based island and find the Station 04 field log.
- Drink from the spring, manage body temperature and hydration, and recover near a lit fire.
- Craft a stone axe, fell interactive pines, and place a campfire or shelter using the 3D survival book.
- Carry four types of items in the hotbar. Matching resources stack. A save keeps your gear, structures, and the trees you changed.

The current release is a playable prototype. Creatures and expanded story areas are on the roadmap.

## Play on Windows

Download the Windows x64 ZIP from [Releases](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/latest), extract it, and run **EXTREM ISLAND.exe**. Select **New Game**, or use **Load saved world** if you have a save.

| Controls | Action |
| --- | --- |
| WASD / Mouse | Move / look |
| Space / Shift / Ctrl | Jump / sprint / crouch |
| E | Interact, collect, or drink |
| I / 1–4 / G | Inventory / equip slot / drop equipped stack |
| B / Q / R | Survival book / previous page / next page |
| Left click / right click | Use or confirm / secondary action or rotate |
| C / F5 / Esc | Craft stone axe / save / pause |

## Run from source

1. Download or clone this repository.
2. Open `project.godot` in the standard [Godot 4.8 editor](https://godotengine.org/download/archive/4.8-stable/).
3. Press **F5**. To build for Windows, install the matching official export templates in Godot and select the **Windows Desktop** preset.

Run the regression tests from the project directory with the Godot console executable.

```text
godot --headless --path . --script res://tests/acceptance.gd
godot --headless --path . --script res://tests/field_kit.gd
godot --headless --path . --script res://tests/survival.gd
godot --headless --path . --script res://tests/hotbar.gd
```

## Contribute

Fork the repository and open a pull request. Issues with a world seed and reproduction steps are especially helpful. See the [contribution guide](CONTRIBUTING.md), [architecture](ARCHITECTURE.md), [game design](GAME_DESIGN.md), and [changelog](CHANGELOG.md). The project source is MIT-licensed. Engine and dependency credits are in [Third-party notices](THIRD_PARTY_NOTICES.md).

## Română

EXTREM ISLAND este un joc survival first-person, gratuit și open-source. Te trezești pe o insulă necunoscută. Strângi lemn, găsești izvorul și pregătești un foc înainte de prima noapte. Jurnalul din Stația 04 deschide povestea. [Povestea și perspectiva jucătorului](STORY.md)

Descarcă [versiunea Windows](https://github.com/iatanradu0803-lgtm/EXTREM-ISLAND/releases/latest), extrage arhiva și pornește **EXTREM ISLAND.exe**. Cu **B** deschizi cartea, cu **Q/R** schimbi pagina, cu **1–4** echipezi obiectele și cu **F5** salvezi.

Pentru a contribui, deschide `project.godot` în Godot 4.8. Poți raporta probleme, propune funcții sau trimite modificări prin pull request. [Ghidul de contribuții](CONTRIBUTING.md)
