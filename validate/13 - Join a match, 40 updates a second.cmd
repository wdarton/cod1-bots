@echo off
title CodBots: Join a match, 40 updates a second
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
set SV_FPS=40
node tools\validate.js skirmish
echo.
if not defined VALIDATE_SMOKE pause
