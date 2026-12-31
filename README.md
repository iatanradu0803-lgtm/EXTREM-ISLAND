# EXTREM ISLAND v0.2.1

Prototip survival first-person pentru Windows, jucabil offline. Pornește cu `START.bat` sau deschide `project.godot` în Godot 4.8 și apasă F5.

1. Alege **New Game**. Poți introduce un seed numeric sau text. Un câmp gol alege un seed nou.
2. Folosește WASD și mouse pentru control. Shift aleargă, Space sare și Ctrl ghemuiește personajul.
3. Cu E aduni lemn și piatră sau citești jurnalul avanpostului. Primele resurse sunt în direcția inițială a camerei.
4. Cu B deschizi cartea. Q și R schimbă pagina. Clic stânga selectează rețeta. Pentru construcții, rotești cu clic dreapta, confirmi cu clic stânga și anulezi cu Esc.
5. Cu I deschizi inventarul. Clic dreapta schimbă echipamentul sau retrage lemn din lada țintită. Clic stânga folosește echipamentul. C fabrică în continuare toporul.
6. Cu F5 salvezi. Cu Esc deschizi meniul de pauză. **Load saved world** reia ultima salvare. Salvările mai vechi își păstrează inventarul și construcțiile. Poziția jucătorului și focurile se adaptează reliefului netezit.

Jocul folosește un singur slot local de salvare, cu o copie a salvării anterioare. Meniul oferă profiluri grafice, fullscreen, FOV și limită FPS.

## Bara de obiecte

Bara albastră de jos are patru sloturi pentru patru tipuri de obiecte. Obiectele identice se stivuiesc. Apasă 1–4 ca să echipezi sau să eliberezi obiectul din slot și G ca să lași stiva echipată pe jos. Poți ridica stiva cu E. Obiectele în plus din salvările vechi apar lângă zona de start.

## Prima noapte

Barele din stânga sus arată sănătatea, hidratarea și temperatura corpului. Bea cu E la izvorul marcat, la est de direcția inițială a camerei. Cu toporul echipat, țintește trunchiul unui pin interactiv și lovește de trei ori cu clic stânga. Primești șase lemne, iar buturuga rămâne în salvare.

Pe timp de noapte, adăpostul reduce frigul și focul te încălzește. La focurile construite din carte, E aprinde sau stinge, iar clic dreapta adaugă un lemn. Când rămâi fără sănătate, revii în zona de start cu inventarul păstrat. Salvează cu F5.

## Validare

```powershell
.tools\Godot_v4.8-stable_win64_console.exe --headless --path . --script res://tests/acceptance.gd
.tools\Godot_v4.8-stable_win64_console.exe --path . --script res://tests/field_kit.gd
.tools\Godot_v4.8-stable_win64_console.exe --path . --script res://tests/survival.gd
.tools\Godot_v4.8-stable_win64_console.exe --path . -- --benchmark
```

Prototipul include un avanpost, inventar, echipament și opt rețete. Lancea poate declanșa alarma de la distanță. Creaturile și lupta cu ținte vii nu fac parte din această versiune. Pădurea are arbori decorativi, iar colecția se face din resursele de la sol. Schimbările de vreme, înotul, AI-ul, peșterile, construcțiile extinse și încărcarea de moduri sunt în afara acestei versiuni. Vezi `ROADMAP.md`.

Codul sursă este sub licența MIT. Vezi `THIRD_PARTY_NOTICES.md` pentru componentele motorului.
