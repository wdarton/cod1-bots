@echo off
title CodBots: Match controls
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
echo First a guest with a real game window tries the host's commands. Do not press anything. About a minute and a half.
echo.
node tools\m5client.js guest
echo.
echo Now six test servers in the background: filling, slots, teams, Deathmatch, mistakes and map changes. About four minutes.
echo.
node tools\m5test.js
echo.
if not defined VALIDATE_SMOKE pause
