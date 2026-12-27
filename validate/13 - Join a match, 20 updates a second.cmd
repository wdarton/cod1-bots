@echo off
title CodBots: Join a match, 20 updates a second
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
set UPDATES=20
node tools\validate.js skirmish
echo.
if not defined VALIDATE_SMOKE pause
