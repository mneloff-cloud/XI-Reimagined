@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0Install-XI-Reimagined.ps1"
pause
