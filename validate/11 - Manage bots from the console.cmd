@echo off
title CodBots: Console
cd /d "%~dp0.."
where node >nul 2>nul || (echo Node.js is needed to run this. & pause & exit /b 1)
node tools\validate.js manage
echo.
if not defined VALIDATE_SMOKE pause
