@echo off
title CodBots
cd /d "%~dp0.."
if not exist CoDMP.exe (
  echo The codbots folder has to be in the game folder, next to CoDMP.exe.
  pause
  exit /b 1
)
echo.
set "M=1"
set /p "M=Mode?  1 Team Deathmatch   2 Deathmatch  [1]: "
set "G=tdm"
if "%M%"=="2" set "G=dm"
set "N=1"
set /p "N=Map?   1 Carentan   2 Brecourt   3 Pavlov  [1]: "
set "P=mp_carentan"
if "%N%"=="2" set "P=mp_brecourt"
if "%N%"=="3" set "P=mp_pavlov"
start "" CoDMP.exe +set fs_game codbots +set sv_punkbuster 0 +set cl_punkbuster 0 +set monkeytoy 0 +set g_gametype %G% +exec codbots_settings.cfg +map %P% %*
