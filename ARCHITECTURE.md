# Arhitectură

- `core/island.gd` gestionează scena, meniul, HUD-ul și comenzile buclei de joc.
- `world/terrain.gd` construiește 100 de bucăți de teren cu FastNoiseLite și coliziune statică. Aceeași sămânță reproduce relieful și distribuția resurselor.
- `world/props.gd` construiește avanpostul, resursele și cele două loturi MultiMesh pentru pădure.
- `player/controller.gd` definește camera și mișcarea first-person.
- `inventory/items.json` și `crafting/recipes.json` declară obiectele și costurile.
- `saves/store.gd` gestionează formatul JSON versionat, scrierea prin fișier temporar și copia de rezervă.
- `ui/field_kit.gd` conectează HUD-ul, inventarul, catalogul și fluxul de amplasare.
- `player/viewmodel.gd` randează mâinile, echipamentul și cartea într-un SubViewport cu lumea sa 3D.
- `building/models.gd` reutilizează geometria originală pentru ilustrații, previzualizări și construcțiile finale.
- `survival/vitals.gd` modelează hidratarea, temperatura, daunele și recuperarea.
- `world/forage.gd` generează pinii interactivi și izvorul.
- `audio/island_audio.gd` randează și redă local sunete de joc reactive.
- `tests/acceptance.gd` verifică fluxul inițial, iar `tests/field_kit.gd` verifică funcțiile noi și permite capturi în Godot grafic.
