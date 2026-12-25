@echo off
title CodBots dedicated server
cd /d "%~dp0.."
if not exist CoDMP.exe (
  echo The codbots folder has to be in the game folder, next to CoDMP.exe.
  pause
  exit /b 1
)
if not exist codbots\server.cfg (
  echo Copy codbots\server_example.cfg to codbots\server.cfg first and look through it.
  pause
  exit /b 1
)
rem dedicated 1 is for your own network, 2 also lists the server on the internet
start "" CoDMP.exe +set dedicated 1 +set fs_game codbots +set sv_punkbuster 0 +exec server.cfg %*
