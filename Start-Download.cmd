@echo off
title NEXA Apple Icon Pack Downloader
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Download-Icons.ps1" -OpenFolder
if errorlevel 1 echo Download failed. Please check the message above.
pause
