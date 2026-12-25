@echo off
title CodBots: Map change and restart
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
node tools\validate.js mapchange
echo.
if not defined VALIDATE_SMOKE pause
