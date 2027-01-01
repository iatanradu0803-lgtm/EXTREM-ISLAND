# Changelog

## EXTREM ISLAND v0.3.0 — Character & World Realism Update

Changes from **v0.2.5**.

### New Features

- Look down to see the rigged lower torso, trousers, knees and boots.
- Gather and eat wild berries. Hunger and stamina affect survival and sprinting, and their values are saved.
- Rain has visible particles and increases exposure outside shelter. Developers can toggle it from F10.

### Character Improvements

- The first-person body is separate from the collision capsule. AnimationTree blends idle, walk, sprint, crouch, jump and landing states. Gait follows movement speed.
- David Fischer’s articulated hands retain their original mesh and materials. Configurable grips cover the axe, spear, torch, wood, stone and berries. Idle movement and tool actions use separate poses.

### Gameplay Improvements

- Tool and fist attacks have wind-up, delayed impact, recovery and item-specific cooldowns.
- The held torch has a textured handle, wrappings, animated flame, sparks, smoke on Medium and High, and local flickering light.
- F10 supports adding and removing items, unlimited crafting materials, flight, noclip, camp and Station 04 teleport, time and rain controls. God Mode also covers hunger and stamina.

### World & Graphics

- Terrain blends 1K PBR forest floor, beach and rock maps. The seed-based terrain shape and terrain collision are preserved.
- Branched pines, grasses, brush and boulders are placed procedurally. Station 04 retains its entrance and log and gains industrial details.
- Ocean shading adds animated wave normals, depth tint and shoreline foam. Sky shading adds sun, moon, clouds, and day/night color and fog changes.

### Inventory & User Interface

- The backpack opens with I and supports click-to-equip, drag-to-reorder occupied slots, crafting, eating and dropping one unit from a stack.
- The four-type hotbar uses icons rendered from game models. HUD includes food and stamina. Control and F10 hints remain visible.

### Bug Fixes

- Left click in gameplay uses or attacks with the current item; right click no longer cycles equipment.
- Backpack clicks do not trigger world attacks. Changing item during an attack cancels its pending impact.
- Wood and stone retain separate handling offsets and have textured surfaces. Older saves use defaults for new survival fields.

### Performance & Optimization

- Godot 4.8 Compatibility, compressed mipmapped 1K material textures, regional MultiMesh instancing, distance culling, a distant pine LOD and quality-dependent vegetation ranges.
- The Windows executable measured **352.46 FPS average at 1920 × 1080 Low** on GTX 1050 Ti during a 15-second camera rotation in the starting area. This is a short scenario measurement.
- The seven regression suites passed, including traversal, interactions, existing saves, equipment, Admin Mode and new survival state.

### Known Issues

- The body, hands and environment remain stylized. The hands have the original materials without separate photographic skin maps. Full hand IK is pending.
- The backpack reorders occupied slots. Stack splitting currently drops one unit at a time.
- Collision chunks load when the world opens. Swimming, scene reflections, and dedicated rain audio are pending.

### Third-Party Assets

See [Third-party notices](THIRD_PARTY_NOTICES.md) for asset names, authors, sources, licenses and modifications. [Visual comparisons](docs/v0.3.0/VISUALS.md) use actual screenshots from both versions.

## v0.2.5

Local F10 panel for resource and tool grants and God Mode. Help appears below the controls.

## v0.2.4

Separate wood and stone grips, with the objects resting above the fingers in the upturned palm.

## v0.2.3

Replaced geometric hands with David Fischer's rigged model. Added poses for tools and resources and animations for attack, gathering, crafting and opening the backpack.

## v0.2.2

First public release, with an original icon, bilingual documentation, a portable Windows x64 build and source on GitHub.

## v0.2.1

Four-slot hotbar with 1–4 selection and G to drop a stack. Enforced capacity on gathering and crafting; excess items in older saves appear near the starting point. The survival book shows separate previous and next page cues.

## v0.2.0

Added health, hydration and cold, a freshwater spring, choppable pines, fire fuel, shelter protection and environmental sounds. Survival state and changed trees persist.

## v0.1.1

Handheld survival book, eight recipes, rotatable construction previews, inventory, and controls from InputMap. Added first-person hands, smoother terrain, crouching and auto-step, with backwards save compatibility.

## v0.1.0

Procedural 500 × 500 m island, first-person controller, a field station, gathering, crafting, campfires, a day/night cycle, saves and graphics profiles.
