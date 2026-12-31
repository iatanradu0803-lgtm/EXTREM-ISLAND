@echo off
setlocal
set "GODOT=%~dp0.tools\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot 4.8 was not found in .tools.
  pause
  exit /b 1
)
start "" "%GODOT%" --path "%~dp0."
