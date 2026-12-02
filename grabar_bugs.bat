@echo off
REM Graba un video de la automatizacion por cada escenario @bug.
REM Requisito: ffmpeg instalado (winget install Gyan.FFmpeg) y Chrome visible (no headless).
REM Los videos quedan en: ..\evidencias_bugs_video  (junto a la carpeta del proyecto)
REM Mientras graba, NO muevas el mouse ni cambies de ventana: se graba toda la pantalla.
cd /d "%~dp0"
where ffmpeg >nul 2>&1
if errorlevel 1 (
  echo No se encontro ffmpeg. Instalalo con: winget install Gyan.FFmpeg
  echo Luego cierra y abre de nuevo la terminal.
  pause
  exit /b 1
)
for %%B in (001 002 003 004 005 006 007 008 009 010 011 012 013 014 015 016 017 018 019 021 022 023) do (
  echo === Grabando BUG-%%B ===
  call bundle exec cucumber -p video -t @BUG-%%B
)
echo.
echo Listo. Videos en: %~dp0..\evidencias_bugs_video
pause
