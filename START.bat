@echo off
setlocal
set "GAME=%~dp0exports\EXTREM ISLAND v0.2.5.exe"
if exist "%GAME%" (
  start "" "%GAME%"
  exit /b 0
)
set "GODOT=%~dp0.tools\Godot_v4.8-stable_win64.exe"
if exist "%GODOT%" (
  start "" "%GODOT%" --path "%~dp0."
  exit /b 0
)
echo Open project.godot in Godot 4.8 and press F5, or download the Windows build from GitHub Releases.
pause
exit /b 1
