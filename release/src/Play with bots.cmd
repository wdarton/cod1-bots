@echo off
title CodBots
cd /d "%~dp0.."
if not exist CoDMP.exe (
  echo The codbots folder has to be in the game folder, next to CoDMP.exe.
  pause
  exit /b 1
)
echo.
echo    1 Team Deathmatch     2 Deathmatch     3 Headquarters
echo    4 Search and Destroy  5 Retrieval       6 Behind Enemy Lines
set "M=1"
set /p "M=Mode?  [1]: "
set "G=tdm"
if "%M%"=="2" set "G=dm"
if "%M%"=="3" set "G=hq"
if "%M%"=="4" set "G=sd"
if "%M%"=="5" set "G=re"
if "%M%"=="6" set "G=bel"
:map
set "N=1"
echo.
echo    1 Carentan      2 Brecourt      3 Pavlov        4 Bocage
echo    5 Chateau       6 Dawnville     7 Depot         8 Harbor
echo    9 Hurtgen      10 Neuville     11 POW Camp     12 Railyard
echo   13 Rocket       14 Ship         15 Stalingrad   16 Tigertown
set /p "N=Map?  [1]: "
set "P=mp_carentan"
if "%N%"=="2" set "P=mp_brecourt"
if "%N%"=="3" set "P=mp_pavlov"
if "%N%"=="4" set "P=mp_bocage"
if "%N%"=="5" set "P=mp_chateau"
if "%N%"=="6" set "P=mp_dawnville"
if "%N%"=="7" set "P=mp_depot"
if "%N%"=="8" set "P=mp_harbor"
if "%N%"=="9" set "P=mp_hurtgen"
if "%N%"=="10" set "P=mp_neuville"
if "%N%"=="11" set "P=mp_powcamp"
if "%N%"=="12" set "P=mp_railyard"
if "%N%"=="13" set "P=mp_rocket"
if "%N%"=="14" set "P=mp_ship"
if "%N%"=="15" set "P=mp_stalingrad"
if "%N%"=="16" set "P=mp_tigertown"
if "%G%%N%"=="sd5" goto nosd
if "%G%%N%"=="sd14" goto nosd
start "" CoDMP.exe +set fs_game codbots +set sv_punkbuster 0 +set cl_punkbuster 0 +set monkeytoy 0 +set g_gametype %G% +exec codbots_settings.cfg +map %P% %*
exit /b
:nosd
echo.
echo The game has no Search and Destroy on this map. Please choose another one.
goto map
