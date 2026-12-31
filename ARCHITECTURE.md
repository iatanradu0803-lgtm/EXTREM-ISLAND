# Arhitectură

- `core/island.gd` gestionează scena, meniul, HUD-ul și comenzile buclei de joc.
- `world/terrain.gd` construiește 100 de bucăți de teren cu FastNoiseLite și coliziune statică. Aceeași sămânță reproduce relieful și distribuția resurselor.
- `world/props.gd` construiește avanpostul, resursele și cele două loturi MultiMesh pentru pădure.
- `player/controller.gd` definește camera și mișcarea first-person.
- `inventory/items.json` și `crafting/recipes.json` declară obiectele și costurile.
- `saves/store.gd` gestionează formatul JSON versionat, scrierea prin fișier temporar și copia de rezervă.
- `tests/acceptance.gd` rulează în Godot headless cu slot de test separat.
