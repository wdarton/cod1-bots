@echo off
title CodBots: Take over the slot
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
node tools\validate.js takeover
echo.
if not defined VALIDATE_SMOKE pause
