# EXTREM ISLAND v0.1.0

Prototip survival first-person pentru Windows, jucabil offline. Pornește cu `START.bat` sau deschide `project.godot` în Godot 4.8 și apasă F5.

1. Alege **New Game**. Poți introduce un seed numeric sau text. Un câmp gol alege un seed nou.
2. Folosește WASD, mouse, Shift și Space pentru mișcare, alergare și săritură.
3. Cu E aduni lemn și piatră sau citești jurnalul avanpostului. Primele resurse sunt la nord de start, spre direcția inițială a camerei.
4. Cu C fabrici toporul din 2 lemne și 2 pietre. Toporul dublează lemnul obținut din bușteni.
5. Cu B amplasezi un foc pe teren uscat și stabil. Costă 3 lemne și 2 pietre.
6. Cu F5 salvezi. Cu Esc deschizi meniul de pauză. **Load saved world** reia ultima salvare.

Jocul folosește un singur slot local de salvare, cu o copie a salvării anterioare. Meniul oferă profiluri grafice, fullscreen, FOV și limită FPS.

## Validare

```powershell
.tools\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/acceptance.gd
.tools\Godot_v4.8-stable_win64_console.exe --path . -- --benchmark
```

Prototipul include un avanpost, inventar minimal și o unealtă pasivă. Pădurea are arbori decorativi, iar colecția se face din resursele de la sol. Schimbările de vreme, înotul, AI-ul, peșterile, construcțiile extinse și încărcarea de moduri sunt în afara acestei versiuni. Vezi `ROADMAP.md`.

Codul sursă este sub licența MIT. Vezi `THIRD_PARTY_NOTICES.md` pentru componentele motorului.
